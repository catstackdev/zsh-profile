#!/usr/bin/env zsh
#
# require.zsh - Dependency and precondition checks
#

# if ! _cc_require_cmd curl jq; then
#   return 1
# fi
# _cc_require_file "$HOME/.config/myapp/config.json" || return 1

# Require external commands or shell commands.
# Usage: _cc_require_cmd curl jq git
_cc_require_cmd() {
  local cmd
  local missing=0

  for cmd in "$@"; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      cc_error "Required command not found: $cmd"
      missing=1
    fi
  done

  ((missing == 0))
}

# Require an existing file.
# Usage: _cc_require_file config.json
_cc_require_file() {
  local file

  for file in "$@"; do
    if [[ ! -f "$file" ]]; then
      cc_error "Required file not found: $file"
      return 1
    fi
  done
}

# Require an existing directory.
# Usage: _cc_require_dir ~/.config
_cc_require_dir() {
  local dir

  for dir in "$@"; do
    if [[ ! -d "$dir" ]]; then
      cc_error "Required directory not found: $dir"
      return 1
    fi
  done
}
