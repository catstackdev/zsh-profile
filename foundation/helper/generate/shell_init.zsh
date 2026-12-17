#!/bin/zsh

# Load generated shell code, refreshing it when the generator or input changes.
# Usage: cc_load_cached_init CACHE_FILE INPUT_FILE EXECUTABLE [ARGS...]
cc_load_cached_init() {
  local cache_file="$1"
  local input_file="$2"
  local executable="$3"
  shift 3

  if [[ ! -s "$cache_file" || "$executable" -nt "$cache_file" ||
    (-n "$input_file" && "$input_file" -nt "$cache_file") ]]; then
    local script cache_tmp
    if script=$("$executable" "$@") && [[ -n "$script" ]]; then
      if mkdir -p "${cache_file:h}" 2>/dev/null &&
        cache_tmp=$(mktemp "$cache_file.XXXXXXXX" 2>/dev/null); then
        if ! print -r -- "$script" >|"$cache_tmp" ||
          ! command mv -f -- "$cache_tmp" "$cache_file"; then
          command rm -f -- "$cache_tmp"
        fi
      fi
      eval "$script"
      return $?
    fi
  fi

  [[ -s "$cache_file" ]] && source "$cache_file"
}
