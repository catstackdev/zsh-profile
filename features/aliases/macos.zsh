#!/bin/zsh
#
alias poweroff='sudo /sbin/shutdown -h now'

# alias st='open -a "Sublime Text 2"'

alias mount='mount | column -t'
alias localip="ifconfig en0 inet | grep 'inet ' | awk '{ print \$2 }'"

# alias glslDebug='open ~/dotfiles/cybercat/.config/cybercat/tools/glsl-debug.html'
