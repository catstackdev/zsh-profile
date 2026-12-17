#!/bin/zsh
#
# _cc_source_once "functions/network/myip.zsh"

# Register network functions for lazy loading.
# fpath=("$ZSH_CONFIG_DIR/functions/network" $fpath)
fpath=("${${(%):-%x}:A:h}" $fpath)

autoload -Uz myip
