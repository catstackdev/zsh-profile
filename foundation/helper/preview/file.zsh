#!/bin/zsh
##
# File preview utility.
#
# Usage:
#   cc_preview::file FILE
#
# Supports:
#   - Text files (bat / cat fallback)
#   - Binary files (file metadata)
##

cc_preview::file() {
  emulate -L zsh

  local path="${1:-}"
  local mime=""

  # Missing path
  if [[ -z "$path" ]]; then
    cc_error "Missing file path"
    return 2
  fi

  # File not found
  if [[ ! -f "$path" ]]; then
    cc_error "File not found: $path"
    return 1
  fi

  cc_success "File: $path"
  print

  # Detect MIME type
  if (($+commands[file])); then
    mime=$(command file --brief --mime-type -- "$path" 2>/dev/null)
  fi

  # Text file
  if [[ "$mime" == text/* ||
    "$mime" == application/json ||
    "$mime" == application/xml ]]; then

    if (($+commands[bat])); then
      command bat \
        --paging=never \
        --color=always \
        --style=numbers \
        -- "$path"
    else
      command cat -- "$path"
    fi

  # Binary / unknown file
  else
    command file -- "$path" 2>/dev/null
  fi
}
