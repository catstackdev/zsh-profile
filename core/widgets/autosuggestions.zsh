#!/bin/zsh
# Atuin-backed Up/Down history navigation
# - Empty buffer: browse all Atuin history
# - Non-empty buffer: strict prefix matching
# - Up: older command
# - Down: newer command / restore original input

(($+commands[atuin])) || return 0
[[ -o interactive ]] || return 0

# ---------------------------------------------------------------------------
# State
# ---------------------------------------------------------------------------

typeset -ga _CC_ATUIN_RESULTS=()
typeset -gi _CC_ATUIN_INDEX=0
typeset -g _CC_ATUIN_ORIGINAL=''
typeset -g _CC_ATUIN_QUERY=''

# ---------------------------------------------------------------------------
# Reset
# ---------------------------------------------------------------------------

_cc_atuin_history_reset() {
  _CC_ATUIN_RESULTS=()
  _CC_ATUIN_INDEX=0
  _CC_ATUIN_ORIGINAL=''
  _CC_ATUIN_QUERY=''
}

# ---------------------------------------------------------------------------
# Fetch history from Atuin
# ---------------------------------------------------------------------------

_cc_atuin_history_fetch() {
  emulate -L zsh

  local query="$1"
  local output
  local line
  local i

  local -A seen
  local -a results=()

  _CC_ATUIN_RESULTS=()

  output="$(command atuin search \
    --limit 1000 \
    --format '{command}' \
    "$query" 2>/dev/null)" || return 1

  for line in "${(@f)output}"; do
    [[ -n "$line" ]] || continue

    # Strict prefix matching.
    if [[ -n "$query" && "$line" != "$query"* ]]; then
      continue
    fi

    # Remove duplicate commands.
    [[ -n "${seen[$line]-}" ]] && continue
    seen[$line]=1

    results+=("$line")
  done

  # Reverse: newest first, assuming Atuin returned oldest first.
  for ((i = ${#results}; i >= 1; i--)); do
    _CC_ATUIN_RESULTS+=("${results[i]}")
  done

  ((${#_CC_ATUIN_RESULTS[@]} > 0))
}

# ---------------------------------------------------------------------------
# Up: older matching command
# ---------------------------------------------------------------------------

_cc_atuin_history_up() {
  emulate -L zsh

  # Continue cycling if the current buffer is our selected result.
  if ((_CC_ATUIN_INDEX > 0)) &&
    [[ "$BUFFER" == "${_CC_ATUIN_RESULTS[_CC_ATUIN_INDEX]}" ]]; then

    if ((_CC_ATUIN_INDEX < ${#_CC_ATUIN_RESULTS[@]})); then
      ((_CC_ATUIN_INDEX++))
    fi

  else
    # Start a fresh search.
    local query="$LBUFFER"

    _cc_atuin_history_reset

    _CC_ATUIN_ORIGINAL="$BUFFER"
    _CC_ATUIN_QUERY="$query"

    if ! _cc_atuin_history_fetch "$query"; then
      _cc_atuin_history_reset
      return
    fi

    _CC_ATUIN_INDEX=1
  fi

  BUFFER="${_CC_ATUIN_RESULTS[_CC_ATUIN_INDEX]}"
  CURSOR=${#BUFFER}

  zle reset-prompt
}

# ---------------------------------------------------------------------------
# Down: newer matching command / restore original input
# ---------------------------------------------------------------------------

_cc_atuin_history_down() {
  emulate -L zsh

  if ((_CC_ATUIN_INDEX > 0)) &&
    [[ "$BUFFER" == "${_CC_ATUIN_RESULTS[_CC_ATUIN_INDEX]}" ]]; then

    if ((_CC_ATUIN_INDEX > 1)); then
      ((_CC_ATUIN_INDEX--))
      BUFFER="${_CC_ATUIN_RESULTS[_CC_ATUIN_INDEX]}"
    else
      BUFFER="$_CC_ATUIN_ORIGINAL"
      _cc_atuin_history_reset
    fi

    CURSOR=${#BUFFER}
    zle reset-prompt
  else
    _cc_atuin_history_reset
    zle down-line-or-history
  fi
}

# ---------------------------------------------------------------------------
# Register widgets
# ---------------------------------------------------------------------------

zle -N _cc_atuin_history_up
zle -N _cc_atuin_history_down

# ---------------------------------------------------------------------------
# Bind Up / Down
# ---------------------------------------------------------------------------

zmodload zsh/terminfo 2>/dev/null

local up_key="${terminfo[kcuu1]:-$'\e[A'}"
local down_key="${terminfo[kcud1]:-$'\e[B'}"

for keymap in emacs viins; do
  bindkey -M "$keymap" "$up_key" _cc_atuin_history_up
  bindkey -M "$keymap" "$down_key" _cc_atuin_history_down
done
