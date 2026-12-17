#!/bin/zsh
# Custom navi ZLE widgets

(($+commands[navi])) || return 0
[[ -o interactive ]] || return 0

# Keymaps
typeset -ga _CC_NAVI_KEYMAPS=(main emacs viins vicmd)

# Daily-curated widget
if ((! $+functions[_navi_daily_widget])); then
  _navi_daily_widget() {
    local input="$LBUFFER"
    local replacement

    replacement="$(navi --print --tag-rules daily </dev/tty)"

    if [[ -n "$replacement" ]]; then
      LBUFFER="${input}${replacement}"
    fi

    zle redisplay
  }

  zle -N _navi_daily_widget
fi

# Full picker widget
if ((! $+functions[_navi_picker_widget])); then
  _navi_picker_widget() {
    local query="$LBUFFER"
    local replacement

    replacement="$(navi --print --query "$query" </dev/tty)"

    if [[ -n "$replacement" ]]; then
      LBUFFER="$replacement"
    fi

    zle redisplay
  }

  zle -N _navi_picker_widget
fi

# Bind keys
_cc_navi_bind_keys() {
  local km

  for km in "${_CC_NAVI_KEYMAPS[@]}"; do
    bindkey -M "$km" '^n' _navi_picker_widget 2>/dev/null
    bindkey -M "$km" '^g' _navi_daily_widget 2>/dev/null
  done
}

# Initial binding
_cc_navi_bind_keys

# Re-assert after fzf initialization.
autoload -Uz add-zsh-hook

_cc_navi_rebind_keys() {
  _cc_navi_bind_keys

  add-zsh-hook -d precmd _cc_navi_rebind_keys
  unfunction _cc_navi_rebind_keys 2>/dev/null
}

add-zsh-hook precmd _cc_navi_rebind_keys
