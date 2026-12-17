#!/usr/bin/env bash
# functions.sh - reusable function library (sourced by other scripts).
# Not run directly. Use it with:  source "$(dirname "$0")/lib/functions.sh"

# log LEVEL MESSAGE   (uses $1 and $2)
log() {
  local level="$1"
  local message="$2"
  echo "[$(date '+%H:%M:%S')] [$level] $message"
}

# get_disk_usage PATH  -> prints the percent used, without the % sign
get_disk_usage() {
  local path="${1:-$HOME}"
  df -P "$path" | awk 'NR==2 {gsub("%","",$5); print $5}'
}

# get_memory_usage -> prints the percent of memory used
get_memory_usage() {
  local total_mb avail_mb page_size avail_pages
  if [ "$(uname)" = "Darwin" ]; then
    total_mb=$(( $(sysctl -n hw.memsize) / 1024 / 1024 ))
    page_size="$(vm_stat | awk '/page size of/ {print $8}')"
    avail_pages="$(vm_stat | awk '/Pages (free|inactive|speculative)/ {gsub("\\.","",$3); s+=$3} END {print s}')"
    avail_mb=$(( avail_pages * page_size / 1024 / 1024 ))
  else
    total_mb="$(free -m | awk '/^Mem:/ {print $2}')"
    avail_mb="$(free -m | awk '/^Mem:/ {print $7}')"
  fi
  echo $(( (total_mb - avail_mb) * 100 / total_mb ))
}

# count_processes -> prints the number of running processes
count_processes() {
  ps aux | wc -l | tr -d ' '
}

# check_threshold NAME VALUE LIMIT -> returns 0 if OK, 1 if above the limit
check_threshold() {
  local name="$1"
  local value="$2"
  local limit="$3"
  if [ "$value" -gt "$limit" ]; then
    log "WARN" "$name is ${value}% (limit ${limit}%)"
    return 1
  fi
  log "OK" "$name is ${value}% (limit ${limit}%)"
  return 0
}

# is_number VALUE -> returns 0 if VALUE is a whole number
is_number() {
  case "$1" in
    ''|*[!0-9]*) return 1 ;;
    *) return 0 ;;
  esac
}
