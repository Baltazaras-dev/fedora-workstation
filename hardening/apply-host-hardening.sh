#!/usr/bin/env bash
# ==============================================================================
# Script:      apply-host-hardening.sh
# Description: Auditable Fedora Linux host hardening script (run explicitly via
#              `sudo bash hardening/apply-host-hardening.sh [--dry-run]`).
#              Installs sysctl, systemd-resolved privacy drop-in, security-only
#              dnf5-automatic, masks passim.service, and closes wide-open LAN
#              high ports (1025-65535) in FedoraWorkstation firewalld zone.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
ALLOW_WG_PORT="${ALLOW_WG_PORT:-}"

for arg in "$@"; do
    case "${arg}" in
        --dry-run) DRY_RUN=1 ;;
        -h|--help)
            echo "Usage: sudo bash $0 [--dry-run]"
            echo "Optional env: ALLOW_WG_PORT=51820 to explicitly keep a WireGuard UDP port open."
            exit 0
            ;;
        *)
            echo "ERROR: Unknown option: ${arg}" >&2
            exit 2
            ;;
    esac
done

if [[ "${DRY_RUN}" -eq 0 && "$(id -u)" -ne 0 ]]; then
    echo "ERROR: Run with root privileges (e.g. sudo bash $0) or pass --dry-run." >&2
    exit 1
fi

run_cmd() {
    if [[ "${DRY_RUN}" -eq 1 ]]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

echo "=== 1. Installing systemd-resolved privacy drop-in (LLMNR=no, mDNS=no) ==="
run_cmd install -d -m 0755 /etc/systemd/resolved.conf.d
run_cmd install -m 0644 "${SCRIPT_DIR}/resolved/10-privacy.conf" /etc/systemd/resolved.conf.d/10-privacy.conf
run_cmd systemctl restart systemd-resolved

echo "=== 2. Applying kernel & network sysctl hardening ==="
run_cmd install -m 0644 "${SCRIPT_DIR}/sysctl/99-hardening.conf" /etc/sysctl.d/99-hardening.conf
run_cmd sysctl --system

echo "=== 3. Enabling security-only automatic updates (reboot=never) ==="
run_cmd install -m 0644 "${SCRIPT_DIR}/dnf/automatic.conf" /etc/dnf/automatic.conf
if systemctl list-unit-files dnf5-automatic.timer >/dev/null 2>&1; then
    run_cmd systemctl enable --now dnf5-automatic.timer
else
    echo "WARN: dnf5-automatic.timer not found (install dnf5-plugin-automatic); skipping timer enable."
fi

echo "=== 4. Masking passim.service (LAN P2P cache on 0.0.0.0:27500) ==="
if systemctl list-unit-files passim.service >/dev/null 2>&1; then
    run_cmd systemctl mask --now passim.service
fi

echo "=== 5. Tightening FedoraWorkstation firewalld zone ==="
if command -v firewall-cmd >/dev/null 2>&1 && systemctl is-active --quiet firewalld; then
    if firewall-cmd --permanent --zone=FedoraWorkstation --query-port=1025-65535/tcp >/dev/null 2>&1; then
        run_cmd firewall-cmd --permanent --zone=FedoraWorkstation --remove-port=1025-65535/tcp
    fi
    if firewall-cmd --permanent --zone=FedoraWorkstation --query-port=1025-65535/udp >/dev/null 2>&1; then
        run_cmd firewall-cmd --permanent --zone=FedoraWorkstation --remove-port=1025-65535/udp
    fi
    if firewall-cmd --permanent --zone=FedoraWorkstation --query-service=samba-client >/dev/null 2>&1; then
        run_cmd firewall-cmd --permanent --zone=FedoraWorkstation --remove-service=samba-client
    fi
    if [[ -n "${ALLOW_WG_PORT}" ]]; then
        run_cmd firewall-cmd --permanent --zone=FedoraWorkstation \
            --add-port="${ALLOW_WG_PORT}/udp"
    fi
    run_cmd firewall-cmd --reload
    run_cmd firewall-cmd --zone=FedoraWorkstation --list-all
fi

echo "=== Host hardening complete ==="
