"""QA and regression tests for fedora-workstation scripts and leak auditing."""

from __future__ import annotations

import importlib.util
import os
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parent.parent
AUDIT_SCRIPT = REPO_ROOT / "scripts" / "audit_leaks.py"


def _load_audit_module():
    spec = importlib.util.spec_from_file_location("audit_leaks", AUDIT_SCRIPT)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    sys.modules["audit_leaks"] = module
    spec.loader.exec_module(module)
    return module


def _shell_scripts() -> list[Path]:
    scripts = sorted(REPO_ROOT.rglob("*.sh"))
    assert scripts, "Expected at least one .sh script in repository"
    return scripts


@pytest.mark.parametrize(
    ("label", "payload"),
    [
        ("personal_email", "contact: alice" + "@gmail.com"),
        ("lan_ip", "host=192" + ".168.1.42"),
        ("wg_private_ip", "peer=10" + ".66.66.2"),
        ("mac_address", "mac=aa" + ":bb:cc:dd:ee:ff"),
        ("private_key_header", "-----BEGIN OPENSSH " + "PRIVATE KEY-----"),
        ("hardcoded_home", "path=/home/" + "alice/projects"),
    ],
)
def test_audit_leaks_catches_forbidden_patterns(
    tmp_path: Path, label: str, payload: str
) -> None:
    """Verify audit_leaks catches each forbidden leak class."""
    audit_leaks = _load_audit_module()
    sample = tmp_path / "sample.txt"
    sample.write_text(f"{payload}\n", encoding="utf-8")

    findings = audit_leaks.scan_repo(tmp_path)
    assert len(findings) == 1
    assert f"[{label}]" in findings[0]
    assert audit_leaks.main([str(tmp_path)]) == 1


def test_audit_leaks_passes_clean_files_and_repo(tmp_path: Path) -> None:
    """Verify clean synthetic files and the repository itself pass audit_leaks."""
    audit_leaks = _load_audit_module()
    clean_file = tmp_path / "clean.sh"
    clean_file.write_text("#!/usr/bin/env bash\necho \"${HOME}/.config\"\n", encoding="utf-8")

    assert audit_leaks.scan_repo(tmp_path) == []
    assert audit_leaks.main([str(tmp_path)]) == 0
    assert audit_leaks.scan_repo(REPO_ROOT) == []


def test_bootstrap_dotfiles_dry_run(tmp_path: Path) -> None:
    """Verify bootstrap.sh --dotfiles --dry-run exits 0 in an isolated HOME."""
    env = os.environ.copy()
    env["HOME"] = str(tmp_path)
    res = subprocess.run(
        ["bash", str(REPO_ROOT / "bootstrap.sh"), "--dotfiles", "--dry-run"],
        cwd=REPO_ROOT,
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    assert res.returncode == 0, res.stderr
    assert "[dry-run]" in res.stdout
    assert list(tmp_path.iterdir()) == []


def test_apply_host_hardening_dry_run() -> None:
    """Verify hardening/apply-host-hardening.sh --dry-run exits 0 cleanly."""
    res = subprocess.run(
        ["bash", str(REPO_ROOT / "hardening" / "apply-host-hardening.sh"), "--dry-run"],
        cwd=REPO_ROOT,
        capture_output=True,
        text=True,
        check=False,
    )
    assert res.returncode == 0, res.stderr
    assert "[dry-run]" in res.stdout


@pytest.mark.parametrize("script_path", _shell_scripts(), ids=lambda p: str(p.relative_to(REPO_ROOT)))
def test_shell_scripts_syntax_and_shellcheck(script_path: Path) -> None:
    """Verify all shell scripts pass bash -n and shellcheck (when available)."""
    syntax = subprocess.run(
        ["bash", "-n", str(script_path)],
        capture_output=True,
        text=True,
        check=False,
    )
    assert syntax.returncode == 0, syntax.stderr

    shellcheck_bin = shutil.which("shellcheck")
    if shellcheck_bin is None:
        local_sc = Path.home() / ".local" / "bin" / "shellcheck"
        if local_sc.is_file():
            shellcheck_bin = str(local_sc)

    if shellcheck_bin is not None:
        sc = subprocess.run(
            [shellcheck_bin, "-S", "warning", str(script_path)],
            capture_output=True,
            text=True,
            check=False,
        )
        assert sc.returncode == 0, sc.stdout or sc.stderr
