#!/bin/zsh

# _cc_source_once "core/integrations/api.zsh"
_cc_lazy::command "api" "api.zsh"
# _cc_source_once "core/integrations/thefuck.zsh"
_cc_lazy::alias "fuck" "thefuck.zsh"
_cc_lazy::alias "fk" "thefuck.zsh"

_cc_source_once "bat.zsh"
_cc_source_once "direnv.zsh"
_cc_source_once "eza.zsh"
_cc_source_once "you-should-use.zsh"
_cc_source_once "zk/init.zsh"
