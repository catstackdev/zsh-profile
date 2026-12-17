#!/bin/zsh

cc_preview::alias() {
  emulate -L zsh

  local name="${1:-}"

  if [[ -z "$name" ]]; then
    cc_error "Missing alias name"
    return 2
  fi

  if (($+aliases[$name])); then
    cc_success "Alias: $name"
    print
    alias "$name"
    return 0
  fi

  cc_error "Alias not found: $name"
  return 1
}
