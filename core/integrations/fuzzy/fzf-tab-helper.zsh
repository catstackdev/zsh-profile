#!/bin/zsh

typeset -g ZSH_CONFIG_DIR="${0:A:h:h:h:h}"
local kind="${1-}"
local word="${2-}"

case "$kind" in
  alias | command)
    # Load the same aliases and functions the interactive profile defines.
    source "$ZSH_CONFIG_DIR/before/init.zsh"
    autoload -Uz compinit
    compinit -D -i
    local git_plugin="${ZSH:-$HOME/.oh-my-zsh}/plugins/git/git.plugin.zsh"
    [[ ! -r "$git_plugin" ]] || source "$git_plugin"
    source "$ZSH_CONFIG_DIR/init.zsh"

    if [[ "$kind" == alias ]]; then
      cc_preview::alias "$word"
    else
      cc_command::preview "$word"
    fi
    ;;
  pid | ps | process)
    # Process previews only need formatting helpers and the process functions.
    source "$ZSH_CONFIG_DIR/bootstrap/text/init.zsh"
    source "$ZSH_CONFIG_DIR/foundation/helper/preview/pid.zsh"
    if [[ "$kind" != pid ]]; then
      source "$ZSH_CONFIG_DIR/foundation/helper/preview/$kind.zsh"
    fi
    "cc_preview::$kind" "$word"
    ;;
  *)
    print -ru2 -- "Unknown preview: $kind"
    exit 2
    ;;
esac
