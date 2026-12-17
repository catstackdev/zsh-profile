#!/bin/zsh
# Ask for user confirmation.
# Usage: cc_confirm [message]
# Returns: 0 = Yes, 1 = No, 2 = Error

cc_confirm() {
  emulate -L zsh

  local prompt="${1:-Continue?}"
  local reply

  if [[ ! -t 0 ]]; then
    cc_error "Confirmation requires an interactive terminal."
    return 2
  fi

  while true; do
    printf '%s [y/N] ' "$prompt" >&2

    if ! IFS= read -r reply; then
      return 1
    fi

    case "${reply:l}" in
    y | yes)
      return 0
      ;;
    n | no | '')
      return 1
      ;;
    *)
      cc_warn "Please answer yes or no."
      ;;
    esac
  done
}
