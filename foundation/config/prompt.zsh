#!/bin/zsh
# Select prompt engine
PROMPT_ENGINE="p10k"

if [[ "$TERM_PROGRAM" == "Alacritty" ]]; then
  PROMPT_ENGINE="starship"
fi
