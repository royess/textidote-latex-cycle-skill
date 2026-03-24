#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-$(pwd)}"
TARGET_GLOB="${2:-data/*.tex}"
REPORT_PATH="${3:-.reports/textidote-data.txt}"

TEXTIDOTE_BIN="$ROOT_DIR/bin/textidote"
REPORT_FULL="$ROOT_DIR/$REPORT_PATH"

mkdir -p "$(dirname "$REPORT_FULL")"
: > "$REPORT_FULL"

shopt -s nullglob
files=( "$ROOT_DIR"/$TARGET_GLOB )

if [[ ${#files[@]} -eq 0 ]]; then
  echo "No files matched: $TARGET_GLOB" >&2
  exit 1
fi

for f in "${files[@]}"; do
  printf "### %s\n" "$f" >> "$REPORT_FULL"
  LC_ALL=C.UTF-8 LANG=C.UTF-8 \
    "$TEXTIDOTE_BIN" --no-color --encoding UTF-8 "$f" >> "$REPORT_FULL" 2>&1 || true
  printf "\n" >> "$REPORT_FULL"
done
