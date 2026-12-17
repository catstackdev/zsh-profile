#!/bin/zsh
##
# Update all installed Zsh plugins.
#
# Scans ${ZSH_CONFIG_DIR}/plugins/ for Git repositories
# and updates each plugin using `_cc_plugin_update`.
#
# Returns:
#   0  All plugins updated successfully
#   1  One or more updates failed
#   2  Plugin directory unavailable
#
# Requirements:
#   _cc_plugin_update
#   cc_info, cc_success, cc_warn, cc_error
#
# Example:
#   _cc_plugin_update_all
##

function _cc_plugin_update_all() {
  emulate -L zsh

  local plugins_dir="${ZSH_CONFIG_DIR}/plugins"
  local plugin_dir
  local name

  local total=0
  local updated=0
  local failed=0

  # Validate plugin directory.
  if [[ ! -d "$plugins_dir" ]]; then
    cc_error "Plugin directory not found: ${plugins_dir}"
    return 2
  fi

  # Find installed Git plugins.
  for plugin_dir in "${plugins_dir}"/*(/N); do
    [[ -d "${plugin_dir}/.git" ]] || continue

    ((total++))
    name="${plugin_dir:t}"

    if _cc_plugin_update "$name"; then
      ((updated++))
    else
      ((failed++))
    fi
  done

  # No plugins found.
  if ((total == 0)); then
    cc_warn "No installed plugins found"
    return 0
  fi

  # Summary.
  cc_info "Plugin update summary"
  cc_print "  Total:   ${total}"
  cc_success "  Updated: ${updated}"

  if ((failed > 0)); then
    cc_error "  Failed:  ${failed}"
    return 1
  fi

  cc_success "All plugins updated successfully"
}
