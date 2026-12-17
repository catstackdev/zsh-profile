#!/bin/zsh

# Pick a zk note with fzf
_zk_pick() {
  local dir="$1"
  local prompt="${2:-Note > }"
  local selected
  local preview
  local display

  [[ -z "$dir" ]] && return 1

  command -v fzf >/dev/null 2>&1 || {
    echo "Error: fzf is not installed"
    return 1
  }

  if command -v bat >/dev/null 2>&1; then
    preview='bat --style=plain --color=always -- "$1"'
  else
    preview='cat -- "$1"'
  fi

  if [[ "$dir" == "projects" ]]; then
    display='2..'
  else
    display='3'
  fi

  selected=$(
    zk list "$dir" \
      --quiet \
      --format $'{{path}}\t{{path}}\t{{title}}' |
      awk -F '\t' -v dir="$dir" '{
        path = $1
        sub("^" dir "/", "", path)
        print $1 "\t" path "\t" $3
      }' |
      fzf \
        --delimiter='\t' \
        --with-nth="$display" \
        --prompt="$prompt" \
        --preview="sh -c '$preview' _ '$ZK_NOTEBOOK_DIR/{1}'"
  ) || return 1

  [[ -n "$selected" ]] || return 1

  print -r -- "${selected%%$'\t'*}"
}
