#!/bin/zsh

# Real credential values live in .env (gitignored) — never put a real
ENV_FILE="$ZSH_CONFIG_DIR/env_secret.env"
if [[ -f "$ENV_FILE" ]]; then
  set -a
  if source "$ENV_FILE"; then
    set +a
  else
    local rc=$?
    set +a
    cc_error "Failed to load $ENV_FILE (exit: $rc)"
  fi
elif [[ "$CYBERCAT_VERBOSE" == "true" ]]; then
  cc_warn "$ENV_FILE not found — copy .env.example and configure it"
fi

export TLRC_CONFIG="$HOME/.config/tlrc/config.toml"
export OLLAMA_API_BASE=http://127.0.0.1:11434
export GEMINI_CONFIG_DIR="$HOME/dotfiles/.gemini"

export N8N_TRACKER_WEBHOOK="" # set to https://vpn.cybercat.space:5678/webhook/tracker
