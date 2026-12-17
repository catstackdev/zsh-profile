#!/bin/zsh
##
# Check installed Zsh plugins.
#
# Checks:
#   - Plugin directory exists
#   - Git repository exists
#   - Git working tree status
#   - Remote origin is configured
##

function _cc_plugin_check() {
  emulate -L zsh

  local plugins_dir="${ZSH_CONFIG_DIR}/plugins"
  local plugin_dir
  local name
  local remote
  local branch
  local worktree_state

  if [[ ! -d "$plugins_dir" ]]; then
    cc_error "Plugin directory not found: $plugins_dir"
    return 1
  fi

  local total=0
  local valid=0
  local invalid=0

  cc_info "Checking installed plugins..."
  print

  for plugin_dir in "$plugins_dir"/*(/N); do
    name="${plugin_dir:t}"
    ((total++))

    if [[ ! -d "${plugin_dir}/.git" ]]; then
      cc_warn "${name}: not a Git repository"
      ((invalid++))
      continue
    fi

    remote="$(command git -C "$plugin_dir" remote get-url origin 2>/dev/null)"

    if [[ -z "$remote" ]]; then
      cc_warn "${name}: missing origin remote"
      ((invalid++))
      continue
    fi

    branch="$(command git -C "$plugin_dir" branch --show-current 2>/dev/null)"

    if [[ -n "$(command git -C "$plugin_dir" status --porcelain 2>/dev/null)" ]]; then
      worktree_state="modified"
    else
      worktree_state="clean"
    fi

    cc_success "${name}: ${worktree_state} (${branch:-detached})"
    ((valid++))
  done

  print
  cc_info "Total: ${total} | Valid: ${valid} | Invalid: ${invalid}"

  ((invalid == 0))
}
