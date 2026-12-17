#!/bin/zsh
# Oh My Zsh has already initialized completions from fpath.
_cc_source_once "ng.zsh"
_cc_source_once "kubectl.zsh"

# Register a generated completion when it was unavailable during compinit.
if (($+commands[cc-table] && ! $+_comps[cc-table])); then
  if cc_generate_completion cc-table && [[ -r "$ZSH_CONFIG_DIR/completions/_cc-table" ]]; then
    compdef -a _cc-table cc-table
  fi
fi
