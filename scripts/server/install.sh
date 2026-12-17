#!/bin/sh
set -eu

log() {
  printf '\n==> %s\n' "$1"
}

install_packages() {
  if ! command -v apt-get >/dev/null 2>&1; then
    echo "This installer currently supports Debian/Ubuntu only." >&2
    exit 1
  fi

  log "Updating package lists"
  sudo apt-get update

  log "Installing CLI tools"
  sudo apt-get install -y \
    zsh \
    neovim \
    git \
    fzf \
    ripgrep \
    fd-find \
    bat \
    eza \
    zoxide \
    atuin \
    starship
}

main() {
  install_packages
  log "Installation complete"
}

main "$@"
# rsync -avz ./bash/script/install.sh aws-server:~/dotfiles/ && ssh aws-server 'chmod +x ~/dotfiles/install.sh; ~/dotfiles/install.sh;'
