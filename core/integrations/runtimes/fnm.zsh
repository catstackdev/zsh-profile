#!/bin/zsh
# Command availability
(($+commands[fnm])) || return 0

# Interactive shell only
[[ -o interactive ]] || return 0

eval "$(fnm env --use-on-cd --version-file-strategy=recursive)"
# NOTE: using smartcache
# smartcache eval fnm env --use-on-cd --version-file-strategy=recursive
