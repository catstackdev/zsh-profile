#!/bin/zsh

# Normal note → inbox
zkn() {
  zknew inbox "$*"
}

# Resource note → resources
zkr() {
  zknew resources "$*"
}

# Daily note → daily/YYYY-MM-DD.md
zkd() {
  local title="$(date +%Y-%m-%d)"
  local dir="daily"

  zknew "$dir" "$title"
}
