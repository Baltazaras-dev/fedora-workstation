#!/usr/bin/env bash
# ==============================================================================
# Script:      bootstrap.sh
# Description: Modular, idempotent Fedora DevOps workstation bootstrapper.
#              Installs dotfiles, privacy browser configs, Flatpak sandboxes,
#              and user packages without ever running sudo silently.
# Usage:       ./bootstrap.sh [--dotfiles] [--browsers] [--packages] [--all] [--dry-run]
# ==============================================================================
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
DO_DOTFILES=0
DO_BROWSERS=0
DO_PACKAGES=0

if [[ "$#" -eq 0 ]]; then
    DO_DOTFILES=1
    DO_BROWSERS=1
fi

for arg in "$@"; do
    case "${arg}" in
        --dry-run) DRY_RUN=1 ;;
        --dotfiles) DO_DOTFILES=1 ;;
        --browsers) DO_BROWSERS=1 ;;
        --packages) DO_PACKAGES=1 ;;
        --all)
            DO_DOTFILES=1
            DO_BROWSERS=1
            DO_PACKAGES=1
            ;;
        -h|--help)
            echo "Usage: $0 [--dotfiles] [--browsers] [--packages] [--all] [--dry-run]"
            echo "Note: Host-level root hardening is kept explicit -> sudo bash hardening/apply-host-hardening.sh"
            exit 0
            ;;
        *)
            echo "ERROR: Unknown option: ${arg}" >&2
            exit 2
            ;;
    esac
done

run_cmd() {
    if [[ "${DRY_RUN}" -eq 1 ]]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

install_dotfiles() {
    echo "=== Installing terminal & editor dotfiles ==="
    run_cmd mkdir -p \
        "${HOME}/.config/alacritty/themes" \
        "${HOME}/.config/tmux/themes" \
        "${HOME}/.config/btop/themes" \
        "${HOME}/.config/yazi/themes" \
        "${HOME}/.config/fastfetch" \
        "${HOME}/.config/nvim/colors" \
        "${HOME}/.config/Code/User" \
        "${HOME}/.config/dunst" \
        "${HOME}/.config/hypr"

    run_cmd cp "${REPO_ROOT}/dotfiles/zsh/.zshrc" "${HOME}/.zshrc"
    run_cmd cp "${REPO_ROOT}/dotfiles/alacritty/alacritty.toml" "${HOME}/.config/alacritty/alacritty.toml"
    run_cmd cp "${REPO_ROOT}"/dotfiles/alacritty/themes/*.toml "${HOME}/.config/alacritty/themes/"
    run_cmd cp "${REPO_ROOT}/dotfiles/tmux/tmux.conf" "${HOME}/.config/tmux/tmux.conf"
    run_cmd install -m 0755 "${REPO_ROOT}/dotfiles/tmux/cyber-hud.sh" "${HOME}/.config/tmux/cyber-hud.sh"
    run_cmd cp "${REPO_ROOT}"/dotfiles/tmux/themes/*.conf "${HOME}/.config/tmux/themes/"
    run_cmd cp "${REPO_ROOT}/dotfiles/btop/btop.conf" "${HOME}/.config/btop/btop.conf"
    run_cmd cp "${REPO_ROOT}"/dotfiles/btop/themes/*.theme "${HOME}/.config/btop/themes/"
    run_cmd cp "${REPO_ROOT}/dotfiles/yazi/yazi.toml" "${HOME}/.config/yazi/yazi.toml"
    run_cmd cp "${REPO_ROOT}"/dotfiles/yazi/themes/*.toml "${HOME}/.config/yazi/themes/"
    run_cmd ln -sfn "${HOME}/.config/yazi/themes/cyberpunk-neon.toml" "${HOME}/.config/yazi/theme.toml"
    run_cmd cp "${REPO_ROOT}/dotfiles/fastfetch/config.jsonc" "${HOME}/.config/fastfetch/config.jsonc"
    run_cmd cp "${REPO_ROOT}/dotfiles/fastfetch/cyberpunk.txt" "${HOME}/.config/fastfetch/cyberpunk.txt"
    run_cmd cp "${REPO_ROOT}/dotfiles/nvim/init.lua" "${HOME}/.config/nvim/init.lua"
    run_cmd cp "${REPO_ROOT}"/dotfiles/nvim/colors/*.lua "${HOME}/.config/nvim/colors/"
    run_cmd cp "${REPO_ROOT}/dotfiles/vscode/settings.json" "${HOME}/.config/Code/User/settings.json"
    run_cmd cp "${REPO_ROOT}/dotfiles/vscode/code-flags.conf" "${HOME}/.config/code-flags.conf"
    run_cmd cp "${REPO_ROOT}/dotfiles/dunst/dunstrc" "${HOME}/.config/dunst/dunstrc"
    run_cmd cp "${REPO_ROOT}/dotfiles/hypr/hypridle.conf" "${HOME}/.config/hypr/hypridle.conf"
}

install_browsers() {
    echo "=== Applying LibreWolf overrides & Flatpak least-privilege sandboxes ==="
    local lw_dir="${HOME}/.var/app/io.gitlab.librewolf-community/.librewolf"
    run_cmd mkdir -p "${lw_dir}"
    run_cmd cp "${REPO_ROOT}/hardening/browsers/librewolf.overrides.cfg" "${lw_dir}/librewolf.overrides.cfg"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
        bash "${REPO_ROOT}/hardening/sandbox-flatpaks.sh" --dry-run
    else
        bash "${REPO_ROOT}/hardening/sandbox-flatpaks.sh"
    fi
}

install_user_packages() {
    echo "=== User-space packages (Flatpak + pipx) ==="
    if command -v flatpak >/dev/null 2>&1; then
        run_cmd flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        while IFS= read -r app; do
            [[ -z "${app}" || "${app}" == \#* ]] && continue
            run_cmd flatpak install --user -y flathub "${app}"
        done < "${REPO_ROOT}/packages/flatpak.txt"
    fi
    if command -v pipx >/dev/null 2>&1; then
        while IFS= read -r tool; do
            [[ -z "${tool}" || "${tool}" == \#* ]] && continue
            run_cmd pipx install "${tool}"
        done < "${REPO_ROOT}/packages/pipx.txt"
    fi
    echo "NOTE: Install Fedora RPM packages explicitly with sudo:"
    echo "      sudo dnf install -y \$(grep -vE '^\\s*(#|$)' ${REPO_ROOT}/packages/dnf.txt)"
}

[[ "${DO_PACKAGES}" -eq 1 ]] && install_user_packages
[[ "${DO_DOTFILES}" -eq 1 ]] && install_dotfiles
[[ "${DO_BROWSERS}" -eq 1 ]] && install_browsers

echo "=== Workstation bootstrap complete ==="
echo "Optional root host hardening (review first):"
echo "  sudo bash ${REPO_ROOT}/hardening/apply-host-hardening.sh"
