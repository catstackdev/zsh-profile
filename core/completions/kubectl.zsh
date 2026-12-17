#!/bin/zsh

[[ -o interactive ]] && (($+commands[kubectl])) || return 0

local kubectl_bin="${commands[kubectl]:A}"
local cache_file="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/kubectl${kubectl_bin}.zsh"
local cache_tmp

if [[ ! -s "$cache_file" || "$kubectl_bin" -nt "$cache_file" ]]; then
  if mkdir -p "${cache_file:h}" && cache_tmp=$(mktemp "$cache_file.XXXXXXXX"); then
    if ! "$kubectl_bin" completion zsh >"$cache_tmp" || [[ ! -s "$cache_tmp" ]] ||
      ! command mv -f -- "$cache_tmp" "$cache_file"; then
      command rm -f -- "$cache_tmp"
    fi
  fi
fi

if [[ -s "$cache_file" ]]; then
  source "$cache_file"
fi
