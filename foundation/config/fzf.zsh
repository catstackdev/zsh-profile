#!/bin/zsh

# ctrl + t
# cd ** and tap => mean open fzf
# kill -9 **
# unset **
# export **
# unalias **
# ctr + r => history
# Shift-Tab
# ssh **Tab

# FZF theme
local fg="#CBE0F0"
local purple="#B388FF"
local blue="#06BCE4"
local cyan="#2CF9ED"

export FZF_DEFAULT_OPTS="--color=fg:${fg},bg:-1,preview-bg:-1,gutter:-1,hl:${purple},fg+:${cyan}:bold,bg+:-1,hl+:${purple},info:${blue},prompt:${cyan},pointer:${cyan},marker:${cyan},spinner:${cyan},header:${cyan}"

# Use fd instead of find
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

# Preview options
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"
