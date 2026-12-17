#!/bin/zsh

# Atuin shell integration
(($+commands[atuin])) || return 0
[[ -o interactive ]] || return 0

export ATUIN_TMUX_POPUP=false

# Initialize Atuin widgets, hooks and session.
# Keep native Up-arrow behavior.
local atuin_bin="${commands[atuin]:A}"
local atuin_config="${ATUIN_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/atuin}/config.toml"
local config_present=0
[[ ! -f "$atuin_config" ]] || config_present=1
local cache_file="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/atuin-${+ATUIN_NOBIND}-$config_present${atuin_bin}${atuin_config:a}.zsh"

cc_load_cached_init "$cache_file" "$atuin_config" "$atuin_bin" init zsh --disable-up-arrow || return $?

# Rebind Ctrl-R after fzf's shell integration.
# Run once, on the first prompt.
autoload -Uz add-zsh-hook

function _cc_atuin_rebind_ctrl_r() {
  bindkey '^r' atuin-search

  add-zsh-hook -d precmd _cc_atuin_rebind_ctrl_r
  unfunction _cc_atuin_rebind_ctrl_r
}

add-zsh-hook precmd _cc_atuin_rebind_ctrl_r
