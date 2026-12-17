#!/usr/bin/env bash
# 03_health_monitor_functions.sh
# Task 3: The health monitor refactored with functions.
# Shows: named functions, arguments ($1, $2), `local` variables,
# and sourcing an external function library.
# Usage: ./scripts/03_health_monitor_functions.sh [disk_limit] [mem_limit]

# Load the function library (path is relative to this script's folder)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/functions.sh
source "$SCRIPT_DIR/lib/functions.sh"

# run_checks DISK_LIMIT MEM_LIMIT -> returns 0 if healthy, 1 otherwise
run_checks() {
  local disk_limit="$1"       # first argument
  local mem_limit="$2"        # second argument
  local result=0
  local disk mem

  disk="$(get_disk_usage "$HOME")"
  mem="$(get_memory_usage)"

  check_threshold "Disk usage"   "$disk" "$disk_limit" || result=1
  check_threshold "Memory usage" "$mem"  "$mem_limit"  || result=1
  log "INFO" "Running processes: $(count_processes)"
  return "$result"
}

log "INFO" "Starting health check"
run_checks "${1:-80}" "${2:-90}"
EXIT_CODE=$?                  # $? holds the exit code of the last command

if [ "$EXIT_CODE" -eq 0 ]; then
  log "INFO" "All checks passed (exit 0)"
else
  log "ERROR" "One or more checks failed (exit $EXIT_CODE)"
fi
exit "$EXIT_CODE"
