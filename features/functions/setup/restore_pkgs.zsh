#!/bin/zsh

_restore::run() {
  if ((dry)); then
    print -r -- "  would run: ${(j: :)${(q)@}}"
  else
    "$@"
  fi
}

_restore::need_tool() {
  ((dry)) || command -v "$1" >/dev/null || {
    cc_error "Required restore tool unavailable: $1"
    return 1
  }
}

_restore::need_file() {
  [[ -f "$1" && -r "$1" ]] && return 0
  cc_error "Backup file unavailable: $1"
  return 1
}

_restore::brew() {
  _restore::need_tool brew && _restore::need_file "$d/Brewfile" || return 1
  _restore::run brew bundle --file="$d/Brewfile"
}

_restore::rustup() {
  _restore::need_tool rustup || return 1
  local line toolchain component
  local -i failed=0
  if _restore::need_file "$d/rustup-toolchains.txt"; then
    while IFS= read -r line || [[ -n "$line" ]]; do
      toolchain="${line%% *}"
      [[ -n "$toolchain" ]] || continue
      if ! _restore::run rustup toolchain install "$toolchain"; then
        cc_error "Toolchain failed: $toolchain"
        failed=1
      elif [[ "$line" == *"(default)"* ]] && ! _restore::run rustup default "$toolchain"; then
        cc_error "Could not set the default toolchain: $toolchain"
        failed=1
      fi
    done <"$d/rustup-toolchains.txt" || failed=1
  else
    failed=1
  fi

  if _restore::need_file "$d/rustup-components.txt"; then
    while IFS= read -r line || [[ -n "$line" ]]; do
      # Strip the architecture-specific suffix from the component name.
      component="${line%%-(aarch64|x86_64)-*}"
      [[ -n "$component" ]] || continue
      if ! _restore::run rustup component add "$component"; then
        cc_error "Component failed: $component"
        failed=1
      fi
    done <"$d/rustup-components.txt" || failed=1
  else
    failed=1
  fi
  return "$failed"
}

_restore::go() {
  local config="$d/gup.conf" list="$d/go-bins.txt"
  if [[ -f "$config" && ! "$list" -nt "$config" ]] &&
    ( ((dry)) || command -v gup >/dev/null); then
    _restore::need_file "$config" || return 1
    _restore::run gup import --input "$config"
    return $?
  fi

  if [[ -f "$config" && ! -f "$list" ]]; then
    _restore::need_tool gup
    return 1
  fi
  _restore::need_tool go && _restore::need_file "$list" || return 1
  _restore::install_lines "$list" go install
}

_restore::cargo() {
  _restore::need_tool cargo && _restore::need_file "$d/cargo-crates.txt" || return 1
  _restore::install_lines "$d/cargo-crates.txt" cargo install
}

_restore::npm() {
  _restore::need_tool npm && _restore::need_file "$d/npm-globals.txt" || return 1
  _restore::install_lines "$d/npm-globals.txt" npm install -g
}

_restore::pnpm() {
  _restore::need_tool pnpm && _restore::need_file "$d/pnpm-globals.txt" || return 1
  _restore::install_lines "$d/pnpm-globals.txt" pnpm add -g
}

_restore::install_lines() {
  local file="$1" package
  shift
  local -i failed=0

  while IFS= read -r package || [[ -n "$package" ]]; do
    [[ -n "$package" && "$package" != \#* ]] || continue
    if [[ "$1" == go ]]; then
      # Convert the gup list format (name: module@version) to a go install target.
      package="${package#*:}"
      package="${package#"${package%%[![:space:]]*}"}"
      package="${package%%@*}"
      [[ -n "$package" ]] || continue
      package+=@latest
    fi
    if ! _restore::run "$@" "$package"; then
      cc_error "Package failed: $package"
      failed=1
    fi
  done <"$file" || failed=1
  return "$failed"
}

restore() (
  emulate -L zsh
  local d="${PKG_BACKUP_DIR:-$HOME/dotfiles/backup}" target
  local -i dry=0 apply_all=0 failed=0
  local -a all=(brew rustup cargo go npm pnpm) todo=()

  for target in "$@"; do
    case "$target" in
      -n | --dry-run) dry=1 ;;
      --all) apply_all=1 ;;
      -h | --help)
        print -r -- "Usage: restore [-n|--dry-run] [--all | target...]"
        print -r -- "Run restore with no arguments to preview all targets."
        print -r -- "Targets: ${all[*]}"
        return 0
        ;;
      *) todo+=("$target") ;;
    esac
  done

  if ((apply_all && ${#todo})); then
    cc_error "Use --all by itself or specify individual restore targets."
    return 2
  fi
  if ((${#todo} == 0)); then
    todo=("${all[@]}")
    ((apply_all)) || dry=1
  fi

  for target in "${todo[@]}"; do
    if ((! ${all[(Ie)$target]})); then
      cc_error "Unknown restore target: $target"
      return 2
    fi
  done

  local lock_file="$d/.snapshot.lock.tmp"
  if [[ -f "$lock_file" ]]; then
    if ! zmodload zsh/system || ! zsystem flock -r -t 10 "$lock_file"; then
      cc_error "Could not lock backup directory: $d"
      return 1
    fi
  fi

  if ((dry)); then
    cc_info "Restore plan from $d"
  fi
  for target in "${todo[@]}"; do
    cc_info "Restore target: $target"
    if ! "_restore::$target"; then
      cc_error "$target restore incomplete"
      failed=1
    fi
  done

  ((! failed)) || return 1
  if ((dry)); then
    print -r -- "Run restore --all to apply every target, or restore <target> for selected targets."
  else
    cc_success "Restore finished from $d"
  fi
)
