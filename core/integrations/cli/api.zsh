#!/bin/zsh

# api.zsh
#
# Load API CLI shell integration.
# Generate shell integration once and cache it.
# Regenerate when the binary is newer than the cache.

(($+commands[api])) || return 0
[[ -o interactive ]] || return 0

_cc_api_init() {
  emulate -L zsh

  local api_bin="${commands[api]}"
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
  local cache_file="${cache_dir}/api-shell-init.zsh"
  local tmp_file="${cache_file}.tmp.$$"

  # Create cache directory.
  if [[ ! -d "$cache_dir" ]]; then
    command mkdir -p "$cache_dir" || {
      print -u2 -- "[api] failed to create cache directory: $cache_dir"
      return 1
    }
  fi

  # Regenerate cache when missing, empty, or outdated.
  if [[ ! -s "$cache_file" || "$api_bin" -nt "$cache_file" ]]; then
    # Generate shell integration into a temporary file.
    if ! "$api_bin" shell-init >|"$tmp_file" 2>/dev/null; then
      command rm -f "$tmp_file"
      print -u2 -- "[api] failed to generate shell integration"
      return 1
    fi

    # Reject empty output.
    if [[ ! -s "$tmp_file" ]]; then
      command rm -f "$tmp_file"
      print -u2 -- "[api] generated shell integration is empty"
      return 1
    fi

    # Atomic replacement.
    if ! command mv -f "$tmp_file" "$cache_file"; then
      command rm -f "$tmp_file"
      print -u2 -- "[api] failed to update cache"
      return 1
    fi
  fi

  # Load cached shell integration.
  if [[ -s "$cache_file" ]]; then
    source "$cache_file" || {
      print -u2 -- "[api] failed to load shell integration"
      return 1
    }
  fi

  return 0
}

_cc_api_init
unfunction _cc_api_init
