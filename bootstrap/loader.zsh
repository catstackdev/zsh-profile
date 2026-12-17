#!/bin/zsh
# Load a Zsh file exactly once per successful load.
#
# Usage:
#   _cc_source_once "config/init.zsh"       # caller-relative
#   _cc_source_once "@/core/init.zsh"       # config-root-relative
#   _cc_source_once "/opt/tools/init.zsh"   # absolute
#   _cc_source_once "~/scripts/init.zsh"    # home-relative
#   _cc_source_once '$HOME/scripts/init.zsh'
#
#   _cc_source_once_abs "/absolute/path/init.zsh"
#
# Returns:
#   0 = already loaded or successfully loaded
#   1 = source / file error
#   2 = invalid arguments or configuration error
#
# NOTE:
#   ZSH_CONFIG_VERBOSE=true zsh -i -c exit 2>&1 | grep '^\[loader\]'

# Prevent this loader from being initialized more than once.
if ((${+_CC_SOURCE_ONCE})); then
  return 0
fi

typeset -g _CC_SOURCE_ONCE=1
typeset -gA _CC_MODULES

# Load zsh/datetime once for EPOCHREALTIME.
zmodload zsh/datetime 2>/dev/null || {
  print -u2 -- "_cc_source_once: unable to load zsh/datetime"
  return 2
}

# Resolve a path, then delegate to the absolute-path loader.
_cc_source_once() {
  emulate -L zsh

  local file="${1-}"
  local abs_file

  # Validate arguments.
  if (($# != 1)) || [[ -z "$file" ]]; then
    cc_error "_cc_source_once: usage: _cc_source_once FILE"
    return 2
  fi

  # Resolve the requested path.
  if ! _cc_resolve_path "$file"; then
    cc_error "_cc_source_once: unable to resolve path: $file"
    return 2
  fi

  abs_file="$REPLY"

  _cc_source_once_abs "$abs_file"
}

# Load an absolute path exactly once.
_cc_source_once_abs() {
  emulate -L zsh

  local file="${1-}"
  local source_rc
  local start_time
  local elapsed_ms
  local verbose="${ZSH_CONFIG_VERBOSE:-false}"

  # Validate arguments.
  if (($# != 1)) || [[ -z "$file" ]]; then
    cc_error "_cc_source_once_abs: usage: _cc_source_once_abs ABSOLUTE_PATH"
    return 2
  fi

  # Require an absolute path.
  if [[ "$file" != /* ]]; then
    cc_error "_cc_source_once_abs: expected absolute path: $file"
    return 2
  fi

  # Check module state.
  case "${_CC_MODULES[$file]-}" in
  loaded)
    if [[ "$verbose" == true ]]; then
      cc_muted "skipped: $file (already loaded)"
    fi
    return 0
    ;;

  loading)
    cc_error "circular loading: $file"
    return 1
    ;;

  "")
    ;;

  *)
    cc_error "_cc_source_once_abs: invalid module state: $file"
    return 2
    ;;
  esac

  # Validate file.
  if [[ ! -f "$file" || ! -r "$file" ]]; then
    cc_error "_cc_source_once_abs: file not readable: $file"
    return 1
  fi

  # Mark module as loading.
  _CC_MODULES[$file]="loading"

  # Optional verbose timing.
  if [[ "$verbose" == true ]]; then
    start_time=$EPOCHREALTIME
    cc_step "loading: $file"
  fi

  # Source module.
  if source "$file"; then
    _CC_MODULES[$file]="loaded"

    if [[ "$verbose" == true ]]; then
      elapsed_ms=$(((EPOCHREALTIME - start_time) * 1000))

      printf '[loader] %-40s %8.3f ms\n' \
        "$file" "$elapsed_ms" >&2
    fi

    return 0
  else
    source_rc=$?
  fi

  # Failed loads must be retryable.
  unset "_CC_MODULES[$file]"

  cc_error "failed: $file (exit: $source_rc)"
  return 1
}
