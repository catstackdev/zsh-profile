#!/bin/zsh
# Detect and set the system theme for OpenCode.

detect_and_set_theme() {
  local theme="light"

  if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == Dark ]]; then
    theme="dark"
  fi

  export SYSTEM_THEME="$theme"
  export OPENCODE_THEME="$theme"
  export COLORFGBG="15;0"

  [[ "$theme" == "light" ]] && export COLORFGBG="0;15"

  if [[ -n "$TMUX" ]]; then
    tmux set-environment -g SYSTEM_THEME "$theme" \; \
      set-environment -g OPENCODE_THEME "$theme" \; \
      set-environment -g COLORFGBG "$COLORFGBG" 2>/dev/null
  fi
}

# Run theme detection on shell startup
detect_and_set_theme

# Alias to update theme dynamically
alias update-theme='detect_and_set_theme'
