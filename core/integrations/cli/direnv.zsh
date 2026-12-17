#!/bin/zsh

# direnv shell integration

# Skip if direnv is unavailable
(($+commands[direnv])) || return 0

# Interactive shell only
[[ -o interactive ]] || return 0

# Suppress loading/unloading messages
export DIRENV_LOG_FORMAT="${DIRENV_LOG_FORMAT-}"

if (($+functions[smartcache])); then
  smartcache eval direnv hook zsh
else
  local hook=""
  hook=$(direnv hook zsh) || return $?
  eval "$hook"
fi
