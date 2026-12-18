#!/bin/zsh

# Prepare Homebrew paths and completions before compinit runs.
typeset -g ZSH_CONFIG_DIR="${${(%):-%x}:A:h:h}"
source "$ZSH_CONFIG_DIR/bootstrap/homebrew.zsh"
source "$ZSH_CONFIG_DIR/before/completions.zsh"
source "$ZSH_CONFIG_DIR/before/fpath.zsh"
