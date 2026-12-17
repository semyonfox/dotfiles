#!/usr/bin/env bash
# ~/.bashrc - Bash configuration for interactive shells
# Configuration based on Oh My Bash patterns and community best practices

# ======================================================================
# INTERACTIVE SHELL CHECK
# ======================================================================
[[ $- != *i* ]] && return

# ======================================================================
# ENVIRONMENT VARIABLES
# ======================================================================
export PATH="$HOME/.local/bin:$PATH"
export PNPM_HOME="$HOME/.local/share/pnpm"
export PATH="$PNPM_HOME/bin:$PATH"
export EDITOR='nvim'
export VISUAL='nvim'
export OLLAMA_NUM_CTX=16384   # 16k context window for Ollama models
export CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=1  # sessions started with this on only resume with it on
# antigravity (agy) usage events to alloy on this machine, then loki (job=agents). no prompts in them
export ANTIGRAVITY_OTEL_ENABLED=true
export ANTIGRAVITY_OTEL_LOGS_EXPORTER=otlp
export ANTIGRAVITY_OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:4328
export ANTIGRAVITY_OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
export ANTIGRAVITY_OTEL_EXPORTER_OTLP_INSECURE=true

# ======================================================================
# HISTORY CONFIGURATION
# ======================================================================
HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT="%F %T "
HISTIGNORE="ls:ll:la:cd:pwd:clear:history:exit"

shopt -s histappend

# Sync history across sessions
_sync_history() {
    history -a
    history -n
}
PROMPT_COMMAND="_sync_history${PROMPT_COMMAND:+;${PROMPT_COMMAND}}"

# ======================================================================
# SHELL OPTIONS
# ======================================================================
shopt -s cdspell        # Auto-correct minor spelling errors in cd
shopt -s dirspell       # Auto-correct directory names during completion
shopt -s globstar       # Enable ** recursive globbing
shopt -s checkwinsize   # Update LINES and COLUMNS after each command
shopt -s extglob        # Enable extended pattern matching

# ======================================================================
# BASH COMPLETION
# ======================================================================
if ! shopt -oq posix; then
    for completion_file in \
        /usr/share/bash-completion/bash_completion \
        /etc/bash_completion; do
        [[ -f "$completion_file" ]] && source "$completion_file" && break
    done
fi

# ======================================================================
# COLOR SUPPORT
# ======================================================================
if [[ -x /usr/bin/dircolors ]]; then
    if [[ -r ~/.dircolors ]]; then
        eval "$(dircolors -b ~/.dircolors)"
    else
        eval "$(dircolors -b)"
    fi
fi

[[ -x /usr/bin/lesspipe ]] && eval "$(SHELL=/bin/sh lesspipe)"

# ======================================================================
# TOOL INTEGRATIONS
# ======================================================================

# Node Version Manager
if [[ -d "$HOME/.nvm" ]]; then
    export NVM_DIR="$HOME/.nvm"
    [[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
    [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
fi

# Rust/Cargo
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

# Zoxide - Smarter cd
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init bash)"
    alias cdi='zi'

    # Override cd to use zoxide when appropriate
    cd() {
        if [[ $# -eq 0 ]]; then
            builtin cd ~
        elif [[ $# -eq 1 ]] && zoxide query -- "$1" &>/dev/null; then
            builtin cd "$(zoxide query -- "$1")"
        else
            builtin cd "$@"
        fi
    }
fi

# FZF - Fuzzy Finder
if [[ -f ~/.fzf.bash ]]; then
    source ~/.fzf.bash

    export FZF_DEFAULT_OPTS="
        --height 40%
        --layout=reverse
        --border
        --inline-info
        --color=fg:#e0e0e0,bg:#1a1a2e,hl:#3282b8
        --color=fg+:#ffffff,bg+:#16213e,hl+:#00d9ff
        --color=info:#a8a8a8,prompt:#3282b8,pointer:#00d9ff
        --color=marker:#00d9ff,spinner:#3282b8,header:#3282b8
    "

    # Use fd if available for better performance
    if command -v fd &>/dev/null; then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    fi

    # Custom history search with fzf
    _fzf_hist() {
        local selected
        selected="$(history | tac | awk '{$1=""; print substr($0,2)}' | fzf --tiebreak=index)"
        READLINE_LINE="$selected"
        READLINE_POINT="${#selected}"
    }
    bind -x '"\C-r": _fzf_hist'
fi

# TheFuck - Command corrector
if command -v thefuck &>/dev/null; then
    eval "$(thefuck --alias)"
    eval "$(thefuck --alias f)"
fi

# Starship Prompt
if command -v starship &>/dev/null; then
    eval "$(starship init bash)"
fi

# ======================================================================
# ALIASES - Bash git aliases adapted from Oh My Bash conventions
# ======================================================================
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi


# ======================================================================
# FUNCTIONS - Utility functions for daily workflows
# ======================================================================
if [ -f ~/.bash_functions ]; then
    . ~/.bash_functions
fi

# Show welcome message on shell start
_welcome_bar

# ======================================================================
# LOCAL OVERRIDES
# ======================================================================
# Source local bashrc if it exists (for machine-specific configs)
[[ -f ~/.bashrc.local ]] && source ~/.bashrc.local
[[ -f "$HOME/.config/dotfiles/host.bash" ]] && source "$HOME/.config/dotfiles/host.bash"
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv >/dev/null; then
    eval "$(pyenv init -)"
fi

# ======================================================================
# GAMING & DEVELOPMENT ENVIRONMENT (Hyprland/Wayland)
# ======================================================================
# Steam/Proton fixes for Hyprland Wayland
export PROTON_LOG=0                           # set to 1 for debug logs
export WINE_CPU_TOPOLOGY=4:2                  # optimize for quad-core systems
export STAGING_SHARED_MEMORY=1                # enable shared memory for Proton
export STEAM_RUNTIME_LAUNCH_DEBUG=0           # set to 1 for Steam launch debug
export SDL_VIDEODRIVER=wayland                # prefer Wayland for SDL2 apps

# PyCharm/JetBrains on Hyprland (uses QT_QPA_PLATFORM from Hyprland)
# If PyCharm crashes, temporarily use: QT_QPA_PLATFORM=xcb pycharm

# Zed alias
alias zed=zeditor

[[ -f "$HOME/.local/share/../bin/env" ]] && . "$HOME/.local/share/../bin/env"


# Added by Antigravity CLI installer
export PATH="/home/semyon/.local/bin:$PATH"

# Unity CLI
. "/home/semyon/.unity/env"

# opencode
export PATH=/home/semyon/.opencode/bin:$PATH

# Use the user-installed JDK when present.
if [ -x "$HOME/.local/share/jdks/current/bin/javac" ]; then
  export JAVA_HOME="$HOME/.local/share/jdks/current"
  export PATH="$JAVA_HOME/bin:$PATH"
fi
