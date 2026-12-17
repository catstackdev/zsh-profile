#!/bin/zsh

[[ -o interactive ]] && (($+commands[pyenv])) || return 0

local pyenv_bin="${commands[pyenv]:A}"
local pyenv_root="${PYENV_ROOT:-$HOME/.pyenv}"
local plugins_present=0
[[ ! -d "$pyenv_root/plugins" ]] || plugins_present=1
local cache_file="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/pyenv-$plugins_present${pyenv_bin}${pyenv_root:a}.zsh"

cc_load_cached_init "$cache_file" "$pyenv_root/plugins" "$pyenv_bin" init - --no-rehash zsh || return $?

# Refresh shims when an interpreter or an installed command changes.
local rehash_stamp="$pyenv_root/shims/.zsh-rehash"
local rehashed_bin=""
[[ ! -f "$rehash_stamp" ]] || rehashed_bin="$(<"$rehash_stamp")"
local shim_input
for shim_input in "$pyenv_bin" "$pyenv_root/versions" "$pyenv_root"/versions/*/bin(N-/); do
  if [[ "$rehashed_bin" != "$pyenv_bin" || "$shim_input" -nt "$rehash_stamp" ]]; then
    "$pyenv_bin" rehash && print -r -- "$pyenv_bin" >|"$rehash_stamp"
    break
  fi
done
