#!/bin/zsh
#
cc_preview::ps() {
  emulate -L zsh

  local candidate="${1:-}"
  local width="${FZF_PREVIEW_COLUMNS:-${COLUMNS:-100}}"

  # PID → process details
  if [[ "$candidate" =~ '^[0-9]+$' ]]; then
    cc_preview::pid "$candidate"
    return $?
  fi

  case "$candidate" in
  -A)
    print -r -- "DESCRIPTION"
    print -r -- "Display all processes, including those without a controlling terminal."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -A"
    print -r -- "  ps -Ao pid,ppid,command"
    ;;

  -a)
    print -r -- "DESCRIPTION"
    print -r -- "Display processes belonging to other users as well as your own."
    print -r -- "Processes without a controlling terminal are excluded unless -x is used."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -a"
    print -r -- "  ps -ax"
    ;;

  a)
    print -r -- "DESCRIPTION"
    print -r -- "BSD-style process selection modifier."
    print -r -- "Include processes associated with terminals beyond the default selection."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps ax"
    print -r -- "  ps aux"
    ;;

  -c | c)
    print -r -- "DESCRIPTION"
    print -r -- "Display the executable name instead of the full command line."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -c"
    ;;

  -d)
    print -r -- "DESCRIPTION"
    print -r -- "Display all processes except session leaders."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -d"
    ;;

  -e)
    print -r -- "DESCRIPTION"
    print -r -- "Display all processes."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -e"
    ;;

  -f)
    print -r -- "DESCRIPTION"
    print -r -- "Display a full-format listing."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -ef"
    ;;

  -p)
    print -r -- "DESCRIPTION"
    print -r -- "Select processes by PID."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -p 1234"
    print -r -- "  ps -p 1234,5678"
    ;;

  -u)
    print -r -- "DESCRIPTION"
    print -r -- "Select processes by effective user ID or name."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -u root"
    print -r -- "  ps -u $(whoami)"
    ;;

  -U)
    print -r -- "DESCRIPTION"
    print -r -- "Select processes by real user ID or name."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -U root"
    ;;

  -o)
    print -r -- "DESCRIPTION"
    print -r -- "Choose custom output columns."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -Ao pid,ppid,%cpu,%mem,command"
    print -r -- "  ps -p 1234 -o pid,command"
    ;;

  -r)
    print -r -- "DESCRIPTION"
    print -r -- "Sort processes by CPU usage."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -A -r"
    ;;

  -x | x)
    print -r -- "DESCRIPTION"
    print -r -- "Include processes without controlling terminals."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -ax"
    print -r -- "  ps aux"
    ;;

  -w)
    print -r -- "DESCRIPTION"
    print -r -- "Use wider output."
    print
    print -r -- "EXAMPLE"
    print -r -- "  ps -Aw"
    ;;

  *)
    print -r -- "PS OPTION"
    print -r -- "  $candidate"
    print
    print -r -- "No description available in this preview."
    print -r -- "Try: man ps"
    ;;
  esac
}
