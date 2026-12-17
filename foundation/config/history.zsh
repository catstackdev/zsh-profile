#!/bin/zsh
#NOTE: i use atuin with autocompletion, so i don't need to use zsh history

## History file
HISTFILE="$HOME/.zsh_history"

## History size
HISTSIZE=50000
SAVEHIST=50000

## History behavior
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt SHARE_HISTORY

## Prefix-based history search
# autoload -Uz up-line-or-beginning-search
# autoload -Uz down-line-or-beginning-search
#
# zle -N up-line-or-beginning-search
# zle -N down-line-or-beginning-search
#
# bindkey -M emacs '^[[A' up-line-or-beginning-search
# bindkey -M emacs '^[[B' down-line-or-beginning-search
#
# bindkey -M viins '^[[A' up-line-or-beginning-search
# bindkey -M viins '^[[B' down-line-or-beginning-search
