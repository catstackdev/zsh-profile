#!/bin/zsh

# Miniforge location
[[ -n "$_CC_BREW_PREFIX" ]] || return 0
_CONDA_ROOT="$_CC_BREW_PREFIX/Caskroom/miniforge/base"

# Skip if Conda is unavailable
[[ -x "$_CONDA_ROOT/bin/conda" ]] || return 0

# Lazy initialization state
typeset -gi _CONDA_INITIALIZED=0

conda() {
  if ((! _CONDA_INITIALIZED)); then
    local hook

    hook="$("$_CONDA_ROOT/bin/conda" shell.zsh hook 2>/dev/null)" || {
      print -u2 "Failed to initialize Conda"
      return 1
    }

    eval "$hook"
    _CONDA_INITIALIZED=1
  fi

  conda "$@"
}
