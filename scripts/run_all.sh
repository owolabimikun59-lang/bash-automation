#!/usr/bin/env bash
# run_all.sh
# Runs every project script and saves the real output into artifacts/
# as evidence. Exit codes are recorded too.
# Usage: ./scripts/run_all.sh     (run from the project root)

ART="$(pwd)/artifacts"
DEMO="$HOME/demo_site"
mkdir -p "$ART"

# run_step FILE_NAME COMMAND...  -> runs the command, saves output and exit code
run_step() {
  local outfile="$1"; shift
  {
    echo "\$ $*"
    "$@"
    echo "[exit code: $?]"
  } 2>&1 | tee "$ART/$outfile"
  echo
}

echo "=== Task 1: create structure (run twice to prove idempotency) ==="
run_step 01_create_structure_run1.txt ./scripts/01_create_structure.sh "$DEMO"
run_step 01_create_structure_run2.txt ./scripts/01_create_structure.sh "$DEMO"

echo "=== Task 2: health monitor ==="
run_step 02_health_monitor_ok.txt ./scripts/02_health_monitor.sh
run_step 02_health_monitor_warning.txt ./scripts/02_health_monitor.sh 1 1

echo "=== Task 3: refactored with functions ==="
run_step 03_functions_ok.txt ./scripts/03_health_monitor_functions.sh
run_step 03_functions_warning.txt ./scripts/03_health_monitor_functions.sh 1 1

echo "=== Task 4: validation and safety ==="
run_step 04_validation_no_args.txt ./scripts/04_safe_health_report.sh
run_step 04_validation_bad_dir.txt ./scripts/04_safe_health_report.sh /does/not/exist
run_step 04_validation_bad_limit.txt ./scripts/04_safe_health_report.sh "$ART" abc 90
run_step 04_report_success.txt ./scripts/04_safe_health_report.sh "$ART" 80 90

echo "Done. Evidence saved in $ART"
