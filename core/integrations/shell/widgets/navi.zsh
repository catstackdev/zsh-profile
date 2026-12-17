#!/bin/zsh
# navi shell integration

(($+commands[navi])) || return 0

export NAVI_CONFIG="${NAVI_CONFIG:-$HOME/.config/navi/config.yaml}"

# Load upstream Zsh integration.
# This initializes navi's own ZLE widget.
if ((! $+widgets[_navi_widget])) &&
  ((! $+widgets[_call_navi])); then
  source <(navi widget zsh) 2>/dev/null
fi
