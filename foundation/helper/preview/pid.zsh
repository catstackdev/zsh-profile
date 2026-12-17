#!/bin/zsh
#
cc_preview::pid() {
  emulate -L zsh

  local pid="${1:-}"
  local width="${FZF_PREVIEW_COLUMNS:-${COLUMNS:-100}}"

  # Only preview numeric PIDs
  if [[ ! "$pid" =~ '^[0-9]+$' ]]; then
    return 0
  fi

  command ps -p "$pid" \
    -o pid=,ppid=,%cpu=,%mem=,etime=,command= |
    command jq -Rn '
      [
        inputs
        | capture("^\\s*(?<pid>\\S+)\\s+(?<ppid>\\S+)\\s+(?<cpu>\\S+)\\s+(?<mem>\\S+)\\s+(?<etime>\\S+)\\s+(?<command>.*)$")
        | [.pid, .ppid, .cpu, .mem, .etime, .command]
      ] as $rows
      | {
          headers: ["PID", "PPID", "CPU%", "MEM%", "ELAPSED", "COMMAND"],
          rows: $rows
        }
    ' |
    command cc-table --color auto --width "$width"
}
