#!/bin/zsh
# Shell behavior
setopt AUTO_CD
setopt CORRECT
setopt EXTENDED_GLOB
setopt NO_BEEP

# ZLE behavior
# Fix terminal rendering issues after macOS 15.1 update
unset zle_bracketed_paste
ZLE_REMOVE_SUFFIX_CHARS=$' \t\n;&'

# Oh My Zsh behavior
# Uncomment the following line if pasting URLs and other text is messed up.
DISABLE_MAGIC_FUNCTIONS=true

typeset -g ZSH_CONFIG_VERBOSE="${ZSH_CONFIG_VERBOSE:-false}"
