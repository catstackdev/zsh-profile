#!/bin/zsh

# Generate shell completion if missing.
# Usage: cc_generate_completion <command> [shell]

cc_generate_completion() {
  emulate -L zsh

  local command_name="${1:-}"
  local shell="${2:-zsh}"

  if [[ -z "$command_name" ]]; then
    cc_error "Usage: cc_generate_completion <command> [shell]"
    return 2
  fi

  if ! command -v "$command_name" >/dev/null 2>&1; then
    cc_warn "Skipping: $command_name is not installed."
    return 0
  fi

  local output="$ZSH_CONFIG_DIR/completions/_${command_name}"

  if [[ -f "$output" ]]; then
    if [[ "${ZSH_CONFIG_VERBOSE:-false}" == true ]]; then
      cc_info "Completion already exists: $output"
    fi
    return 0
  fi

  if ! mkdir -p "${output:h}"; then
    cc_error "Failed to create directory: ${output:h}"
    return 1
  fi

  local tmp
  tmp=$(mktemp) || {
    cc_error "Failed to create temporary file."
    return 1
  }

  if ! "$command_name" --completion "$shell" >"$tmp"; then
    rm -f -- "$tmp"
    cc_error "Failed to generate $shell completion for $command_name."
    return 1
  fi

  if ! cp "$tmp" "$output"; then
    rm -f -- "$tmp"
    cc_error "Failed to copy completion to: $output"
    return 1
  fi

  rm -f -- "$tmp"
  cc_success "Created completion: $output"
}
