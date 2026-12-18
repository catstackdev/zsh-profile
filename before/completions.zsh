#!/bin/zsh

# Usage: ensure_completion <command> [directory]
# Generate a missing completion using the command's `completions zsh` output.
ensure_completion() {
  local cmd="$1"
  local dir="${2:-$ZSH_CONFIG_DIR/completions}"
  local file="$dir/_$cmd"
  local temp_file

  (($+commands[$cmd])) || return 0
  [[ -s "$file" ]] && return 0

  mkdir -p "$dir" || return 1
  temp_file=$(mktemp "$dir/._$cmd.XXXXXXXX") || return 1
  if command "$cmd" completions zsh >"$temp_file" 2>/dev/null &&
    [[ -s "$temp_file" ]] && mv -f "$temp_file" "$file"; then
    return 0
  fi

  rm -f "$temp_file"
  return 1
}

# TODO: if u update manually delete and reinstallcompletions for each
ensure_completion iwe
