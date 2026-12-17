#!/usr/bin/env zsh

# Print an error and terminate the current process.
# Usage: cc_die [exit_code] message...
#cc_error "Something went wrong"
# if ! command -v curl >/dev/null 2>&1; then
#   cc_fail "curl is required"
#   return 1
# fi
#
# cc_die 2 "Invalid arguments"

cc_die() {
  local exit_code=1

  if [[ "$1" == <-> ]]; then
    exit_code="$1"
    shift
  fi

  cc_error "$*"
  exit "$exit_code"
}

# Print an error and return failure without exiting.
# Usage: cc_fail message...
cc_fail() {
  cc_error "$*"
  return 1
}
