#!/bin/zsh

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

# Project note → projects/<project>
zkp() {
  local project="${PWD:t}"
  local title="${*:-index}"
  local dir="projects/$project"

  mkdir -p "$ZK_NOTEBOOK_DIR/$dir" || return 1
  zklink "$project" || return 1

  zknew "$dir" "$title"
}

# zkpl() { command zk edit --interactive "$ZK_NOTEBOOK_DIR/projects"; }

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
