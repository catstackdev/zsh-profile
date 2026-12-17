#!/bin/zsh
##
# Update installed Zsh plugins safely.
#
# Downloads the latest repository into a temporary directory.
# Replaces the installed plugin only after a successful clone.
#
# Functions:
#   _cc_plugin_update       Update one plugin.
#   _cc_plugin_update_all   Update all installed plugins.
#
# Arguments:
#   _cc_plugin_update <name> [repo]
#
# Returns:
#   0  Update successful
#   1  Update failed
#   2  Invalid arguments
##

##
# Update one plugin using a temporary clone.
##
function _cc_plugin_update() {
  emulate -L zsh

  local name="$1"
  local repo="$2"
  local plugin_dir="${ZSH_CONFIG_DIR}/plugins/${name}"
  local temp_dir

  if [[ -z "$name" ]]; then
    cc_error "Usage: _cc_plugin_update <name> [repo]"
    return 2
  fi

  if [[ ! -d "${plugin_dir}/.git" ]]; then
    cc_error "Plugin not found: ${name}"
    return 1
  fi

  # Use the existing remote URL when repo is not provided.
  if [[ -z "$repo" ]]; then
    repo="$(command git -C "$plugin_dir" remote get-url origin)" || {
      cc_error "Cannot determine repository URL: ${name}"
      return 1
    }
  fi

  # Create a temporary directory.
  temp_dir="$(command mktemp -d "${TMPDIR:-/tmp}/cc-plugin.XXXXXX")" || {
    cc_error "Cannot create temporary directory"
    return 1
  }

  cc_info "Updating plugin: ${name}"

  # Clone into temporary directory.
  if ! command git clone --depth 1 "$repo" "${temp_dir}/plugin" \
    >/dev/null 2>&1; then
    command rm -rf "$temp_dir"
    cc_error "Failed to download plugin: ${name}"
    return 1
  fi

  # Replace installed plugin only after successful clone.
  if ! command rm -rf "$plugin_dir"; then
    command rm -rf "$temp_dir"
    cc_error "Failed to remove old plugin: ${name}"
    return 1
  fi

  if ! command mv "${temp_dir}/plugin" "$plugin_dir"; then
    command rm -rf "$temp_dir"
    cc_error "Failed to install updated plugin: ${name}"
    return 1
  fi

  command rm -rf "$temp_dir"

  cc_success "Updated plugin: ${name}"
}

##
# Update all installed Git plugins.
##
function _cc_plugin_update_all() {
  emulate -L zsh

  local plugin_dir
  local name
  local failed=0
  local updated=0

  for plugin_dir in "${ZSH_CONFIG_DIR}"/plugins/*(/N); do
    [[ -d "${plugin_dir}/.git" ]] || continue

    name="${plugin_dir:t}"

    if _cc_plugin_update "$name"; then
      ((updated++))
    else
      ((failed++))
    fi
  done

  cc_info "Updated: ${updated} | Failed: ${failed}"

  ((failed == 0))
}
