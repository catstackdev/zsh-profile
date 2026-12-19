#!/bin/zsh

function cc_launchagents() {
  emulate -L zsh

  local action="$1"
  local plist="$2"
  local label
  local domain="gui/$(id -u)"

  # Interactive fallback
  if [[ -z "$action" ]]; then
    action=$(
      printf '%s\n' stop start restart |
        fzf --prompt="LaunchAgent Action > " \
          --height=40% \
          --reverse
    ) || return 0
  fi

  if [[ -z "$plist" ]]; then
    plist=$(
      find -L "$HOME/Library/LaunchAgents" \
        -maxdepth 1 -name '*.plist' |
        sort |
        fzf --prompt="Select LaunchAgent > " \
          --height=60% \
          --reverse \
          --preview 'plutil -p {}'
    ) || return 0
  fi

  case "$action" in
  start | stop | restart) ;;
  *)
    print -u2 "✗ Invalid action: $action"
    return 1
    ;;
  esac

  [[ "$plist" == /* ]] || plist="$HOME/Library/LaunchAgents/$plist"

  [[ -f "$plist" ]] || {
    print -u2 "✗ File not found: $plist"
    return 1
  }

  plutil -lint "$plist" >/dev/null || return 1

  label=$(/usr/libexec/PlistBuddy -c 'Print :Label' "$plist") || return 1

  print "\n${action}: ${label}"

  case "$action:$label" in
  stop:app.1mcp.serve)
    launchctl unload "$plist"
    ;;
  start:app.1mcp.serve)
    launchctl load "$plist"
    ;;
  restart:app.1mcp.serve)
    launchctl unload "$plist" 2>/dev/null
    launchctl load "$plist"
    ;;
  stop:*)
    launchctl bootout "$domain/$label"
    ;;
  start:*)
    launchctl bootstrap "$domain" "$plist"
    ;;
  restart:*)
    launchctl bootout "$domain/$label" 2>/dev/null
    launchctl bootstrap "$domain" "$plist"
    ;;
  esac || {
    print -u2 "✗ Failed: $action $label"
    return 1
  }

  print "✓ $action completed: $label"
}
