#!/bin/zsh
##
# Load an installed Zsh plugin.
#
# A missing plugin can be installed explicitly with `cc_plugin install`.
#
# Arguments:
#   $1  Plugin name (required)
#   $2  Git repository URL (required)
#   $3  Entry filename (optional; defaults to "${name}.plugin.zsh")
#
# Directory:
#   ${ZSH_CONFIG_DIR}/plugins/${name}/
#
# Returns:
#   0  Plugin loaded or skipped
#   1  Plugin loading failed
#   2  Invalid arguments
#
# Examples:
#   _cc_plugin_load zsh-smartcache \
#     https://github.com/QuarticCat/zsh-smartcache
#
#   _cc_plugin_load zsh-autosuggestions \
#     https://github.com/zsh-users/zsh-autosuggestions \
#     zsh-autosuggestions.zsh
##

function _cc_plugin_load() {
  emulate -L zsh

  local name="$1"
  local repo="$2"
  local entry="${3:-${name}.plugin.zsh}"
  local entry_path="${ZSH_CONFIG_DIR}/plugins/${name}/${entry}"

  # Validate arguments.
  if [[ -z "$name" || -z "$repo" ]]; then
    cc_error "Usage: _cc_plugin_load <name> <repo> [entry]"
    return 2
  fi

  if [[ -r "$entry_path" ]]; then
    _cc_source_once "@/plugins/${name}/${entry}"
    return $?
  fi

  if [[ -d "${entry_path:h}" ]]; then
    cc_warn "Plugin entry unavailable: $entry_path"
  else
    cc_warn "Missing plugin $name. Install with: cc_plugin install ${(q)name} ${(q)repo}"
  fi
  return 0
}
