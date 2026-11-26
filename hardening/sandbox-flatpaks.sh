#!/usr/bin/env bash
# ==============================================================================
# Script:      sandbox-flatpaks.sh
# Description: Zero-sudo least-privilege Flatpak sandboxing for privacy apps
#              (Wayland-only, no IPC, no host filesystem, air-gapped KeePassXC).
# ==============================================================================
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

run_cmd() {
    if [[ "${DRY_RUN}" -eq 1 ]]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

if ! command -v flatpak >/dev/null 2>&1; then
    echo "WARN: flatpak not installed; skipping sandbox overrides." >&2
    exit 0
fi

# 1. LibreWolf: Wayland-only, no IPC, downloads-only filesystem
run_cmd flatpak override --user \
    --unshare=ipc \
    --nosocket=x11 \
    --nosocket=fallback-x11 \
    --socket=wayland \
    --nofilesystem=home \
    --nofilesystem=host \
    --filesystem=xdg-download \
    io.gitlab.librewolf-community

# 2. KeePassXC: air-gapped (no network!), Wayland-only, scoped strictly to ~/Vault
run_cmd mkdir -p -m 0700 "${HOME}/Vault"
run_cmd flatpak override --user \
    --unshare=network \
    --nosocket=x11 \
    --nosocket=fallback-x11 \
    --socket=wayland \
    --nofilesystem=home \
    --nofilesystem=host \
    --filesystem=~/Vault:create \
    org.keepassxc.KeePassXC

# 3. Tor Browser Launcher: Wayland-only, no IPC, zero host filesystem access
run_cmd flatpak override --user \
    --unshare=ipc \
    --nosocket=x11 \
    --nosocket=fallback-x11 \
    --socket=wayland \
    --nofilesystem=home \
    --nofilesystem=host \
    --env=MOZ_ENABLE_WAYLAND=1 \
    --env=QT_QPA_PLATFORM=wayland \
    org.torproject.torbrowser-launcher

echo "INFO: Flatpak least-privilege sandbox overrides applied."
