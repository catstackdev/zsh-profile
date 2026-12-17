#!/bin/zsh
#
source "$ZSH_CONFIG_DIR/bootstrap/text/init.zsh"    # before loader
source "$ZSH_CONFIG_DIR/bootstrap/resolve/init.zsh" # before loader
source "$ZSH_CONFIG_DIR/bootstrap/loader.zsh"       # depend on color.zsh and print.zsh , resolve_path.zsh
if ((! ${+_CC_BREW_PREFIX})); then
  _cc_source_once "homebrew.zsh"
fi
_cc_source_once "plugin_load.zsh"
_cc_source_once "lazy-load.zsh" # after loader
_cc_source_once "zsh-smartcache.zsh"
