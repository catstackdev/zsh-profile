#!/bin/zsh

# typeset -gU path

# Local environment
[[ -f "$HOME/.local/bin/env" ]] && source "$HOME/.local/bin/env"

local -a brew_rustup=() brew_postgresql=()
if [[ -n "$_CC_BREW_PREFIX" ]]; then
  [[ ! -d "$_CC_BREW_PREFIX/opt/rustup/bin" ]] || brew_rustup=("$_CC_BREW_PREFIX/opt/rustup/bin")
  [[ ! -d "$_CC_BREW_PREFIX/opt/postgresql@17/bin" ]] || brew_postgresql=("$_CC_BREW_PREFIX/opt/postgresql@17/bin")
fi

# SOC PATH ==========================================================
# Custom PATH entries
path=(
  "$HOME/.docker/bin"
  "${brew_rustup[@]}"
  "$HOME/.cargo/bin"
  "${brew_postgresql[@]}"
  "$HOME/.local/share/nvim/mason/bin"
  "$HOME/Library/pnpm"
  /usr/local/sbin
  "$HOME/.local/bin"
  "$HOME/dotfiles/.gemini/commands"
  "$HOME/.config/db/bin"
  "$HOME/.lnctl/bin"
  "${path[@]}"
)

# Go tools
if command -v go >/dev/null 2>&1; then
  path=("$(go env GOPATH)/bin" "${path[@]}")
fi

# export PYENV_ROOT="$HOME/.pyenv"
# export PATH="$PYENV_ROOT/bin:$PATH"
path=("$HOME/.pyenv/bin" "${path[@]}")

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"

# EOC PATH ==========================================================
