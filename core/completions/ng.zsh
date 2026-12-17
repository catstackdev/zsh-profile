#!/bin/zsh

# Command availability
(($+commands[ng])) || return 0

# Interactive shell only
[[ -o interactive ]] || return 0

# Completion cache
_ng_comp_cache="$HOME/.cache/ng-completion.zsh"

# Ensure cache directory exists
mkdir -p "${_ng_comp_cache:h}"

# Regenerate when missing or Angular CLI is newer
if [[ ! -f "$_ng_comp_cache" ]] || [[ "$commands[ng]" -nt "$_ng_comp_cache" ]]; then
  ng completion script >|"$_ng_comp_cache" 2>/dev/null
fi

# Load completion
[[ -f "$_ng_comp_cache" ]] && source "$_ng_comp_cache"
