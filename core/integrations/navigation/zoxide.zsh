#!/bin/zsh
# Zoxide shell integration
(($+commands[zoxide])) || return 0

eval "$(zoxide init zsh)"

# Replace cd with zoxide navigation.
alias cd='z'
