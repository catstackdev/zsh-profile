#!/bin/zsh
alias now='date +"%T"'
alias nowtime='now'
alias nowdate='date +"%d-%m-%Y"'

alias bc='bc -l'
alias rand.sha1='openssl sha1'
alias rand.base64='openssl rand -base64 32'

# alias check_ram='...'
# alias bugtickets='...'
## Private notes
# note() {
#   (
#     cd "$HOME/dotfiles/cybercat/.config/cybercat/notes" || return
#     "${EDITOR:-nvim}" "$@"
#   )
# }
# note-() {
#   local notes_dir="$HOME/dotfiles/cybercat/.config/cybercat/notes"
#   local selected
#
#   selected=$(
#     command fd --type f --hidden . "$notes_dir" 2>/dev/null |
#       fzf --prompt='open note> ' \
#         --height=40% \
#         --layout=reverse \
#         --no-multi
#   ) || return
#
#   [[ -n "$selected" ]] || return
#
#   "${EDITOR:-nvim}" "$selected"
# }
