#!/bin/zsh
##
# Plugin: zsh-smartcache
# Repo: https://github.com/QuarticCat/zsh-smartcache
#
# Load the plugin through the shared plugin loader.
##

_cc_plugin_load \
  zsh-smartcache \
  https://github.com/QuarticCat/zsh-smartcache

##
# Cache maintenance:
# Remove cached fnm evaluations when needed.
#
# Manual cleanup:
# rm -f "$HOME/.cache/zsh-smartcache"/eval-fnm-*
##
