#!/bin/zsh
##
# Command preview utilities.
#
# Usage:
#   cc_command::preview COMMAND
#
# Supports:
#   - Directories (trailing slash or actual directory)
#   - Text files (bat / cat fallback)
#   - Binary files (file metadata)
#   - Shell functions
#   - Aliases
#   - Parameters / Variables
#   - Builtins
#   - External executables
#   - tldr documentation
#   - --help fallback
##

cc_command::preview() {
  emulate -L zsh

  local cmd="${1:-}"
  local dir
  local mime
  local page

  # Missing command
  if [[ -z "$cmd" ]]; then
    print -P '%F{red}Missing command name%f'
    return 2
  fi

  # Directory
  if [[ "$cmd" == */ ]]; then
    dir="${cmd%/}"
    dir="${dir:-/}"

    if [[ ! -d "$dir" ]]; then
      print -P '%F{red}Directory not found: %f'"$cmd"
      return 1
    fi

    print -P '%F{blue}Directory: %f'"$cmd"
    print

    command ls -lah -- "$dir"
    return $?
  fi

  # File
  if [[ -f "$cmd" ]]; then
    # cc_preview::file "$cmd"
    echo "hello"
  fi

  # Shell function
  if (($+functions[$cmd])); then
    print -P '%F{cyan}Function: %f'"$cmd"
    print

    functions "$cmd"
    return 0
  fi

  # Alias
  if (($+aliases[$cmd])); then
    print -P '%F{yellow}Alias: %f'"$cmd"
    print

    alias "$cmd"
    return 0
  fi

  # Parameter / Variable
  if (($+parameters[$cmd])); then
    print -P '%F{magenta}Parameter: %f'"$cmd"
    print

    typeset -p "$cmd"
    return $?
  fi

  # Builtin
  if (($+builtins[$cmd])); then
    print -P '%F{blue}Builtin: %f'"$cmd"
    print

    whence -v "$cmd"
    return 0
  fi

  # External executable
  if (($+commands[$cmd])); then
    print -P '%F{green}Executable: %f'"$cmd"
    print

    type -a "$cmd"

    print

    # tldr documentation
    if (($+commands[tldr])); then
      if command tldr --color always "$cmd" 2>/dev/null; then
        return 0
      fi
    fi

    # --help fallback
    print -P '%F{cyan}Help: %f'"$cmd --help"
    print

    command "$cmd" --help 2>&1 | head -60
    return 0
  fi

  # Not found
  print -P '%F{red}Not found: %f'"$cmd"
  return 127
}
