#!/usr/bin/env zsh

# benchmarks/startup.zsh
#
# Benchmark Zsh startup performance with hyperfine.
#
# Usage:
#   ./benchmarks/startup.zsh
#   ./benchmarks/startup.zsh --runs 50
#   ./benchmarks/startup.zsh --warmup 10 --runs 50
#   ./benchmarks/startup.zsh --login

set -euo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

SCRIPT_DIR="${0:A:h}"
PROJECT_DIR="${SCRIPT_DIR:h}"

RUNS=30
WARMUP=5
LOGIN=false

# --------------------------------------------------
# Helpers
# --------------------------------------------------

usage() {
  cat <<'EOF'
Usage: startup.zsh [options]

Options:
  --runs N       Number of benchmark runs (default: 30)
  --warmup N     Number of warmup runs (default: 5)
  --login        Benchmark login + interactive shell
  -h, --help     Show this help
EOF
}

# --------------------------------------------------
# Arguments
# --------------------------------------------------

while (($#)); do
  case "$1" in
  --runs)
    (($# >= 2)) || cc_die "--runs requires a value"
    RUNS="$2"
    shift 2
    ;;
  --warmup)
    (($# >= 2)) || cc_die "--warmup requires a value"
    WARMUP="$2"
    shift 2
    ;;
  --login)
    LOGIN=true
    shift
    ;;
  -h | --help)
    usage
    exit 0
    ;;
  *)
    cc_die "Unknown option: $1"
    ;;
  esac
done

# --------------------------------------------------
# Validation
# --------------------------------------------------

[[ "$RUNS" == <-> ]] && ((RUNS > 0)) ||
  cc_die "--runs must be a positive integer"

[[ "$WARMUP" == <-> ]] && ((WARMUP >= 0)) ||
  cc_die "--warmup must be a non-negative integer"

(($+commands[hyperfine])) ||
  cc_die "hyperfine is not installed. Run: brew install hyperfine"

# --------------------------------------------------
# Benchmark
# --------------------------------------------------

if [[ "$LOGIN" == true ]]; then
  SHELL_MODE="Login + Interactive"
  BENCH_COMMAND='zsh -lic exit'
else
  SHELL_MODE="Interactive"
  BENCH_COMMAND='zsh -ic exit'
fi

print -P "%F{cyan}Zsh Startup Benchmark%f"
print "--------------------------------"
print "Project : $PROJECT_DIR"
print "Mode    : $SHELL_MODE"
print "Runs    : $RUNS"
print "Warmup  : $WARMUP"
print

cd "$PROJECT_DIR"

hyperfine \
  --warmup "$WARMUP" \
  --runs "$RUNS" \
  --shell=none \
  "$BENCH_COMMAND"
