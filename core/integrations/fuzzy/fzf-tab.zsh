#!/bin/zsh
# fzf-tab.zsh

## Load after oh-my-zsh.sh to avoid plugin conflicts.

# Completion descriptions
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' menu no

# Switch completion groups
zstyle ':fzf-tab:*' switch-group '<' '>'

# Preview window
zstyle ':fzf-tab:*' fzf-flags \
  --preview-window='right:60%:wrap'
# --preview-window='up:90%:wrap'

# Directories
# if (($+commands[eza])); then
#   zstyle ':fzf-tab:complete:*:*' fzf-preview \
#     '[[ -d "$realpath" ]] && eza --tree --level=2 --color=always "$realpath"'
# fi
# Files and directories
zstyle ':fzf-tab:complete:*:*' fzf-preview '
  if [[ -d "$realpath" ]]; then
    eza --tree --level=2 --color=always -- "$realpath"
  elif [[ -f "$realpath" ]]; then
    bat --paging=never --color=always --style=numbers -- "$realpath"
  fi
'
# Files, directories and images
# zstyle ':fzf-tab:complete:*:*' fzf-preview '
#   printf "\033[2J\033[H"
#
#   if [[ -d "$realpath" ]]; then
#     eza --tree --level=2 --color=always -- "$realpath"
#
#   elif [[ -f "$realpath" ]]; then
#     mime_type=$(file -b --mime-type -- "$realpath" 2>/dev/null)
#
#     case "$mime_type" in
#       image/*)
#         chafa \
#           --format sixel \
#           --clear \
#           --size 80x30 \
#           -- "$realpath"
#         ;;
#
#       *)
#         bat \
#           --paging=never \
#           --color=always \
#           --style=numbers \
#           -- "$realpath"
#         ;;
#     esac
#   fi
# '

# Environment variables
zstyle ':fzf-tab:complete:(-parameter-|-brace-parameter-|export|unset):*' \
  fzf-preview 'print -r -- ${(P)word}'

# Resolve the helper here so previews work from any working directory.
local preview_helper="${${(%):-%x}:A:h}/fzf-tab-helper.zsh"
zstyle ':fzf-tab:complete:(alias|unalias):*' fzf-preview "zsh -f ${(q)preview_helper} alias \"\$word\""
zstyle ':fzf-tab:complete:kill:*' fzf-preview "zsh -f ${(q)preview_helper} pid \"\$word\""
zstyle ':fzf-tab:complete:ps:*' fzf-preview "zsh -f ${(q)preview_helper} ps \"\$word\""
zstyle ':fzf-tab:complete:killall:*' fzf-preview "zsh -f ${(q)preview_helper} process \"\$word\""

# SSH hosts
zstyle ':fzf-tab:complete:ssh:*' \
  fzf-preview 'ssh -G "$word" 2>/dev/null | grep -E "^(hostname|user|port|identityfile) "'

# Git subcommands
zstyle ':fzf-tab:complete:git:*' \
  fzf-preview 'tldr --color always "git-$word" 2>/dev/null'

# General command preview
zstyle ':fzf-tab:complete:-command-:*' fzf-preview "zsh -f ${(q)preview_helper} command \"\$word\""
