#!/usr/bin/env bash
# Fail when secrets or live personal data appear in docs or tests.
# Checks: (1) fixed strings from scripts/sdd/privacy-banned.local.txt (gitignored),
# (2) live-looking JWTs, (3) private keys and common secret shapes.
# Truncated/placeholder samples containing ".example." are allowed.
set -euo pipefail
source "$(dirname "$0")/_lib.sh"
need_rg

set_globs "${PRIVACY_EXCLUDE_GLOBS[@]}" \
  '!**/.git/**' '!**/build/**' '!**/node_modules/**' '!**/.dart_tool/**' \
  '!**/scripts/sdd/**' '!**/privacy-banned.local.txt'
paths=()
for p in "$DOCS_DIR" "$TEST_DIR"; do [[ -e "$ROOT/$p" ]] && paths+=("$ROOT/$p"); done
[[ ${#paths[@]} -eq 0 ]] && { echo "OK: nothing to scan yet."; exit 0; }

failed=0
report() { echo "PRIVACY $1:"; echo "$2"; failed=1; }

banned="$ROOT/scripts/sdd/privacy-banned.local.txt"
if [[ -s "$banned" ]]; then
  while IFS= read -r s; do
    [[ -z "$s" || "$s" == \#* ]] && continue
    hits="$(rg -n -F "${GLOBS[@]}" -e "$s" "${paths[@]}" 2>/dev/null || true)"
    # Don't echo the banned string itself: print file:line only.
    [[ -n "$hits" ]] && report "banned string (entry from privacy-banned.local.txt)" "$(cut -d: -f1,2 <<<"$hits")"
  done < "$banned"
fi

jwt="$(rg -n --pcre2 "${GLOBS[@]}" -e 'eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}' "${paths[@]}" 2>/dev/null | grep -v '\.example\.' || true)"
[[ -n "$jwt" ]] && report "possible live JWT" "$(cut -d: -f1,2 <<<"$jwt")"

secrets="$(rg -n --pcre2 "${GLOBS[@]}" \
  -e '-----BEGIN [A-Z ]*PRIVATE KEY-----' \
  -e 'AKIA[0-9A-Z]{16}' \
  -e 'AIza[0-9A-Za-z_-]{35}' \
  -e '(?i)(client_secret|api[_-]?key|password)\s*[:=]\s*["'"'"'][^"'"'"'\s]{12,}["'"'"']' \
  "${paths[@]}" 2>/dev/null | grep -v '\.example\.' || true)"
[[ -n "$secrets" ]] && report "possible secret" "$(cut -d: -f1,2 <<<"$secrets")"

if [[ "$failed" -eq 1 ]]; then
  echo "---"
  echo "Redact the samples (fictional data only) or move live dumps to $DOCS_DIR/reference/local/ (gitignored)."
  exit 1
fi
echo "OK: docs/test privacy scan clean."
