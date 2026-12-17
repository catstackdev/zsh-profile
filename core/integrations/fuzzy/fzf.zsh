#!/bin/zsh

# FZF shell integration
(($+commands[fzf])) || return 0
eval "$(fzf --zsh)"

# fzf's shell setup binds Tab again after fzf-tab has loaded.
if (($+widgets[fzf-tab-complete])); then
  bindkey -M emacs '^I' fzf-tab-complete
  bindkey -M viins '^I' fzf-tab-complete
fi

# fd path completion
_fzf_compgen_path() {
  fd --hidden --exclude .git . "$1"
}

_fzf_compgen_dir() {
  fd --type=d --hidden --exclude .git . "$1"
}

# Advanced completion preview
# _fzf_comprun() {
#   local command=$1
#   shift
#
#   case "$command" in
#   cd)
#     fzf --preview 'eza --tree --color=always {} | head -200' "$@"
#     ;;
#   export | unset)
#     fzf --preview "eval 'echo $'{}" "$@"
#     ;;
#   ssh)
#     fzf --preview 'dig {}' "$@"
#     ;;
#   *)
#     fzf --preview 'bat -n --color=always --line-range :500 {}' "$@"
#     ;;
#   esac
# }
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)
      fzf --preview 'eza --tree --level=2 --color=always {}' "$@"
      ;;

    kill)
      fzf --preview \
        'ps -p {} -o pid=,ppid=,user=,%cpu=,%mem=,etime=,command=' "$@"
      ;;

    export | unset)
      fzf --preview 'printenv {} 2>/dev/null' "$@"
      ;;

    unalias)
      fzf --preview 'alias {} 2>/dev/null' "$@"
      ;;

    ssh)
      fzf --preview \
        'ssh -G {} 2>/dev/null | grep -E "^(hostname|user|port|identityfile) "' "$@"
      ;;

    *)
      fzf --preview \
        'bat -n --color=always --line-range :500 {} 2>/dev/null' "$@"
      ;;
  esac
}

_fzf-edit() {
  emulate -L zsh

  local dir="${1:A}"
  local prompt="${2:-open file> }"
  local selected

  [[ -d "$dir" ]] || return 1

  selected=$(
    command fd --type f --hidden --exclude .git . "$dir" |
      fzf --prompt="$prompt" \
        --height=40% \
        --layout=reverse \
        --no-multi
  ) || return

  [[ -n "$selected" ]] || return

  "${EDITOR:-nvim}" "$selected"
}
