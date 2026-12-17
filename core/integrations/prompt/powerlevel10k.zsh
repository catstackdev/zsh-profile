#!/bin/zsh
local theme_file="$_CC_BREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"
[[ -n "$_CC_BREW_PREFIX" && -r "$theme_file" ]] || return 0

# Instant prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

ZSH_THEME="powerlevel10k/powerlevel10k"

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

source "$theme_file"
