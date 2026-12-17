#!/bin/zsh
# Config registry
typeset -gA CC_CONFIG_FILES=(
  zsh "$HOME/.zshrc"
  tmux "$HOME/.tmux.conf"
  profile "$HOME/.profile"
  git "$HOME/.gitconfig"
  ssh "$HOME/.ssh/config"
  nvim "$HOME/.config/nvim/init.lua"
  mpv "$HOME/.config/mpv/mpv.conf"
  sesh "$HOME/.config/sesh/sesh.toml"
)

# What to do after editing each config
typeset -gA CC_CONFIG_ACTIONS=(
  zsh source
  tmux tmux
  profile source
  git none
  ssh none
  nvim none
  mpv none
  sesh none
)

# Optional aliases for registry keys
typeset -gA CC_CONFIG_ALIASES=(
  prof profile
  conf nvim
)

function cc_config() {
  local selected="${1:-}"
  local file action

  # Show picker when no argument is provided.
  if [[ -z "$selected" ]]; then
    (($+commands[fzf])) || {
      print -u2 "Error: fzf is required."
      return 1
    }

    selected="$(
      printf '%s\n' ${(ok)CC_CONFIG_FILES} |
        fzf --prompt="Edit config > "
    )" || return 1

    [[ -n "$selected" ]] || return 1
  fi

  # Resolve aliases.
  selected="${CC_CONFIG_ALIASES[$selected]:-$selected}"

  file="${CC_CONFIG_FILES[$selected]}"
  action="${CC_CONFIG_ACTIONS[$selected]}"

  if [[ -z "$file" ]]; then
    print -u2 "Unknown config: $selected"
    return 1
  fi

  # Special case: Cybercat config comes from environment.
  if [[ "$selected" == cybercat ]]; then
    file="${CYBERCAT_CONFIG:-}"
    [[ -n "$file" ]] || {
      print -u2 "CYBERCAT_CONFIG is not set."
      return 1
    }
    action=source-profile
  fi

  if [[ ! -e "$file" ]]; then
    print -u2 "Config not found: $file"
    return 1
  fi

  nvim "$file" || return $?

  case "$action" in
  source)
    source "$file" || return $?
    ;;
  tmux)
    tmux source-file "$file" || return $?
    ;;
  source-profile)
    source "$HOME/.profile" || return $?
    ;;
  none)
    ;;
  *)
    print -u2 "Unknown reload action: $action"
    return 1
    ;;
  esac

  print "Done: $selected"
}
