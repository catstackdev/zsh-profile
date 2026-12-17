#!/bin/zsh

# Use the configured prefix or derive it from the brew launcher on PATH.
typeset -g _CC_BREW_PREFIX="${HOMEBREW_PREFIX:-}"
if [[ -z "$_CC_BREW_PREFIX" && -n "${commands[brew]-}" ]]; then
  _CC_BREW_PREFIX="${commands[brew]:h:h}"
fi
