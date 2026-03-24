#!/usr/bin/env bash
set -euo pipefail

REPORT_PATH="${1:-.reports/textidote-data.txt}"

echo "total_warnings=$(awk '/^Found [0-9]+ warning\(s\)/{sum+=$2} END{print sum+0}' "$REPORT_PATH")"
awk '/^### /{file=$2} /^Found [0-9]+ warning\(s\)/{n=$2+0; if(n>0) printf "%s %d\n", file, n}' "$REPORT_PATH"
