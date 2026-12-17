#!/bin/zsh

_cc_source_once "history/init.zsh"
_cc_source_once "cli/init.zsh"
_cc_source_once "fuzzy/init.zsh"
_cc_source_once "navigation/init.zsh"

## Shell tools
_cc_source_once "shell/init.zsh" # after atuin, because autosuggestions use that
#runtimes
_cc_source_once "runtimes/init.zsh"

# PROMPT
_cc_source_once "prompt/init.zsh" # NOTE: do latest
