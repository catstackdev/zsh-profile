#!/bin/zsh

(($+commands[tv])) || return 0
[[ -o interactive ]] || return 0

function _cc_tv_atuin_history_widget() {
  local selected

  selected="$(command tv atuin-history --input "$LBUFFER")"

  if [[ -n "$selected" ]]; then
    LBUFFER="$selected"
    RBUFFER=""
  fi

  zle reset-prompt
}

zle -N _cc_tv_atuin_history_widget
bindkey '^X^R' _cc_tv_atuin_history_widget
