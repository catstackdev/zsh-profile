#!/bin/zsh
# you-should-use.zsh
[[ -o interactive ]] || return 0
local plugin_file="$_CC_BREW_PREFIX/opt/zsh-you-should-use/share/zsh-you-should-use/you-should-use.plugin.zsh"
[[ -n "$_CC_BREW_PREFIX" && -r "$plugin_file" ]] || return 0
source "$plugin_file"
# Display reminder after command execution
export YSU_MESSAGE_POSITION="after"

# Show only the best matching alias
export YSU_MODE="BESTMATCH"

# Ignore aliases that you don't want reminders for
# export YSU_IGNORED_ALIASES=("ll" "gs")
