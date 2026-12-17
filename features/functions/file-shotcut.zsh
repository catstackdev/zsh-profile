#!/bin/zsh

# Shared: Change directory and open editor.
_cc_dir::edit() {
  emulate -L zsh

  local dir="${1:A}"
  shift

  [[ -d "$dir" ]] || {
    print -u2 "Directory not found: $dir"
    return 1
  }

  builtin cd "$dir" || return 1
  "${EDITOR:-nvim}" "$@"
}

# Shared: Pick a file with fzf and open editor.
_cc_dir::pick() {
  emulate -L zsh

  local dir="${1:A}"
  local prompt="${2:-open file> }"
  local selected

  [[ -d "$dir" ]] || {
    print -u2 "Directory not found: $dir"
    return 1
  }

  selected=$(
    command fd --type f --hidden --exclude .git . "$dir" |
      fzf --prompt="$prompt" \
        --height=40% \
        --layout=reverse \
        --no-multi
  ) || return

  [[ -n "$selected" ]] || return

  "${EDITOR:-nvim}" "$selected"
}

# Shared: Dispatch command behavior.
_cc_dir::dispatch() {
  emulate -L zsh

  local dir="$1"
  local prompt="$2"
  shift 2

  # if [[ "${1-}" == edit ]]; then
  # if [[ "${1-}" == edit || "${1-}" == e || "${1-}" == - ]]; then
  if [[ "${1-}" == (edit|e|-) ]]; then
    shift
    _cc_dir::pick "$dir" "$prompt"
  else
    _cc_dir::edit "$dir" "$@"
  fi
}

# Commands
typeset -gA _cc_dir_commands=(
  note   "$HOME/dotfiles/cybercat/.config/cybercat/notes"
  config "$HOME/.config"
  # work   "$HOME/work"
)

typeset -gA _cc_dir_prompts=(
  note   'open note> '
  config 'open config> '
  # work   'open work> '
)

for name dir in "${(@kv)_cc_dir_commands}"; do
  functions[$name]="_cc_dir::dispatch ${(q)dir} ${(q)_cc_dir_prompts[$name]} \"\$@\""
done
