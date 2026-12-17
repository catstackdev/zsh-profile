#!/bin/zsh
#
# print.zsh - Terminal output helpers
#

# Print formatted message
# Usage: cc_print [-color COLOR] [-bg COLOR] [-style STYLES] [--] MESSAGE...

cc_print() {
  emulate -L zsh

  local color=""
  local bg=""
  local style=""
  local message=""
  local prefix=""
  local item

  while (($#)); do
    case "$1" in
    -color)
      (($# >= 2)) || {
        print -u2 "Missing value for -color"
        return 2
      }
      color="$2"
      shift 2
      ;;
    -bg)
      (($# >= 2)) || {
        print -u2 "Missing value for -bg"
        return 2
      }
      bg="$2"
      shift 2
      ;;
    -style)
      (($# >= 2)) || {
        print -u2 "Missing value for -style"
        return 2
      }
      style="$2"
      shift 2
      ;;
    --)
      shift
      message="$*"
      break
      ;;
    *)
      message="$*"
      break
      ;;
    esac
  done

  # Foreground color
  if [[ -n "$color" ]]; then
    [[ -n "${CC_COLORS[$color]-}" ]] || {
      print -u2 "Unsupported color: $color"
      return 2
    }
    prefix+="${CC_COLORS[$color]}"
  fi

  # Background color
  if [[ -n "$bg" ]]; then
    [[ -n "${CC_BG_COLORS[$bg]-}" ]] || {
      print -u2 "Unsupported background: $bg"
      return 2
    }
    prefix+="${CC_BG_COLORS[$bg]}"
  fi

  # Text styles (comma-separated)
  if [[ -n "$style" ]]; then
    local -a styles
    styles=("${(@s/,/)style}")

    for item in "${styles[@]}"; do
      [[ -n "${CC_STYLES[$item]-}" ]] || {
        print -u2 "Unsupported style: $item"
        return 2
      }
      prefix+="${CC_STYLES[$item]}"
    done
  fi

  # Respect NO_COLOR and non-interactive output
  if [[ ! -t 1 || -n "${NO_COLOR:-}" ]]; then
    prefix=""
  fi

  if [[ -n "$prefix" ]]; then
    printf '%s%s%s\n' "$prefix" "$message" "$CC_RESET"
  else
    printf '%s\n' "$message"
  fi
}

# Semantic output helpers

cc_success() {
  cc_print -color green -style b -- "$@"
}

cc_error() {
  cc_print -color red -style b -- "$@" >&2
}

cc_warn() {
  cc_print -color yellow -style b -- "$@"
}

cc_info() {
  cc_print -color cyan -- "$@"
}

cc_debug() {
  [[ "${ZSH_CONFIG_DEBUG:-false}" == true ]] || return 0
  cc_print -style d -- "[DEBUG] $*"
}

cc_note() {
  cc_print -color blue -- "$@"
}

cc_step() {
  cc_print -color magenta -style b -- "==> $*"
}

cc_muted() {
  cc_print -style d -- "$@"
}
