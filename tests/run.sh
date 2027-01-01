#!/usr/bin/env bash
# Kit tests (not installed into projects). Usage: bash tests/run.sh
set -uo pipefail
cd "$(dirname "$0")" || exit 1
for tool in git jq perl rg; do command -v "$tool" >/dev/null || { echo "ERROR: $tool not found" >&2; exit 2; }; done
pids=() rc=0
for t in *_test.sh; do bash "$t" & pids+=($!); done
for p in "${pids[@]}"; do wait "$p" || rc=1; done
exit "$rc"
