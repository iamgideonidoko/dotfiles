##############################################################################
# DO_NOT_BACK_UP_FILE
##############################################################################

# Load ZSH Env
if [[ -f "$HOME/dotfiles/zsh/.env" ]]; then
  set -a
  source "$HOME/dotfiles/zsh/.env"
  set +a
fi

##############################################################################

# Homebrew setup (macOS)
if [[ -x /opt/homebrew/bin/brew ]]; then
  export HOMEBREW_PREFIX="/opt/homebrew"
  export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
  export HOMEBREW_REPOSITORY="/opt/homebrew"
  export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
  export MANPATH="/opt/homebrew/share/man${MANPATH+:$MANPATH}:"
  export INFOPATH="/opt/homebrew/share/info:${INFOPATH+:$INFOPATH}"
fi

export XDG_CONFIG_HOME="$HOME/.config"
if [[ "$(uname -s)" == Darwin ]]; then
  export SHELL=/bin/zsh
else
  export SHELL=/usr/bin/zsh
fi
export RAINFROG_CONFIG="$XDG_CONFIG_HOME/rainfrog"
export LC_ALL=en_US.UTF-8
export LC_CTYPE=en_US.UTF-8
export HOMEBREW_NO_AUTO_UPDATE=1

# Prepend to system path
export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH"

export FUNCNEST=100

# Enable Starship prompt
if command -v starship &>/dev/null; then
  export STARSHIP_CONFIG="$HOME/.config/starship.toml"
  if [[ "${widgets['zle-keymap-select']#user:}" == "starship_zle-keymap-select" ||
    "${widgets['zle-keymap-select']#user:}" == "starship_zle-keymap-select-wrapped" ]]; then
    zle -N zle-keymap-select ""
  fi
  eval "$(starship init zsh)"
fi

# Set path variable without calling brew command (fast)
if [[ -d /opt/homebrew ]]; then
  BREW_PREFIX="/opt/homebrew"
elif [[ -d /usr/local ]]; then
  BREW_PREFIX="/usr/local"
fi

if [[ -d "$BREW_PREFIX/share/zsh-completions" ]]; then
  fpath+="$BREW_PREFIX/share/zsh-completions"
fi

# Ensure fzf-tab installed
if [[ ! -d "$HOME/.zsh/fzf-tab" ]]; then
  git clone https://github.com/Aloxaf/fzf-tab "$HOME/.zsh/fzf-tab"
fi

# fzf-tab MUST load before compinit
if [[ -f "$HOME/.zsh/fzf-tab/fzf-tab.plugin.zsh" ]]; then
  source "$HOME/.zsh/fzf-tab/fzf-tab.plugin.zsh"
fi

