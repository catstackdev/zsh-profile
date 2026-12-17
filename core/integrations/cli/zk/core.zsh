#!/bin/zsh

export ZK_NOTEBOOK_DIR="$HOME/personal-notes"

zk() {
  (
    cd "$ZK_NOTEBOOK_DIR" || return
    command zk "$@"
  )
}

alias zn='zk new inbox --title'
alias zd='zk new daily --no-input'
alias zf='zk edit --interactive'
alias zs='zk list --interactive'

# Find existing note by title, otherwise create it
zknew() {
  local dir="$1"
  local title="$2"
  local existing

  [[ -z "$dir" || -z "$title" ]] && {
    echo "Usage: zknew <directory> <title>"
    return 1
  }

  existing=$(
    zk list "$dir" \
      --quiet \
      --format '{{path}}' \
      --match "title: \"$title\"" \
      --limit 1
  ) || return 1

  if [[ -n "$existing" ]]; then
    zk edit "$existing"
  else
    zk new "$dir" --title "$title"
  fi
}
