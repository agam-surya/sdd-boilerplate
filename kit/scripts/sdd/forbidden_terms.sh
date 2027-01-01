#!/usr/bin/env bash
# Fail when a forbidden product term (constitution §9, FORBIDDEN_TERMS in sdd.conf)
# appears in docs or source outside the allowed files.
set -euo pipefail
source "$(dirname "$0")/_lib.sh"
need_rg

if [[ ${#FORBIDDEN_TERMS[@]} -eq 0 ]]; then
  echo "OK: no forbidden terms configured (sdd.conf FORBIDDEN_TERMS)."
  exit 0
fi

set_globs "${FORBIDDEN_ALLOW_GLOBS[@]}" '!**/.git/**' '!**/build/**' '!**/node_modules/**' '!**/.dart_tool/**'
paths=()
for p in "$DOCS_DIR" "$SRC_DIR"; do [[ -e "$ROOT/$p" ]] && paths+=("$ROOT/$p"); done

failed=0
for pat in "${FORBIDDEN_TERMS[@]}"; do
  hits="$(rg -n --pcre2 "${GLOBS[@]}" -e "$pat" "${paths[@]}" 2>/dev/null || true)"
  if [[ -n "$hits" ]]; then
    echo "FORBIDDEN /$pat/:"
    echo "$hits"
    failed=1
  fi
done

if [[ "$failed" -eq 1 ]]; then
  echo "---"
  echo "Forbidden terms found. See $DOCS_DIR/constitution.md §9."
  exit 1
fi
echo "OK: no forbidden terms in $DOCS_DIR and $SRC_DIR."
