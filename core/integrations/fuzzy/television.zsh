#!/bin/zsh

(($+commands[tv])) || return 0

# Preserve the real executable before defining the wrapper.
typeset -g _CC_TV_BIN="${commands[tv]}"

function tv() {
  if [[ "$1" != "atuin-history" ]]; then
    command "$_CC_TV_BIN" "$@"
    return $?
  fi

  local selected
  selected="$("$_CC_TV_BIN" "$@")"

  [[ -n "$selected" ]] && print -z -- "$selected"
}

if (($+functions[smartcache])); then
  smartcache eval tv init zsh
else
  local hook=""
  hook=$("$_CC_TV_BIN" init zsh) || return $?
  eval "$hook"
fi
