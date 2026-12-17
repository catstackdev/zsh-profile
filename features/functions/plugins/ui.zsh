#!/bin/zsh
##
# Interactive Zsh plugin manager.
#
# Actions:
#   1. Update all plugins
#   2. Update one plugin
#   0. Exit
#
# Requirements:
#   _cc_plugin_update
#   _cc_plugin_update_all
#   cc_info, cc_success, cc_error
#
# Example:
#   _cc_plugin_ui
##

function _cc_plugin_ui() {
  emulate -L zsh

  local choice
  local name

  # Interactive shell required.
  if [[ ! -o interactive ]]; then
    cc_error "Plugin UI requires an interactive shell"
    return 1
  fi

  while true; do
    print
    cc_info "ZSH PLUGIN MANAGER"
    print
    print "  1) Update all plugins"
    print "  2) Update one plugin"
    print "  0) Exit"
    print

    read -r "choice?Select an option: " || return 0

    case "$choice" in
    1)
      print
      _cc_plugin_update_all
      ;;

    2)
      print
      read -r "name?Plugin name: " || return 0

      if [[ -z "$name" ]]; then
        cc_warn "Plugin name cannot be empty"
        continue
      fi

      print
      _cc_plugin_update "$name"
      ;;

    0)
      cc_success "Bye!"
      return 0
      ;;

    *)
      cc_warn "Invalid option: ${choice}"
      ;;
    esac

    print
    read -r "?Press Enter to continue..." || return 0
  done
}
