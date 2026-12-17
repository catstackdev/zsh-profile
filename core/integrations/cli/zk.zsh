#!/bin/zsh

export ZK_NOTEBOOK_DIR="$HOME/personal-notes"

alias zn='zk new "$ZK_NOTEBOOK_DIR/inbox" --title' # zn "go validator"
alias zd='zk new "$ZK_NOTEBOOK_DIR/daily" --no-input'
alias zf='zk edit --interactive'
alias zs='zk list --interactive'

zk() {
  (
    cd "$ZK_NOTEBOOK_DIR" || return
    command zk "$@"
  )
}
# zkd() {
#   local d="daily/$(date +%Y-%m-%d).md"
#   if [[ -f "$ZK_NOTEBOOK_DIR/$d" ]]; then
#     (cd "$ZK_NOTEBOOK_DIR" && ${EDITOR:-nvim} "$d")
#   else
#     zk new daily --no-input
#   fi
# }

# Pick a zk note with fzf
_zk_pick() {
  local dir="$1"
  local prompt="${2:-Note > }"
  local selected
  local preview

  command -v fzf >/dev/null 2>&1 || {
    echo "Error: fzf is not installed"
    return 1
  }

  if command -v bat >/dev/null 2>&1; then
    preview='bat --style=plain --color=always -- "$ZK_NOTEBOOK_DIR/{1}"'
  else
    preview='cat -- "$ZK_NOTEBOOK_DIR/{1}"'
  fi

  selected=$(
    zk list "$dir" \
      --quiet \
      --format $'{{path}}\t{{title}}' |
      fzf \
        --delimiter='\t' \
        --with-nth=2.. \
        --prompt="$prompt" \
        --preview="$preview"
  ) || return 1

  [[ -n "$selected" ]] || return 1

  print -r -- "${selected%%$'\t'*}"
}
zklink() {
  local project="${1:-${PWD:t}}"
  local source="$ZK_NOTEBOOK_DIR/projects/$project"
  local target="$PWD/.personal"

  # Recreate source folder if deleted
  mkdir -p "$source" || return 1

  # Existing symlink
  if [[ -L "$target" ]]; then
    # Correct and valid symlink
    if [[ -e "$target" && "$(readlink "$target")" == "$source" ]]; then
      return 0
    fi

    # Broken or pointing to another location
    echo "Repairing symlink: $target"
    ln -sfn "$source" "$target" || return 1
    return 0
  fi

  # Prevent overwriting regular files/directories
  if [[ -e "$target" ]]; then
    echo "Error: $target already exists and is not a symlink"
    return 1
  fi

  ln -s "$source" "$target" || return 1
  echo "Linked: $target -> $source"
}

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

# Normal note → inbox
zkn() {
  zknew inbox "$*"
}

# Resource note → resources
zkr() {
  zknew resources "$*"
}

# Daily note → daily/YYYY-MM-DD.md
zkd() {
  local title="$(date +%Y-%m-%d)"
  local dir="daily"

  zknew "$dir" "$title"
}

# Project note → projects/<project>
zkp() {
  local project="${PWD:t}"
  local title="${*:-index}"
  local dir="projects/$project"

  mkdir -p "$ZK_NOTEBOOK_DIR/$dir" || return 1
  zklink "$project" || return 1

  zknew "$dir" "$title"
}

zkpl() { command zk edit --interactive "$ZK_NOTEBOOK_DIR/projects"; }

# Create/open project plan
zkpp() {
  local project="${1:-${PWD:t}}"

  [[ -z "$project" ]] && return 1

  local dir="projects/$project"

  mkdir -p "$ZK_NOTEBOOK_DIR/$dir" || return 1

  zknew "$dir" "plan"
}

# Idea: open existing or create new
zki() {
  local note

  if [[ -n "$*" ]]; then
    zknew ideas "$*"
    return
  fi

  note=$(_zk_pick ideas "Idea > ") || return
  zk edit "$note"
}

# Browse project notes
zkpl() {
  local note
  note=$(_zk_pick projects "Project > ") || return
  zk edit "$note"
}
zkk() { cd "$ZK_NOTEBOOK_DIR/${1:-}"; }

zks() {
  local ref
  ref=$(zk list --interactive --format '{{path}}' "$ZK_NOTEBOOK_DIR/accounts" "$ZK_NOTEBOOK_DIR/servers" |
    xargs grep -h '^secret: pass:' | sed 's/^secret: pass://')
  [[ -n $ref ]] && gopass show -c "$ref"
}

# --------------------------------------------------
# Credential helper
# --------------------------------------------------

_zk_credential() {
  local category="$1"
  local svc="$2"
  local label="$3"
  local login="${4:-}"
  local note_path
  local note
  local secret_ref

  # Validate arguments
  if [[ -z "$svc" || -z "$label" ]]; then
    echo "Usage: ${category} <service> <label> [login]"
    return 1
  fi

  if [[ -z "$ZK_NOTEBOOK_DIR" ]]; then
    echo "Error: ZK_NOTEBOOK_DIR is not set"
    return 1
  fi

  # Validate category
  if [[ "$category" != "accounts" && "$category" != "servers" ]]; then
    echo "Error: Invalid category: $category"
    return 1
  fi

  # Prevent invalid directory names
  if [[ "$svc" == "." || "$svc" == ".." ||
    "$label" == "." || "$label" == ".." ||
    "$svc" == */* || "$label" == */* ]]; then
    echo "Error: Service and label must be simple names"
    return 1
  fi

  # Check dependencies
  if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 is not installed"
    return 1
  fi

  if ! command -v zk >/dev/null 2>&1; then
    echo "Error: zk command not found"
    return 1
  fi

  # Create service directory
  mkdir -p "$ZK_NOTEBOOK_DIR/$category/$svc" || {
    echo "Error: Could not create service directory"
    return 1
  }

  # Create note
  note_path=$(
    zk new "$category/$svc" \
      --title "$svc $label" \
      --template account.md \
      --no-input \
      --print-path
  ) || {
    echo "Error: Could not create zk note"
    return 1
  }

  # Resolve note path
  if [[ "$note_path" = /* ]]; then
    note="$note_path"
  else
    note="$ZK_NOTEBOOK_DIR/$note_path"
  fi

  if [[ ! -f "$note" ]]; then
    echo "Error: Note not found: $note"
    return 1
  fi

  # Build gopass reference
  secret_ref="pass:$category/$svc/$label"

  # Update YAML frontmatter
  if ! python3 - "$note" "$svc" "$login" "$secret_ref" <<'PY'
import json
import re
import sys
from pathlib import Path

note = Path(sys.argv[1])
service = sys.argv[2]
login = sys.argv[3]
secret = sys.argv[4]

content = note.read_text()

# Update these YAML fields
updates = {
    "service": service,
    "login": login,
    "secret": secret,
}

for key, value in updates.items():
    replacement = f"{key}: {json.dumps(value)}"
    pattern = rf"(?m)^{re.escape(key)}\s*:.*$"

    if re.search(pattern, content):
        content = re.sub(
            pattern,
            lambda _: replacement,
            content,
            count=1,
        )
    else:
        content = content.rstrip("\n") + "\n" + replacement + "\n"

note.write_text(content)
PY
  then
    echo "Error: Could not update note"
    return 1
  fi

  # Open note in editor
  (
    cd "$ZK_NOTEBOOK_DIR" || exit 1
    "${EDITOR:-nvim}" "$note"
  )
}

# --------------------------------------------------
# Public commands
# --------------------------------------------------

zkacc() {
  _zk_credential accounts "$@"
}

zkserver() {
  _zk_credential servers "$@"
}
