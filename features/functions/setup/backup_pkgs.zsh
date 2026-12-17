#!/bin/zsh

_backup::dir() { print -r -- "${PKG_BACKUP_DIR:-$HOME/dotfiles/backup}"; }

#NOTE: for restore
# brew bundle --file=~/dotfiles/backup/Brewfile
# gup import --input ~/dotfiles/backup/gup.conf
# xargs -n1 cargo install < ~/dotfiles/backup/cargo-crates.txt
# grep -v '^#' ~/dotfiles/backup/npm-globals.txt | xargs npm i -g
# cat ~/dotfiles/backup/pnpm-globals.txt | xargs pnpm add -g

_backup::brew() {
  local d="$1"
  # Brewfile: formulae, casks, taps, mas, vscode ... အကုန်ပါ
  brew bundle dump --force --file="$d/Brewfile" || return $?
  # leaves = ကိုယ်တိုင် install လုပ်တာချည်း (dependency မပါ)၊ ဖတ်ရလွယ်
  brew leaves >"$d/brew-leaves.txt"
}

_backup::go() {
  local d="$1"
  # gup export က gup.conf ထုတ်ပေးတယ် (import နဲ့ ပြန်သွင်းလို့ရ)
  if ! gup export --output "$d/gup.conf"; then
    command rm -f -- "$d/gup.conf" || return $?
    gup list >"$d/go-bins.txt"
  fi
}

_backup::cargo() {
  # "name v1.2.3:" ပုံစံ → name ပဲယူ
  cargo install --list | awk '/^[a-zA-Z0-9_-]+ v/ {print $1}' \
    >"$1/cargo-crates.txt"
}

_backup::npm() {
  local d="$1" node_v
  node_v=$(node -v) || return $?
  {
    echo "# node: $node_v"
    # depth=0 = top-level global package ပဲ၊ npm/corepack ကို ဖယ်
    npm ls -g --depth=0 --parseable 2>/dev/null |
      tail -n +2 | sed 's|.*/node_modules/||' |
      sed -E '/^(npm|corepack)$/d'
  } >"$d/npm-globals.txt"
}

_backup::pnpm() {
  pnpm ls -g --depth=0 --parseable 2>/dev/null |
    tail -n +2 | sed 's|.*/node_modules/||' \
      >"$1/pnpm-globals.txt"
}

_backup::rustup() {
  rustup toolchain list >"$1/rustup-toolchains.txt" || return $?
  rustup component list --installed >"$1/rustup-components.txt"
}

_backup::publish() {
  local stage_dir="$1" destination="$2"
  local previous="$stage_dir/previous" file name
  local -a files=("$stage_dir"/*(N.)) replaced=()

  mkdir -- "$previous" || return 1
  for file in "${files[@]}"; do
    name="${file:t}"
    if [[ -L "$destination/$name" || (-e "$destination/$name" && ! -f "$destination/$name") ]]; then
      cc_error "Cannot replace backup path: $destination/$name"
      return 1
    fi
    if [[ -f "$destination/$name" ]]; then
      command cp -p -- "$destination/$name" "$previous/$name" || return 1
    fi
  done

  for file in "${files[@]}"; do
    name="${file:t}"
    if command mv -f -- "$file" "$destination/$name"; then
      replaced+=("$name")
      continue
    fi

    cc_error "Could not publish backup: $name"
    for name in "${replaced[@]}"; do
      if [[ -f "$previous/$name" ]]; then
        command mv -f -- "$previous/$name" "$destination/$name" || keep_stage=1
      else
        command rm -f -- "$destination/$name" || keep_stage=1
      fi
    done
    if ((keep_stage)); then
      cc_error "Backup recovery files remain in $previous"
    fi
    return 1
  done
}

backup() (
  emulate -L zsh
  setopt pipe_fail
  local d=$(_backup::dir) c stage_dir
  local -i keep_stage=0 failed=0
  local -a all=(brew go cargo rustup npm pnpm)
  local -a todo=("${@:-${all[@]}}") available=()
  local -A tools=(brew brew go gup cargo cargo rustup rustup npm npm pnpm pnpm)

  for c in "${todo[@]}"; do
    ((${all[(Ie)$c]})) || {
      cc_error "Unknown backup target: $c"
      return 2
    }
  done

  for c in "${todo[@]}"; do
    if command -v "${tools[$c]}" >/dev/null; then
      available+=("$c")
    elif (($#)); then
      cc_error "Cannot back up $c: ${tools[$c]} is unavailable"
      failed=1
    else
      cc_warn "Skipping $c: ${tools[$c]} is unavailable"
    fi
  done

  ((! failed)) || return 1
  if ((${#available} == 0)); then
    cc_error "No package managers available to back up"
    return 1
  fi

  mkdir -p -- "$d" || return 1
  zmodload zsh/system || return 1
  local lock_file="$d/.snapshot.lock.tmp"
  : >>"$lock_file" || return 1
  if ! zsystem flock -t 10 "$lock_file"; then
    cc_error "Could not lock backup directory: $d"
    return 1
  fi

  stage_dir=$(mktemp -d "$d/.snapshot.XXXXXXXX") || return 1
  trap '((keep_stage)) || command rm -rf -- "$stage_dir"' EXIT
  for c in "${available[@]}"; do
    cc_info "Backing up $c"
    if ! "_backup::$c" "$stage_dir"; then
      cc_error "$c backup failed"
      failed=1
    fi
  done

  ((! failed)) || return 1
  local -a exports=("$stage_dir"/*(N.))
  if ((${#exports} == 0)); then
    cc_error "No package lists were generated"
    return 1
  fi

  _backup::publish "$stage_dir" "$d" || return 1
  cc_success "Saved package lists to $d"
)
