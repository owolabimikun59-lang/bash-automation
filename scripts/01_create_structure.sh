#!/usr/bin/env bash
# 01_create_structure.sh
# Task 1: Automate directory and file creation.
# Idempotent: it can be run many times without errors or duplicate content.
# Usage: ./scripts/01_create_structure.sh [base_dir]
# Example: ./scripts/01_create_structure.sh ~/demo_site

# ---------- Variables ----------
BASE_DIR="${1:-$HOME/demo_site}"          # first argument, or a default
TIMESTAMP="$(date '+%Y%m%d_%H%M%S')"      # command substitution -> dynamic names
DIRS="src docs logs config"               # folders to create

echo "Base directory: $BASE_DIR"

# ---------- Create nested directories ----------
# mkdir -p does not fail if the folder already exists (idempotent).
for d in $DIRS; do
  mkdir -p "$BASE_DIR/$d"
done
mkdir -p "$BASE_DIR/src/app/modules"      # nested structure in one command

# ---------- Create files only if they do not exist ----------
if [ ! -f "$BASE_DIR/README.txt" ]; then
  echo "Project created on $(date '+%Y-%m-%d %H:%M:%S')" > "$BASE_DIR/README.txt"
  echo "CREATED README.txt"
else
  echo "SKIPPED README.txt (already exists)"
fi

if [ ! -f "$BASE_DIR/config/settings.conf" ]; then
  echo "ENVIRONMENT=development" > "$BASE_DIR/config/settings.conf"
  echo "DEBUG=true" >> "$BASE_DIR/config/settings.conf"
  echo "CREATED config/settings.conf"
else
  echo "SKIPPED config/settings.conf (already exists)"
fi

# ---------- Timestamped file: a new one each run ----------
touch "$BASE_DIR/logs/run_$TIMESTAMP.log"
echo "Script run at $TIMESTAMP" >> "$BASE_DIR/logs/run_$TIMESTAMP.log"
echo "CREATED logs/run_$TIMESTAMP.log"

# ---------- Summary ----------
echo "---- Structure ----"
find "$BASE_DIR" | sort
exit 0
