#!/bin/zsh

fpath=(
  "$ZSH_CONFIG_DIR/completions"
  "$HOME/.config/cybercat/profile/completions"
  "$HOME/.config/db/completions"
  "$HOME/.zsh"
  $fpath
)

# Rustup
# cargo: _cargo ships inside each rustup toolchain, not Homebrew's site-functions.
fpath=("$HOME"/.rustup/toolchains/*/share/zsh/site-functions(N) $fpath)

# Go
# go: zsh's stock _go only covers gccgo/gofmt. oh-my-zsh's `#compdef go` _golang
# works without enabling the plugin (which would also pull in its aliases).
if [[ -d "${ZSH:-$HOME/.oh-my-zsh}/plugins/golang" ]]; then
  fpath=("${ZSH:-$HOME/.oh-my-zsh}/plugins/golang" $fpath)
fi

# Homebrew links installed formulae under opt, including after upgrades.
if [[ -n "$_CC_BREW_PREFIX" && -d "$_CC_BREW_PREFIX/opt/zsh-completions/share/zsh-completions" ]]; then
  fpath=("$_CC_BREW_PREFIX/opt/zsh-completions/share/zsh-completions" $fpath)
fi

if [[ -n "$_CC_BREW_PREFIX" && -d "$_CC_BREW_PREFIX/share/zsh/site-functions" &&
  ${fpath[(Ie)$_CC_BREW_PREFIX/share/zsh/site-functions]} == 0 ]]; then
  fpath+=("$_CC_BREW_PREFIX/share/zsh/site-functions")
fi
