#!/bin/zsh

# Resolve config root
typeset -g ZSH_CONFIG_DIR="${${(%):-%x}:A:h}"

# Verbose mode
: "${ZSH_CONFIG_VERBOSE:=false}"

if [[ "$ZSH_CONFIG_VERBOSE" == true ]]; then
  print -u2 -- "[zsh-config] init started"
fi

source "$ZSH_CONFIG_DIR/bootstrap/init.zsh"

_cc_source_once "foundation/init.zsh"
_cc_source_once "core/init.zsh"
_cc_source_once "features/init.zsh"
