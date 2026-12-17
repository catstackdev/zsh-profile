#!/bin/zsh

# Lazy-load a module when its command is first invoked.
# Relative module paths are based on the file that registers them.
#
# Usage:
#   _cc_lazy::command COMMAND MODULE
#   _cc_lazy::alias   NAME MODULE
#   _cc_lazy::function NAME MODULE

_cc_lazy::bind_module() {
  local module="$1"
  local caller_file="$2"

  case "$module" in
    /* | @/* | '~' | '~/'* | '$HOME' | '$HOME/'*)
      REPLY="$module"
      ;;
    *)
      if [[ -z "$caller_file" || "$caller_file" == *'(eval)'* ]]; then
        cc_error "_cc_lazy: cannot determine registration file for $module"
        return 2
      fi

      REPLY="${caller_file:A:h}/$module"
      ;;
  esac
}

_cc_lazy::invoke() {
  emulate -L zsh

  local kind="$1"
  local name="$2"
  local module="$3"
  shift 3

  local wrapper="${functions[$name]-}"

  if ! _cc_resolve_path "$module"; then
    cc_error "_cc_lazy: unable to resolve path: $module"
    return 2
  fi
  local abs_file="$REPLY"

  # Remove the lazy wrapper before loading the real module.
  unfunction "$name" 2>/dev/null
  _cc_source_once_abs "$abs_file"
  local rc=$?

  if ((rc != 0)); then
    # Restore wrapper so the next invocation can retry.
    functions[$name]="$wrapper"
    return $rc
  fi

  case "$kind" in
    function)
      if ((! $+functions[$name])); then
        # Module loaded, but expected function was not defined.
        functions[$name]="$wrapper"
        cc_error "Module did not define function: $name"
        return 127
      fi
      "$name" "$@"
      ;;

    command)
      # If the module defines a function with this name, use it.
      # Otherwise, Zsh resolves the external command.
      "$name" "$@"
      ;;

    alias)
      # Aliases are expanded when eval parses the command string.
      eval "$name ${(j: :)${(q)@}}"
      ;;

    *)
      functions[$name]="$wrapper"
      cc_error "Unknown lazy loader type: $kind"
      return 2
      ;;
  esac
}

_cc_lazy::command() {
  emulate -L zsh

  local command="${1-}"
  local module="${2-}"

  if (($# != 2)) || [[ -z "$command" || -z "$module" ]]; then
    cc_error "_cc_lazy::command: usage: _cc_lazy::command COMMAND MODULE"
    return 2
  fi

  if (($+functions[$command])); then
    return 0
  fi

  if ((! $+commands[$command])); then
    cc_warn "command not found: $command"
    return 127
  fi

  local REPLY
  _cc_lazy::bind_module "$module" "${funcfiletrace[1]%:*}" || return $?
  functions[$command]="
    _cc_lazy::invoke command ${(q)command} ${(q)REPLY} \"\$@\"
  "
}

_cc_lazy::alias() {
  emulate -L zsh

  local name="${1-}"
  local module="${2-}"

  if (($# != 2)) || [[ -z "$name" || -z "$module" ]]; then
    cc_error "_cc_lazy::alias: usage: _cc_lazy::alias NAME MODULE"
    return 2
  fi

  if (($+aliases[$name] || $+functions[$name])); then
    return 0
  fi

  local REPLY
  _cc_lazy::bind_module "$module" "${funcfiletrace[1]%:*}" || return $?
  functions[$name]="
    _cc_lazy::invoke alias ${(q)name} ${(q)REPLY} \"\$@\"
  "
}

_cc_lazy::function() {
  emulate -L zsh

  local name="${1-}"
  local module="${2-}"

  if (($# != 2)) || [[ -z "$name" || -z "$module" ]]; then
    cc_error "_cc_lazy::function: usage: _cc_lazy::function NAME MODULE"
    return 2
  fi

  if (($+functions[$name])); then
    return 0
  fi

  local REPLY
  _cc_lazy::bind_module "$module" "${funcfiletrace[1]%:*}" || return $?
  functions[$name]="
    _cc_lazy::invoke function ${(q)name} ${(q)REPLY} \"\$@\"
  "
}

# Register multiple lazy functions from one module.
#
# Usage:
#   _cc_lazy::functions MODULE NAME...

_cc_lazy::functions() {
  emulate -L zsh

  local module="${1-}"

  shift

  if [[ -z "$module" ]] || (($# == 0)); then
    cc_error "_cc_lazy::functions: usage: _cc_lazy::functions MODULE NAME..."
    return 2
  fi

  local REPLY name
  _cc_lazy::bind_module "$module" "${funcfiletrace[1]%:*}" || return $?
  for name in "$@"; do
    _cc_lazy::function "$name" "$REPLY" || return $?
  done
}