if [[ -f "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
elif [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

if [[ -f "$BREW_PREFIX/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh" ]]; then
  source "$BREW_PREFIX/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh"
fi

if [[ -f "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
elif [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

[[ -d /usr/share/zsh/site-functions ]] && fpath+=(/usr/share/zsh/site-functions)

# Initialize completions after fzf-tab
autoload -Uz compinit && compinit -u

# zoxide setup
if command -v zoxide &>/dev/null; then
  eval "$(zoxide init zsh)"
  alias cd='z'
  alias cdd='z -'
fi

##############################################################################
# Keybindings
bindkey -v
if [[ "$OSTYPE" == linux* ]]; then
  # Let Backspace erase text typed before returning to insert mode.
  bindkey -M viins '^?' backward-delete-char
  bindkey -M viins '^H' backward-delete-char
fi
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^[w' kill-region

##############################################################################
caff() {
  if pgrep -x caffeinate >/dev/null; then
    killall caffeinate
    echo "OFF"
  else
    caffeinate -di &
    echo "ON"
  fi
}

##############################################################################
# History settings
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory sharehistory hist_ignore_space hist_ignore_all_dups hist_save_no_dups hist_ignore_dups hist_find_no_dups

##############################################################################
# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

##############################################################################
# Execution time tool
zmodload zsh/datetime

preexec() {
  timer=$EPOCHREALTIME
}

precmd() {
  if [[ -n $timer ]]; then
    local elapsed=$((EPOCHREALTIME - timer))
    printf 'Execution time: %.2fs\n' "$elapsed"
    unset timer
  fi
}

##############################################################################
# ALIASES
alias v='vim'
alias vv='vim --cmd "let g:vimrc_use_ai = 1"'
alias n='nvim'
alias nv='nvim'
alias t='tuicr'
alias lg='lazygit'
alias lzd='lazydocker'
alias c='clear'
alias python='python3'
alias history='history -30'
alias x='exit'
alias cx='env -u OPENAI_BASE_URL codex'
alias cxe='env -u OPENAI_BASE_URL codex -p economy'
alias cxd='env -u OPENAI_BASE_URL codex -p deep'
alias cxw='env -u OPENAI_BASE_URL codex -p work'
alias codex-economy='cxe'
alias codex-deep='cxd'
alias codex-work='cxw'
alias codex-headroom='cxh'
cxh() {
  HEADROOM_MODE=cache HEADROOM_TELEMETRY=off HEADROOM_LOSSLESS=1 \
    HEADROOM_NO_READ_LIFECYCLE=1 \
    HEADROOM_DISABLE_KOMPRESS=1 HEADROOM_DISABLE_KOMPRESS_FALLBACK=1 \
    headroom wrap codex --port 8788 --no-mcp --code-memory serena -- -p headroom "$@"
}
alias b='terminal-browser'

# kanata-bin ships `kanata` without command actions. This config uses command
# actions for Omarchy launch-or-focus, so use its explicitly enabled binary.
if command -v kanata_cmd_allowed &>/dev/null; then
  alias kanata='kanata_cmd_allowed'
fi

if command -v yazi &>/dev/null; then
  alias y='yazi'
fi

if command -v eza &>/dev/null; then
  alias ls='eza'
  alias ll='eza -lhg'
  alias lla='eza -alhg'
  alias tree='eza --tree'
else
  alias ls='ls --color'
  alias ll='ls -lh'
  alias lla='ls -alh'
fi

if command -v bat &>/dev/null; then
  alias cat='bat --paging=never --style=plain'
  alias catt='bat'
  alias cata='bat --show-all --paging=never --style=plain'
fi

if command -v btop &>/dev/null; then
  alias top='btop'
fi

if [[ -f "$HOME/dotfiles/zsh/git.sh" ]]; then
  source "$HOME/dotfiles/zsh/git.sh"
fi

if command -v fastfetch &>/dev/null; then
  alias ff='fastfetch'
  alias ffm='fastfetch --structure "Title:OS:Kernel:Uptime:CPU:CPU_cores:GPU:Memory:Resolution:Hostname:Shell:Packages:Disk:Battery" '
fi

if [[ -f "$HOME/dotfiles/zsh/window-manager.sh" ]]; then
  source "$HOME/dotfiles/zsh/window-manager.sh"
fi

##############################################################################
# Android SDK tools
if [[ -d "/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home" ]]; then
  export JAVA_HOME=/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home
fi

if [[ -d "$HOME/Library/Android/sdk" ]]; then
  export ANDROID_HOME="$HOME/Library/Android/sdk"
  export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/tools:$ANDROID_HOME/tools/bin:$ANDROID_HOME/platform-tools:$PATH"
fi

##############################################################################
# MySQL
if [[ -d "/opt/homebrew/opt/mysql-client/bin" ]]; then
  export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"
fi

##############################################################################
# Ollama
export OLLAMA_CONTEXT_LENGTH=16384

##############################################################################
# Go bin path
if [[ -d "$HOME/go/bin" ]]; then
  export PATH="$PATH:$HOME/go/bin"
fi

##############################################################################
# Tmux Plugin Manager
if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi

##############################################################################
# Mise must activate last so managed runtimes win PATH resolution.
if command -v mise &>/dev/null; then
  eval "$(mise activate zsh)"
fi
