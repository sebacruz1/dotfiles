# ==== Historial y opciones
HISTFILE="$HOME/.zsh_history"
HISTSIZE=200000
SAVEHIST=200000
setopt APPEND_HISTORY INC_APPEND_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE hup

if [[ -n "$TMUX" && -n "$TMUX_PANE" ]]; then
  _pane_key="$(tmux display-message -p -t "$TMUX_PANE" '#S_#I_#P' 2>/dev/null)"
  if [[ -n "$_pane_key" ]]; then
    _global_histfile="$HISTFILE"
    _pane_histdir="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/tmux-history"
    [[ -d "$_pane_histdir" ]] || mkdir -p "$_pane_histdir"
    fc -R "$_global_histfile"
    HISTFILE="$_pane_histdir/${_pane_key//[^A-Za-z0-9_.-]/_}"
    [[ -f "$HISTFILE" ]] && fc -R "$HISTFILE"

    _pane_hist_to_global() {
      local nl=$'\n'
      local cmd="${1%$'\n'}"
      [[ -z "$cmd" || "$cmd" == ' '* ]] && return 0
      print -r -- "${cmd//$nl/\\$nl}" >>"$_global_histfile"
      return 0
    }
    autoload -Uz add-zsh-hook
    add-zsh-hook zshaddhistory _pane_hist_to_global
  fi
  unset _pane_key
fi

export EDITOR=nvim
export VISUAL=nvim
export MANPAGER="nvim +Man!"
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_DEFAULT_OPTS='--color=bg+:#2d4f67,bg:#1f1f28,hl:#7e9cd8,fg:#dcd7ba,prompt:#7fb4ca --height 40% --layout=reverse'

if command -v brew >/dev/null 2>&1; then
  _brew_cache="$HOME/.cache/zsh/brew_env.zsh"
  if [[ ! -f "$_brew_cache" ]]; then
    brew shellenv > "$_brew_cache"
  fi
  source "$_brew_cache"
  [[ -d "$HOMEBREW_PREFIX/share/zsh/site-functions" ]] && fpath+=("$HOMEBREW_PREFIX/share/zsh/site-functions")
fi

[[ -d /usr/share/zsh/site-functions ]] && fpath+=("/usr/share/zsh/site-functions")

export ZSH_CACHE_DIR="$HOME/.cache/zsh"
[[ ! -d "$ZSH_CACHE_DIR/completions" ]] && mkdir -p "$ZSH_CACHE_DIR/completions"

autoload -Uz compinit
compinit -C

zstyle ':completion:*' menu no
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' completer _extensions _complete _approximate _ignored
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*' 'm:{a-zA-Z}={A-Za-z} r:|[._-]=* r:|=* l:|=* r:|=*'
zstyle ':fzf-tab:*' fzf-flags '--color=bg+:#2d4f67,bg:#1f1f28,hl:#7e9cd8,fg:#dcd7ba,prompt:#7fb4ca'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons --git $realpath'
zstyle ':fzf-tab:complete:php:argument-1' fzf-preview '[[ $word == "artisan" ]] && php artisan help $word || echo "No es un comando de artisan"'
zstyle ':fzf-tab:complete:git-(checkout|show|diff):*' fzf-preview 'git show --color=always $word | delta --line-numbers'

if command -v brew >/dev/null 2>&1; then
  [[ -r "$HOMEBREW_PREFIX/opt/antidote/share/antidote/antidote.zsh" ]] && source "$HOMEBREW_PREFIX/opt/antidote/share/antidote/antidote.zsh"
else
  if [[ -r "/usr/share/zsh-antidote/antidote.zsh" ]]; then
    source "/usr/share/zsh-antidote/antidote.zsh"
  elif [[ -r "$HOME/.antidote/antidote.zsh" ]]; then
    source "$HOME/.antidote/antidote.zsh"
  fi
fi

ZPLUGINS="${ZDOTDIR:-$HOME}/.zsh_plugins.txt"
ZSTATIC="${ZDOTDIR:-$HOME}/.zsh_plugins.zsh"

if [[ ! -f "$ZPLUGINS" || "${ZDOTDIR:-$HOME}/.zshrc" -nt "$ZPLUGINS" ]]; then
  cat > "$ZPLUGINS" <<'EOF'
ohmyzsh/ohmyzsh path:plugins/git
ohmyzsh/ohmyzsh path:plugins/composer
ohmyzsh/ohmyzsh path:plugins/laravel
ohmyzsh/ohmyzsh path:plugins/npm
ohmyzsh/ohmyzsh path:plugins/docker
ohmyzsh/ohmyzsh path:plugins/docker-compose
ohmyzsh/ohmyzsh path:plugins/sudo
paulirish/git-open
fdellwing/zsh-bat
wbingli/zsh-claudecode-completion
Aloxaf/fzf-tab
zdharma-continuum/fast-syntax-highlighting
EOF
fi

if [[ ! -f "$ZSTATIC" || "$ZPLUGINS" -nt "$ZSTATIC" ]]; then
  antidote bundle < "$ZPLUGINS" > "$ZSTATIC"
fi
source "$ZSTATIC"

(( $+functions[compdef] )) && autoload -Uz _claude && compdef _claude claude

if command -v brew >/dev/null 2>&1; then
  FZF_PREFIX="$HOMEBREW_PREFIX/opt/fzf"
  [[ -r "$FZF_PREFIX/shell/key-bindings.zsh" ]] && source "$FZF_PREFIX/shell/key-bindings.zsh"
  [[ -r "$FZF_PREFIX/shell/completion.zsh"   ]] && source "$FZF_PREFIX/shell/completion.zsh"
else
  [[ -r "/usr/share/fzf/key-bindings.zsh" ]] && source "/usr/share/fzf/key-bindings.zsh"
  [[ -r "/usr/share/fzf/completion.zsh"   ]] && source "/usr/share/fzf/completion.zsh"
fi

bindkey -v
export KEYTIMEOUT=20

autoload -Uz bracketed-paste-magic
zle -N bracketed-paste bracketed-paste-magic

[[ -r ~/.aliases.zsh   ]] && source ~/.aliases.zsh
[[ -r ~/.functions.zsh ]] && source ~/.functions.zsh
[[ -f "$HOME/.aliases.local.zsh" ]] && source "$HOME/.aliases.local.zsh"

[[ -d /usr/local/mysql/bin ]] && export PATH="/usr/local/mysql/bin:$PATH"
export PATH="$PATH:$HOME/.config/composer/vendor/bin"
export PATH="$HOME/.local/bin:$PATH"

[[ -f "$HOME/.deno/env" ]] && source "$HOME/.deno/env"

if command -v zoxide >/dev/null 2>&1; then eval "$(zoxide init zsh)"; fi
if command -v starship >/dev/null 2>&1; then eval "$(starship init zsh)"; fi

