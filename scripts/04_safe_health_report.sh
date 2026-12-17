#!/usr/bin/env bash
# 04_safe_health_report.sh
# Task 4: Input validation and safety.
# - set -e  : stop when a command fails
# - set -u  : treat unset variables as errors
# - set -o pipefail : a pipeline fails if any command in it fails
# - trap    : clean up temporary files, even on Ctrl+C or an error
# Usage: ./scripts/04_safe_health_report.sh <output_dir> [disk_limit] [mem_limit]
# Example: ./scripts/04_safe_health_report.sh ./artifacts 80 90

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/lib/functions.sh"

# ---------- Cleanup handler (runs on exit, Ctrl+C or termination) ----------
TMP_FILE=""
cleanup() {
  if [ -n "$TMP_FILE" ] && [ -f "$TMP_FILE" ]; then
    rm -f "$TMP_FILE"
    log "INFO" "Cleaned up temporary file"
  fi
}
trap cleanup EXIT
trap 'log "ERROR" "Interrupted"; exit 130' INT TERM

# ---------- Usage and input validation ----------
usage() {
  echo "Usage: $0 <output_dir> [disk_limit] [mem_limit]" >&2
  exit 2
}

if [ "$#" -lt 1 ]; then
  log "ERROR" "Missing output directory" >&2
  usage
fi

OUTPUT_DIR="$1"
DISK_LIMIT="${2:-80}"
MEM_LIMIT="${3:-90}"

if [ ! -d "$OUTPUT_DIR" ]; then
  log "ERROR" "Directory does not exist: $OUTPUT_DIR" >&2
  exit 2
fi
if [ ! -w "$OUTPUT_DIR" ]; then
  log "ERROR" "Directory is not writable: $OUTPUT_DIR" >&2
  exit 2
fi
if ! is_number "$DISK_LIMIT" || ! is_number "$MEM_LIMIT"; then
  log "ERROR" "Limits must be whole numbers (got '$DISK_LIMIT' and '$MEM_LIMIT')" >&2
  exit 2
fi
if [ "$DISK_LIMIT" -gt 100 ] || [ "$MEM_LIMIT" -gt 100 ]; then
  log "ERROR" "Limits must be between 0 and 100" >&2
  exit 2
fi

# ---------- Build the report in a temp file, then move it into place ----------
TMP_FILE="$(mktemp)"
REPORT="$OUTPUT_DIR/health_report_$(date '+%Y%m%d_%H%M%S').txt"

{
  echo "Health report - $(date '+%Y-%m-%d %H:%M:%S')"
  echo "Disk usage:   $(get_disk_usage "$HOME")% (limit ${DISK_LIMIT}%)"
  echo "Memory usage: $(get_memory_usage)% (limit ${MEM_LIMIT}%)"
  echo "Processes:    $(count_processes)"
  echo "Top 3 processes by CPU:"
  ps aux | sort -nrk 3 | awk 'NR<=3 {print "  " $11, $3 "%"}'
} > "$TMP_FILE"

mv "$TMP_FILE" "$REPORT"
TMP_FILE=""                       # moved, nothing left to clean up

log "INFO" "Report saved: $REPORT"
cat "$REPORT"
