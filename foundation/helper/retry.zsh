#!/usr/bin/env zsh
#
# retry.zsh - Retry commands with exponential backoff
#

# _cc_retry -- curl -fsS https://example.com
#
# _cc_retry -n 3 -d 2 -m 10 -- curl -fsS https://example.com

# Retry a command with exponential backoff.
#
# Usage:
#   _cc_retry [-n attempts] [-d initial_delay] [-m max_delay] -- command [args...]
#
_cc_retry() {
  emulate -L zsh

  local max_attempts=5
  local delay=1
  local max_delay=16
  local attempt=0
  local rc

  while (($#)); do
    case "$1" in
    -n)
      (($# >= 2)) || {
        cc_error "Missing value for -n"
        return 2
      }
      [[ "$2" == <1-> ]] || {
        cc_error "Invalid attempt count: $2"
        return 2
      }
      max_attempts="$2"
      shift 2
      ;;
    -d)
      (($# >= 2)) || {
        cc_error "Missing value for -d"
        return 2
      }
      [[ "$2" == <-> ]] || {
        cc_error "Invalid delay: $2"
        return 2
      }
      delay="$2"
      shift 2
      ;;
    -m)
      (($# >= 2)) || {
        cc_error "Missing value for -m"
        return 2
      }
      [[ "$2" == <-> ]] || {
        cc_error "Invalid maximum delay: $2"
        return 2
      }
      max_delay="$2"
      shift 2
      ;;
    --)
      shift
      break
      ;;
    *)
      break
      ;;
    esac
  done

  (($# > 0)) || {
    cc_error "Usage: _cc_retry [options] -- command [args...]"
    return 2
  }

  ((delay <= max_delay)) || {
    cc_error "Initial delay cannot exceed maximum delay"
    return 2
  }

  while true; do
    ((++attempt))

    "$@"
    rc=$?

    ((rc == 0)) && return 0

    if ((attempt >= max_attempts)); then
      cc_error "Command failed after $attempt attempts (exit: $rc)" >&2
      return "$rc"
    fi

    cc_warn "Attempt $attempt/$max_attempts failed; retrying in ${delay}s" >&2

    sleep "$delay" || return $?

    ((delay = delay * 2))
    ((delay > max_delay)) && delay=$max_delay
  done
}
