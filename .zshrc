# Zap plugin manager
[ -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ] && source "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh"

# zsh-vi-mode config — must be set before the plug call
ZVM_ESCAPE_KEYTIMEOUT=0.01  # 10ms, matches fish_escape_delay_ms

# fzf keybindings get clobbered by zsh-vi-mode; re-apply them after init
function zvm_after_init() {
  command -v fzf &>/dev/null && source <(fzf --zsh)
}

# Plugins
plug "zsh-users/zsh-autosuggestions"
plug "zap-zsh/supercharge"
plug "zsh-users/zsh-syntax-highlighting"
plug "jeffreytse/zsh-vi-mode"

# --- History (fish parity) ---
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY          # share history across sessions like fish
setopt HIST_IGNORE_ALL_DUPS   # deduplicate, keeping newest
setopt HIST_IGNORE_SPACE      # don't record commands prefixed with space
setopt HIST_REDUCE_BLANKS

# --- Directory navigation (fish parity) ---
setopt AUTO_PUSHD             # every cd pushes to stack (fish-like dir history)
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# --- Environment ---
export EDITOR="nvim"
export VISUAL="nvim"
export VCPKG_ROOT=/Users/trent/vcpkg

# --- PATH ---
export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"
export PATH="/Users/tbuckholz/.local/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/Development/chalk/cli:$PATH"
export CHALK_INSTALL="$HOME/.chalk"
export PATH="$CHALK_INSTALL/bin:$PATH"
[[ -n "$VIRTUAL_ENV" ]] && export PATH="$VIRTUAL_ENV/bin:$PATH"
if command -v go &>/dev/null; then
  export PATH="$PATH:$(go env GOPATH)/bin"
fi

# --- Cargo ---
. "$HOME/.cargo/env"

# --- NVM ---
export NVM_DIR="$HOME/.nvm"
() {
  local -a node_bins=("$NVM_DIR"/versions/node/v22.*/bin(N/n))
  (( $#node_bins )) && export PATH="$node_bins[-1]:$PATH"
}

nvm() {
  local nvm_script
  for nvm_script in /opt/homebrew/opt/nvm/nvm.sh "$NVM_DIR/nvm.sh"; do
    if [[ -s "$nvm_script" ]]; then
      unfunction nvm
      source "$nvm_script" --no-use
      [[ -s /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm ]] &&
        source /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm
      nvm "$@"
      return
    fi
  done
  print -u2 'NVM is not installed.'
  return 127
}

# --- jj completion ---
if command -v jj &>/dev/null; then
  source <(COMPLETE=zsh jj)
fi

# --- Aliases ---
alias python=python3

# --- Functions ---
cdf() {
  local dir
  dir=$(fd -t d . ~ | fzf)
  [[ -n "$dir" ]] && cd "$dir"
}

lint_files() {
  local files
  files=$(jj diff --name-only | tr '\n' ' ')
  [[ -z "${files// }" ]] && { echo "No changed files in jj diff."; return 0; }
  pre-commit run --files $files
}

source_dev_env_chalk() {
  local env_file=/Users/trent/Development/chalk/chalk-private/development.env
  [[ -f "$env_file" ]] || { echo "Missing $env_file" >&2; return 1; }
  set -a; source "$env_file"; set +a
}

chalklocal() {
  local original_dir="$PWD"
  cd ~/Development/chalk/cli || return 1
  GOOS=darwin GOARCH=arm64 go build -o chalk || { cd "$original_dir"; return 1; }
  cd "$original_dir"
  ~/Development/chalk/cli/chalk "$@"
}

# --- System limits (fish parity) ---
ulimit -n 65536

# --- Bun ---
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

[ -f /opt/homebrew/share/rexurrect/rexurrect.plugin.zsh ] && source /opt/homebrew/share/rexurrect/rexurrect.plugin.zsh

if command -v oh-my-posh &>/dev/null; then
  eval "$(oh-my-posh init zsh --config "$HOME/dotfiles/oh-my-posh/compact.omp.json")"
else
  PROMPT='%F{cyan}%1~%f %(?.%F{green}.%F{red})❯%f '
fi
