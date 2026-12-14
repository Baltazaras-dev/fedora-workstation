# ==============================================================================
# Portable Fedora DevOps Zsh Configuration (Oh My Zsh + fzf + zoxide + yazi)
# ==============================================================================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"

zstyle ':omz:update' mode reminder
ENABLE_CORRECTION="true"
COMPLETION_WAITING_DOTS="true"

plugins=(git zsh-autosuggestions zsh-syntax-highlighting fzf)
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
else
    [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
        source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
        source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

export PATH="$HOME/.local/bin:$PATH"
export EDITOR="nvim"
export VISUAL="nvim"

# Quality-of-life aliases
if command -v eza >/dev/null 2>&1; then
    alias ls="eza"
    alias ll="eza -la --git"
fi
alias hud="fastfetch"

# FZF Obsidian & Amber Palette & Ergonomics
export FZF_DEFAULT_OPTS=" \
--color=bg+:#171b26,bg:#0b0d12,spinner:#e5a94c,hl:#9d7cd8 \
--color=fg:#ede9e0,header:#d95b7a,info:#d4a65a,pointer:#e5a94c \
--color=marker:#6ec49c,fg+:#ede9e0,prompt:#e5a94c,hl+:#e5a94c \
--color=border:#262b38 \
--border=rounded \
--layout=reverse \
--inline-info \
--height=60% \
--preview-window=right:55%:wrap"

export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git --exclude node_modules --exclude .cache"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :300 {} 2>/dev/null || cat {}'"
export FZF_ALT_C_COMMAND="fd --type d --hidden --exclude .git --exclude node_modules --exclude .cache"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {} 2>/dev/null | head -100'"

# Zoxide smart directory jumping
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# Yazi shell wrapper: tracks CWD on exit
function y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# Fuzzy full-text search (rgf): Ripgrep + bat preview -> jump straight into Neovim
rgf() {
    local file line
    read -r file line <<<"$(rg --line-number --no-heading --color=always --smart-case "${*:-}" 2>/dev/null | \
        fzf --ansi \
            --color "hl:-1:underline,hl+:-1:underline:reverse" \
            --delimiter : \
            --preview 'bat --color=always --highlight-line {2} {1} 2>/dev/null' \
            --preview-window 'right:60%:+{2}-5' | \
        awk -F: '{print $1, $2}')"
    if [[ -n "$file" ]]; then
        ${EDITOR:-nvim} "+$line" "$file"
    fi
}

# Source optional machine-local overrides (never tracked in git)
if [[ -r "$HOME/.zshrc.local" ]]; then
    source "$HOME/.zshrc.local"
fi
