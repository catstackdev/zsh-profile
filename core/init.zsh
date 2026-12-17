#!/bin/zsh

autoload -U add-zsh-hook
zmodload zsh/datetime 2>/dev/null

_cc_source_once "completions/init.zsh"
_cc_source_once "integrations/init.zsh"
_cc_source_once "widgets/init.zsh"
