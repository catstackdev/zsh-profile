#!/bin/zsh
##
# Initialize the Zsh plugin manager.
# WARNING: dont forgot to update local completions
##

function cc_plugin() {
  emulate -L zsh

  local action="${1:-}"
  local module

  case "$action" in
  check)
    module="check.zsh"
    ;;
  update | update-all)
    module="update.zsh"
    ;;
  install)
    module="install.zsh"
    ;;
  *)
    cc_error "Usage: cc_plugin {check|install|update|update-all}"
    return 2
    ;;
  esac

  _cc_source_once "${module}" || return $?

  shift

  case "$action" in
  check)
    _cc_plugin_check "$@"
    ;;
  update)
    _cc_plugin_update "$@"
    ;;
  update-all)
    _cc_plugin_update_all "$@"
    ;;
  install)
    _cc_plugin_install "$@"
    ;;
  esac
}
