#!/bin/zsh

# Leader: Ctrl-X + <letter> opens a picker from the prompt.
# Two kinds of picker, each registered with one line:
#   LEADER_TV_CHANNELS  letter -> tv channel (output pasted onto the prompt)
#   LEADER_FN_PICKERS   letter -> function name; it prints the command line to
#                       run (see leader::pick_sesh), which is then executed as
#                       a normal foreground command, not inside the zle widget.
# ^X^R (tv-atuin-history) is a separate Ctrl-chord and does not clash.

# Widgets only make sense in interactive shells.
[[ -o interactive ]] || return 0

# letter -> tv channel (skipped entirely when tv is missing)
typeset -gA LEADER_TV_CHANNELS=(
  r run
  d deps
  v dev-servers
  p ports
  # s channels
)

# letter -> custom picker function
typeset -gA LEADER_FN_PICKERS=(
  s leader::pick_sesh
  l leader::pick_channels
)

# Custom picker: pick a tv channel from `tv list-channels`; prints the command
# that opens it.
function leader::pick_channels() {
  local channel

  channel="$(command tv list-channels | command tv)"
  [[ -n "$channel" ]] && print -r -- "command tv ${(q)channel}"
}

# Custom picker: sesh sessions in fzf-tmux (same UI as the tmux popup bind).
# Prints the `sesh connect` command for the chosen session.
# Enter connects; ^a/^t/^g/^x/^f switch source, ^d kills the tmux session.
function leader::pick_sesh() {
  local selected

  selected="$(
    sesh list --icons | fzf-tmux -p 80%,70% \
      --color=bg:-1,preview-bg:-1 \
      --no-sort --ansi --border-label ' sesh ' --prompt '⚡  ' \
      --header '  ^a all ^t tmux ^g configs ^x zoxide ^d tmux kill ^f find' \
      --bind 'tab:down,btab:up' \
      --bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list --icons)' \
      --bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list -t --icons)' \
      --bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list -c --icons)' \
      --bind 'ctrl-x:change-prompt(📁  )+reload(sesh list -z --icons)' \
      --bind 'ctrl-f:change-prompt(🔎  )+reload(fd -H -d 2 -t d -E .Trash . ~)' \
      --bind 'ctrl-d:execute(tmux kill-session -t {2..})+change-prompt(⚡  )+reload(sesh list --icons)' \
      --preview-window 'right:55%' \
      --preview 'sesh preview {}'
  )"

  # Drop the leading icon column; fd results (no icon) have a single field.
  [[ -n "$selected" ]] && print -r -- "sesh connect ${(q)${selected#* }}"
}

function leader::widget_tv() {
  local channel="$1"
  local selected

  [[ -n "$LEADER_DEBUG" ]] && print -r -- "$(date +%T) widget=${WIDGET} channel=${channel} keys=${(V)KEYS}" >>"${TMPDIR:-/tmp}/leader.log"

  zle -I
  selected="$(command tv "$channel" </dev/tty)"

  if [[ -n "$selected" ]]; then
    LBUFFER="$selected"
    RBUFFER=""
  fi

  zle reset-prompt
}

function leader::widget_fn() {
  local picker="$1"
  local cmd

  zle -I
  cmd="$("$picker")"

  if [[ -n "$cmd" ]]; then
    # Run it as a real command: tmux attach/switch-client and tv need a
    # normal foreground tty, which a zle widget doesn't give them.
    BUFFER="$cmd"
    zle accept-line
  else
    zle reset-prompt
  fi
}

function leader::bind() {
  local key target

  if command -v tv >/dev/null 2>&1; then
    for key target in "${(@kv)LEADER_TV_CHANNELS}"; do
      eval "function leader::tv_${target//-/_}() { leader::widget_tv ${target} }"
      zle -N "leader-tv-${target}" "leader::tv_${target//-/_}"
      bindkey -r "^x${key}" 2>/dev/null
      bindkey "^x${key}" "leader-tv-${target}"
    done
  fi

  for key target in "${(@kv)LEADER_FN_PICKERS}"; do
    eval "function ${target}_widget() { leader::widget_fn ${target} }"
    zle -N "leader-fn-${target}" "${target}_widget"
    bindkey -r "^x${key}" 2>/dev/null
    bindkey "^x${key}" "leader-fn-${target}"
  done
}

leader::bind
