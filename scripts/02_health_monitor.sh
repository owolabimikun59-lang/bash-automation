#!/usr/bin/env bash
# 02_health_monitor.sh
# Task 2: System health monitor (basic version, before refactoring).
# Captures disk, memory and process info into variables, compares them
# against thresholds with if statements, and reports using exit codes.
# Usage: ./scripts/02_health_monitor.sh [disk_threshold] [mem_threshold]
# Exit codes: 0 = healthy, 1 = a threshold was exceeded.

DISK_LIMIT="${1:-80}"     # percent
MEM_LIMIT="${2:-90}"      # percent
STATUS=0

# ---------- Capture system information into variables ----------
DISK_USED="$(df -P "$HOME" | awk 'NR==2 {gsub("%","",$5); print $5}')"
PROC_COUNT="$(ps aux | wc -l | tr -d ' ')"

if [ "$(uname)" = "Darwin" ]; then
  # macOS has no `free`; use sysctl and vm_stat instead.
  TOTAL_BYTES="$(sysctl -n hw.memsize)"
  PAGE_SIZE="$(vm_stat | awk '/page size of/ {print $8}')"
  AVAIL_PAGES="$(vm_stat | awk '/Pages (free|inactive|speculative)/ {gsub("\\.","",$3); s+=$3} END {print s}')"
  TOTAL_MB=$(( TOTAL_BYTES / 1024 / 1024 ))
  AVAIL_MB=$(( AVAIL_PAGES * PAGE_SIZE / 1024 / 1024 ))
else
  TOTAL_MB="$(free -m | awk '/^Mem:/ {print $2}')"
  AVAIL_MB="$(free -m | awk '/^Mem:/ {print $7}')"
fi
USED_MB=$(( TOTAL_MB - AVAIL_MB ))
MEM_USED=$(( USED_MB * 100 / TOTAL_MB ))

echo "===== System Health Report ($(date '+%Y-%m-%d %H:%M:%S')) ====="
echo "Disk used:    ${DISK_USED}%  (limit ${DISK_LIMIT}%)"
echo "Memory used:  ${MEM_USED}%  (limit ${MEM_LIMIT}%)  [${USED_MB}MB of ${TOTAL_MB}MB]"
echo "Processes:    ${PROC_COUNT}"

# ---------- Compare against thresholds ----------
if [ "$DISK_USED" -gt "$DISK_LIMIT" ]; then
  echo "WARNING: disk usage is above ${DISK_LIMIT}%"
  STATUS=1
else
  echo "OK: disk usage is within the limit"
fi

if [ "$MEM_USED" -gt "$MEM_LIMIT" ]; then
  echo "WARNING: memory usage is above ${MEM_LIMIT}%"
  STATUS=1
else
  echo "OK: memory usage is within the limit"
fi

# ---------- Report with an exit code ----------
if [ "$STATUS" -eq 0 ]; then
  echo "RESULT: system healthy (exit 0)"
else
  echo "RESULT: attention needed (exit 1)"
fi
exit "$STATUS"
