#!/usr/bin/env zsh
#
#TODO:
# cargo install cargo-update
# go install github.com/nao1215/gup@latest
# go install mvdan.cc/gofumpt@latest
# go install github.com/segmentio/golines@latest

_update::help() {
  cat <<'EOF'
Usage: update [--all | component...]

Run update with no arguments to show the plan.

Options:
  --all       Run all updates in the order shown in the plan.
  macos       Run macOS software update.
  brew        Update and upgrade Homebrew packages.
  npm         Upgrade global npm packages.
  omz         Update Oh My Zsh.
  gems        Upgrade global Ruby gems.
  rust        Update Rust toolchains (rustup).
  cargo       Upgrade cargo-installed binaries.
  go          Upgrade go-installed binaries.
  uv          Update uv and uv-managed global tools.
  -h, --help  Display this help message.
EOF
}

# --- helpers ---

# skip (not fail) when a tool isn't installed
_update::need() {
  if ! command -v "$1" >/dev/null 2>&1; then
    cc_warn "⏭️  $1 not found, skipping"
    return 1
  fi
}

# --- Update operations ---

_update::macos() {
  cc_info "🔧 Running macOS software update..."
  sudo softwareupdate -i -a
}

_update::brew() {
  cc_info "🍺 Updating Homebrew..."
  brew update &&
    brew upgrade &&
    brew cleanup
}

_update::npm() {
  _update::need npm || return 0
  cc_info "📦 Upgrading global npm packages..."
  npm update -g
}

_update::omz() {
  cc_info "📖 Updating Oh My Zsh..."
  omz update
}

_update::gems() {
  cc_info "💎 Upgrading global Ruby gems..."
  sudo gem update
}

_update::rust() {
  _update::need rustup || return 0
  cc_info "🦀 Updating Rust toolchains..."
  rustup update
}

_update::cargo() {
  _update::need cargo || return 0
  if ! cargo install-update --version >/dev/null 2>&1; then
    cc_warn "⏭️  cargo-update not installed (cargo install cargo-update), skipping"
    return 0
  fi
  cc_info "📦 Upgrading cargo-installed binaries..."
  cargo install-update -a
}

_update::go() {
  _update::need gup || return 0
  cc_info "🐹 Upgrading go-installed binaries..."
  gup update
}
_update::uv() {
  _update::need uv || return 0

  cc_info "🐍 Updating uv..."
  uv self update &&
    uv tool upgrade --all
}

# --- Public entry point ---

update() {
  emulate -L zsh

  local -a all_components=(macos brew omz npm gems rust cargo go uv)
  local -a components
  local component rc

  # Help
  if (($# == 1)) && [[ "$1" == -h || "$1" == --help ]]; then
    _update::help
    return 0
  fi

  # A bare invocation previews the plan.
  if (($# == 0)); then
    print -r -- "Update plan (in order)"
    printf '  %s\n' "${all_components[@]}"
    print -r -- "Run update --all to apply the plan, or update <component> to run selected updates."
    return 0
  elif (($# == 1)) && [[ "$1" == --all ]]; then
    components=("${all_components[@]}")
  else
    components=("$@")
  fi

  # Validate all options before running anything
  for component in "${components[@]}"; do
    if ((! ${all_components[(Ie)$component]})); then
      cc_error "Unknown update option: $component"
      _update::help
      return 2
    fi
  done

  # Execute
  for component in "${components[@]}"; do
    "_update::$component"
    rc=$?

    if ((rc != 0)); then
      cc_error "Update failed: $component (exit: $rc)"
      return "$rc"
    fi
  done

  cc_success "🛠️ Updates complete!"
}
