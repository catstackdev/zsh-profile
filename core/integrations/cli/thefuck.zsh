#!/bin/zsh

(($+commands[thefuck])) || return 0
[[ -o interactive ]] || return 0

# Initialize TheFuck aliases on first use.
_cc_thefuck_init() {
  unfunction fuck fk 2>/dev/null

  eval "$(thefuck --alias)"
  eval "$(thefuck --alias fk)"
}

# Lazy wrappers
fuck() {
  _cc_thefuck_init || return $?
  fuck "$@"
}

fk() {
  _cc_thefuck_init || return $?
  fk "$@"
}
