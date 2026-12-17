#!/bin/zsh

cc_preview::process() {
  emulate -L zsh
  setopt pipe_fail

  local name="${1:-}"
  local width="${FZF_PREVIEW_COLUMNS:-${COLUMNS:-100}}"
  local -a pids

  if [[ -z "$name" ]]; then
    cc_error "Missing process name"
    return 2
  fi

  pids=("${(@f)$(pgrep -x -- "$name" 2>/dev/null)}")
  pids=("${(@)pids:#}")

  cc_info "Process: $name"
  cc_success "Running: ${#pids}"
  print

  if ((${#pids} == 0)); then
    cc_warn "No running processes"
    return 0
  fi

  command ps -p "${(j:,:)pids}" \
    -o pid=,ppid=,%cpu=,%mem=,etime=,command= \
    -r |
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
