# Fedora DevOps Workstation — Replicable Dotfiles & Hardening

[![CI](https://img.shields.io/badge/CI-audit%20%7C%20shellcheck%20%7C%20ruff-00e5ff)](.github/workflows/ci.yml)
[![OS](https://img.shields.io/badge/OS-Fedora%20Linux%20Wayland-3c6eb4)](packages/dnf.txt)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A clean, modular, **replicable Fedora Linux workstation setup** combining a fast terminal/DevOps environment, 3-lane browser privacy isolation, least-privilege Flatpak sandboxing, and auditable kernel/network hardening.

Designed to pair cleanly with [`fedora-quadlet-homelab`](https://github.com/Baltazaras-dev/fedora-quadlet-homelab) — or run standalone on any fresh Fedora laptop or desktop.

---

## What's Included

| Directory | Purpose |
| :--- | :--- |
| `packages/` | Declarative package manifests (`dnf.txt`, `flatpak.txt`, `pipx.txt`). |
| `dotfiles/` | Portable configs for `zsh` (`fzf`/`zoxide`/`yazi`/`rgf`), `alacritty`, `tmux` (with OSC 52 clipboard & lightweight live HUD), `nvim`, `yazi`, `btop`, `fastfetch`, and telemetry-free `vscode` (Ruff + Wayland). |
| `hardening/` | Kernel/network `sysctl`, `systemd-resolved` (`LLMNR=no`, `MulticastDNS=no`), security-only `dnf5-automatic` (`reboot=never`), hardened `sshd` template, `librewolf.overrides.cfg`, zero-`sudo` Flatpak sandboxing (`sandbox-flatpaks.sh`), and an auditable `apply-host-hardening.sh`. |
| `bootstrap.sh` | Idempotent user-space installer (`--dotfiles`, `--browsers`, `--packages`, `--all`, `--dry-run`) that never invokes `sudo` silently. |
| `scripts/audit_leaks.py` | CI gate enforcing zero personal emails, IPs, MACs, private keys, or hardcoded user paths. |

---

## Quick Start (Fresh Fedora Install)

```bash
# 1. Install core Fedora RPMs (explicit sudo)
sudo dnf install -y $(grep -vE '^\s*(#|$)' packages/dnf.txt)

# 2. Preview user-space bootstrap (non-destructive)
./bootstrap.sh --all --dry-run

# 3. Install user Flatpaks, pipx tools, dotfiles, LibreWolf overrides & Flatpak sandboxes
./bootstrap.sh --all

# 4. (Optional) Review and apply host-level kernel, DNS, firewall & auto-patch hardening
cat hardening/apply-host-hardening.sh
sudo bash hardening/apply-host-hardening.sh        # pass ALLOW_WG_PORT=51820 if running WireGuard
```

---

## Privacy & Security Architecture

- **3-Lane Browser Model:** Dedicated real/work browser + hardened **LibreWolf** (local DNS, WebRTC off, HTTPS-Only, letterboxing, WebGL off, clean shutdown) + sandboxed **Tor Browser** for unlinkable browsing.
- **Air-Gapped Password Vault:** `KeePassXC` Flatpak runs with `--unshare=network` and filesystem access locked strictly to `~/Vault` (`0700`).
- **Tightened Firewall & Zero DNS Leaks:** Removes Fedora Workstation's open `1025-65535/{tcp,udp}` LAN range, disables `LLMNR`/`mDNS`, masks `passim.service` (`0.0.0.0:27500`), and applies VPN-safe `rp_filter=2` + `kptr_restrict=2` + `yama.ptrace_scope=1`.
- **Machine-Local Overrides:** Put private machine aliases in `~/.zshrc.local` (auto-sourced, gitignored).
