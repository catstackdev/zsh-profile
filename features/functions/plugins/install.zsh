#!/bin/zsh
##
# Install a Zsh plugin from a Git repository.
#
# Clones the repository into the plugin directory.
# Does not source or load the plugin.
#
# Arguments:
#   $1  Plugin name (required)
#   $2  Git repository URL (required)
#
# Directory:
#   ${ZSH_CONFIG_DIR}/plugins/${name}/
#
# Returns:
#   0  Plugin installed successfully or already installed
#   1  Installation failed
#   2  Invalid arguments
#
# Example:
#   _cc_plugin_install zsh-smartcache \
#     https://github.com/QuarticCat/zsh-smartcache
##

function _cc_plugin_install() {
  emulate -L zsh

  local name="$1"
  local repo="$2"
  local plugin_dir="${ZSH_CONFIG_DIR}/plugins/${name}"

  # Validate arguments.
  if [[ -z "$name" || -z "$repo" ]]; then
    cc_error "Usage: _cc_plugin_install <name> <repo>"
    return 2
  fi

  # Skip if already installed.
  if [[ -d "${plugin_dir}/.git" ]]; then
    cc_info "Plugin already installed: ${name}"
    return 0
  fi

  # Avoid overwriting an existing directory.
  if [[ -e "$plugin_dir" ]]; then
    cc_error "Plugin directory already exists: ${plugin_dir}"
    return 1
  fi

  # Check Git availability.
  if ! (( $+commands[git] )); then
    cc_error "Git is not installed"
    return 1
  fi

  # Install plugin.
  cc_info "Installing plugin: ${name}"

  if ! command git clone --depth 1 "$repo" "$plugin_dir" \
    >/dev/null 2>&1; then
    cc_error "Failed to install plugin: ${name}"
    return 1
  fi

  cc_success "Installed plugin: ${name}"
}
