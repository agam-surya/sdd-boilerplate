#!/usr/bin/env bash
# Kit tests (not installed into projects). Usage: bash tests/run.sh
set -uo pipefail
cd "$(dirname "$0")" || exit 1
for tool in git jq perl rg; do command -v "$tool" >/dev/null || { echo "ERROR: $tool not found" >&2; exit 2; }; done
bash hook_test.sh & a=$!
bash traceability_test.sh & b=$!
rc=0; wait "$a" || rc=1; wait "$b" || rc=1
exit "$rc"
