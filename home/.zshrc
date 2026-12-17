# ASCII BOAT SHELL INTEGRATION START boat
case ":$PATH:" in
  *":/home/semyon/.ascii/bin:"*) ;;
  *) PATH="/home/semyon/.ascii/bin:$PATH" ;;
esac
export PATH
# ASCII BOAT SHELL INTEGRATION END boat

#!/usr/bin/env zsh
# ~/.zshrc - Zsh configuration with Oh My Zsh integration
# Configuration built on Oh My Zsh framework with community best practices

# ======================================================================
# OH MY ZSH CONFIGURATION
# ======================================================================
export ZSH="$HOME/.oh-my-zsh"

# Disable oh-my-zsh themes (we use Starship)
ZSH_THEME=""

# Oh My Zsh settings
zstyle ':omz:update' mode auto
zstyle ':omz:update' frequency 13
# ENABLE_CORRECTION="true"  # Disabled - too aggressive with directory names
COMPLETION_WAITING_DOTS="true"
DISABLE_UNTRACKED_FILES_DIRTY="true"

# Oh My Zsh plugins
plugins=(
    git
    docker
    kubectl
    npm
    pip
    python
    rust
    sudo
    command-not-found
    colored-man-pages
    zsh-syntax-highlighting
    zsh-autosuggestions
)

# Load Oh My Zsh
source $ZSH/oh-my-zsh.sh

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
SAVEHIST=100000
HISTFILE=~/.zsh_history
setopt HIST_IGNORE_ALL_DUPS     # Remove older duplicate entries from history
setopt HIST_REDUCE_BLANKS       # Remove superfluous blanks from history items
setopt HIST_VERIFY              # Don't execute immediately upon history expansion
setopt SHARE_HISTORY            # Share history between all sessions
setopt EXTENDED_HISTORY         # Record timestamp of command in HISTFILE
setopt HIST_IGNORE_SPACE        # Don't record commands starting with space
setopt INC_APPEND_HISTORY       # Write to history file immediately

# ======================================================================
# ZSH OPTIONS
# ======================================================================
setopt AUTO_CD              # Auto cd when typing directory name
setopt AUTO_PUSHD           # Push old directory onto stack on cd
setopt PUSHD_IGNORE_DUPS    # Don't push multiple copies
setopt PUSHD_SILENT         # Don't print directory stack
# setopt CORRECT            # Spelling correction - disabled, too aggressive
setopt EXTENDED_GLOB        # Extended globbing features
setopt NO_BEEP              # Disable beep on error
setopt INTERACTIVE_COMMENTS # Allow comments in interactive shell

# ======================================================================
# ZSH COMPLETION SYSTEM (Additional styling)
# ======================================================================
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' rehash true
zstyle ':completion:*' squeeze-slashes true

# ======================================================================
# KEY BINDINGS
# ======================================================================
# Better history navigation
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search    # Up arrow
bindkey "^[[B" down-line-or-beginning-search  # Down arrow
bindkey "^P" up-line-or-beginning-search
bindkey "^N" down-line-or-beginning-search

# Other useful bindings
bindkey "^[[H" beginning-of-line  # Home
bindkey "^[[F" end-of-line        # End
bindkey "^[[3~" delete-char       # Delete
bindkey "^[[1;5C" forward-word    # Ctrl+Right
bindkey "^[[1;5D" backward-word   # Ctrl+Left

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
    eval "$(zoxide init zsh)"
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
if [[ -f ~/.fzf.zsh ]]; then
    source ~/.fzf.zsh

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
fi

# TheFuck - Command corrector
if command -v thefuck &>/dev/null; then
    eval "$(thefuck --alias)"
    eval "$(thefuck --alias f)"
fi

# Starship Prompt (loaded AFTER oh-my-zsh to override theme)
if command -v starship &>/dev/null; then
    eval "$(starship init zsh)"
fi

# ======================================================================
# ALIASES
# ======================================================================
if [[ -f ~/.zsh_aliases ]]; then
    source ~/.zsh_aliases
fi

# ======================================================================
# FUNCTIONS
# ======================================================================
if [[ -f ~/.zsh_functions ]]; then
    source ~/.zsh_functions
fi

# Show welcome message on shell start
_welcome_bar

# ======================================================================
# LOCAL OVERRIDES
# ======================================================================
# Source local zshrc if it exists (for machine-specific configs)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
[[ -f "$HOME/.config/dotfiles/host.zsh" ]] && source "$HOME/.config/dotfiles/host.zsh"

# Pyenv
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

# ======================================================================
# ZSH SYNTAX HIGHLIGHTING (must be at the end)
# ======================================================================
# If installed via pacman instead of oh-my-zsh plugin
[[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ======================================================================
# ZSH AUTOSUGGESTIONS
# ======================================================================
# If installed via pacman instead of oh-my-zsh plugin
[[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# Autosuggestions color
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

# opencode
export PATH=/home/semyon/.opencode/bin:$PATH

# Zed alias
alias zed=zeditor

# pnpm
export PNPM_HOME='/home/semyon/.local/share/pnpm'
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Vite+ bin (https://viteplus.dev)
[[ -f "$HOME/.vite-plus/env" ]] && . "$HOME/.vite-plus/env"

[[ -f "$HOME/.local/share/../bin/env" ]] && . "$HOME/.local/share/../bin/env"


# Added by Antigravity CLI installer
export PATH="/home/semyon/.local/bin:$PATH"

# KDB-X Installation Configuration - Sun 13 Sep 15:41:41 IST 2026
export PATH="/home/semyon/.kx/bin:$PATH"
# End KDB-X Installation Configuration

# Use the user-installed JDK when present.
if [ -x "$HOME/.local/share/jdks/current/bin/javac" ]; then
  export JAVA_HOME="$HOME/.local/share/jdks/current"
  export PATH="$JAVA_HOME/bin:$PATH"
fi

# ASCII BOAT SHELL INTEGRATION START boat
boat() {
  current_file=$(mktemp)
  convo_file=$(mktemp)
  old_current_file=${BOAT_CURRENT_ID_FILE-}
  old_convo_file=${BOAT_CURRENT_CONVO_FILE-}
  export BOAT_CURRENT_ID_FILE="$current_file"
  export BOAT_CURRENT_CONVO_FILE="$convo_file"
  command "/home/semyon/.ascii/bin/boat" "$@"
  boat_status=$?
  if [ "$boat_status" -eq 0 ]; then
    case "${1:-}" in
      new|start|fork)
        if [ -s "$current_file" ]; then
          current_id=$(tr -d '[:space:]' < "$current_file")
          if [ -n "$current_id" ]; then export BOAT_CURRENT_ID="$current_id"; fi
        fi
        ;;
    esac
    case "${1:-}" in
      prompt)
        if [ -s "$convo_file" ]; then
          IFS= read -r current_convo < "$convo_file" || current_convo=""
          if [ -n "$current_convo" ]; then export BOAT_CURRENT_CONVO="$current_convo"; fi
        fi
        ;;
    esac
  fi
  if [ -n "$old_current_file" ]; then export BOAT_CURRENT_ID_FILE="$old_current_file"; else unset BOAT_CURRENT_ID_FILE; fi
  if [ -n "$old_convo_file" ]; then export BOAT_CURRENT_CONVO_FILE="$old_convo_file"; else unset BOAT_CURRENT_CONVO_FILE; fi
  rm -f "$current_file" "$convo_file"
  return "$boat_status"
}
# ASCII BOAT SHELL INTEGRATION END boat
