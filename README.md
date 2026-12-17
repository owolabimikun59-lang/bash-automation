# Tasks Automation Using Bash Scripting

A beginner DevOps project: automating directory creation, system health monitoring, reusable functions, and defensive scripting with Bash.

Built and run on **macOS** (zsh terminal, Bash scripts). The scripts also work on Linux: they detect the operating system and use `vm_stat` and `sysctl` on macOS or `free` on Linux.

## Repository Structure

```
bash-automation/
├── README.md
├── docs/
│   └── notes.md                      <- detailed notes and troubleshooting
├── scripts/
│   ├── 01_create_structure.sh        <- Task 1
│   ├── 02_health_monitor.sh          <- Task 2
│   ├── 03_health_monitor_functions.sh <- Task 3
│   ├── 04_safe_health_report.sh      <- Task 4
│   ├── run_all.sh                    <- runs everything, saves output
│   └── lib/functions.sh              <- reusable function library
├── screenshots/                      <- evidence of scripts running
└── artifacts/                        <- real script outputs and reports
```

## How to Run

```bash
chmod +x scripts/*.sh
./scripts/run_all.sh                          # runs all tasks, saves output to artifacts/
./scripts/01_create_structure.sh ~/demo_site  # or run one script on its own
```

## What Each Script Does

| Script | Task | Logic |
|--------|------|-------|
| `01_create_structure.sh` | 1. Directory and file creation | Uses `mkdir -p` and `if [ ! -f ... ]` so it can be re-run without errors. File names include a timestamp from `date`. |
| `02_health_monitor.sh` | 2. System health monitor | Stores disk, memory and process data in variables, compares them with thresholds using `if`, and returns exit code `0` (healthy) or `1` (warning). |
| `lib/functions.sh` and `03_health_monitor_functions.sh` | 3. Functions | The checks become functions (`log`, `get_disk_usage`, `check_threshold`...) that take arguments (`$1`, `$2`), use `local` variables, and are loaded with `source`. |
| `04_safe_health_report.sh` | 4. Validation and safety | Uses `set -euo pipefail`, checks the directory and the numbers before running, and a `trap` removes the temporary file on exit or Ctrl+C. |
| `run_all.sh` | 5. Organisation | Runs every script and saves the output and exit codes in `artifacts/`. |

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success, everything healthy |
| 1 | A threshold was exceeded (warning) |
| 2 | Invalid input (missing, non-numeric or out-of-range argument, bad directory) |
| 130 | Interrupted with Ctrl+C |

## Results

- Task 1 ran twice: the first run created the files, the second skipped them (`SKIPPED ... already exists`) and only created a new timestamped log, so the script is idempotent.
- Task 2 and 3 report healthy at the default limits (exit 0) and report warnings with a low limit such as `1 1` (exit 1).
- Task 4 rejects missing, non-existent and non-numeric input with exit code 2 and writes a timestamped report when the input is valid.

See `artifacts/` for the real output and `screenshots/` for the terminal evidence.

## Completion Checklist

- [x] Task 1: idempotent directory and file creation with timestamps
- [x] Task 2: health monitor with variables, `if` checks and exit codes
- [x] Task 3: refactored with functions, arguments, `local` variables and a sourced library
- [x] Task 4: `set -euo pipefail`, input validation and `trap` cleanup
- [x] Task 5: scripts, docs, screenshots and artifacts organised in separate folders
- [x] All scripts are commented and executable (`chmod +x`)
- [x] Inputs are validated and errors return clear exit codes
- [x] Repository is organised and pushed to GitHub

## Learning Summary

I learned how to make a script safe to run more than once by checking whether files exist before creating them. I used exit codes (0 for healthy, 1 for a warning, 2 for bad input) so a script can tell other programs what happened. Moving repeated code into functions and loading them with `source` made my scripts shorter and easier to reuse. I also learned that `set -euo pipefail`, input checks and `trap` stop a script from failing silently or leaving files behind. A problem I solved was that macOS has no `free` command, so I used `vm_stat` and `sysctl` to measure memory instead.
