#!/bin/zsh
#
# colors.zsh - Terminal text formatting helpers
#

# Prevent duplicate loading
if ((${+_CC_COLORS_LOADED})); then
  return 0
fi
typeset -g _CC_COLORS_LOADED=1

# ANSI reset
typeset -g CC_RESET=$'\e[0m'

# Foreground colors
typeset -gA CC_COLORS=(
  black $'\e[30m'
  red $'\e[31m'
  green $'\e[32m'
  yellow $'\e[33m'
  blue $'\e[34m'
  magenta $'\e[35m'
  cyan $'\e[36m'
  white $'\e[37m'
  default $'\e[39m'
)

# Background colors
typeset -gA CC_BG_COLORS=(
  black $'\e[40m'
  red $'\e[41m'
  green $'\e[42m'
  yellow $'\e[43m'
  blue $'\e[44m'
  magenta $'\e[45m'
  cyan $'\e[46m'
  white $'\e[47m'
  default $'\e[49m'
)

# Text styles
typeset -gA CC_STYLES=(
  b $'\e[1m' # Bold
  d $'\e[2m' # Dim
  i $'\e[3m' # Italic
  u $'\e[4m' # Underline
  r $'\e[7m' # Reverse
  s $'\e[9m' # Strikethrough
)
