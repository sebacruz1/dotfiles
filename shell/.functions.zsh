# Funciones personales de zsh

fcd()   { local d; d=$(find . -type d 2>/dev/null | fzf) && cd "$d"; }
fsel()  { local t; t=$(find . 2>/dev/null           | fzf) && echo "$t"; }

mkcd() {
  mkdir "$1" && cd "$1"
}

zshexit() {
    local nvim_pid=$(pgrep -P $$ nvim)

    if [[ -n "$nvim_pid" ]]; then
        kill -TERM "$nvim_pid"

    fi
}

fcd-widget() {
  fcd
  zle reset-prompt
}

zle -N fcd-widget

bindkey '^Y' fcd-widget

pcw() {
  ssh tablet wake-pc || return 1
  echo "Esperando a la torre..."
  until ssh -o ConnectTimeout=3 -o BatchMode=yes pc true 2>/dev/null; do
    sleep 3
  done
  echo "Encendido"
}
