#!/bin/zsh

case "$PROMPT_ENGINE" in
p10k)
  _cc_source_once "powerlevel10k.zsh"
  ;;
starship)
  _cc_source_once "starship.zsh"
  ;;
*)
  print -u2 "Unknown prompt engine: $PROMPT_ENGINE"
  ;;
esac
