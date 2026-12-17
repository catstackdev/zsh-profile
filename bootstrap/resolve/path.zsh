# Resolve a path into an absolute path.
#
# Usage:
#   _cc_resolve_path "config/init.zsh"
#   _cc_resolve_path "@/core/init.zsh"
#   _cc_resolve_path "/opt/tools/init.zsh"
#   _cc_resolve_path "~/scripts/init.zsh"
#   _cc_resolve_path '$HOME/scripts/init.zsh'
#
# Output:
#   REPLY = resolved absolute path
#
# Returns:
#   0 = success
#   1 = invalid input
#   2 = missing resolution context

if ((${+_CC_RESOLVE_PATH})); then
  return 0
fi
typeset -g _CC_RESOLVE_PATH=1

_cc_resolve_path() {
  emulate -L zsh

  local file="${1-}"

  case "$file" in
    '')
      return 1
      ;;
    /*)
      ;;
    @/*)
      if [[ -z "${ZSH_CONFIG_DIR-}" ]]; then
        cc_error "_cc_resolve_path: ZSH_CONFIG_DIR is not set"
        return 2
      fi

      file="${ZSH_CONFIG_DIR}/${file#@/}"
      ;;
    '~' | '~/'*)
      file="${HOME}${file#\~}"
      ;;
    '$HOME' | '$HOME/'*)
      file="${HOME}${file#'$HOME'}"
      ;;
    *)
      # The second trace entry identifies the file that called the loader.
      local caller_file="${funcfiletrace[2]%:*}"

      if [[ -z "$caller_file" || "$caller_file" == *"(eval)"* ]]; then
        cc_error "_cc_resolve_path: cannot determine caller file"
        return 2
      fi

      file="${caller_file:A:h}/${file}"
      ;;
  esac

  REPLY="${file:A}"
}
