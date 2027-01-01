#!/usr/bin/env bash
# Report MUST rules with status ready|done in specs that no test names.
# Default: report only (exit 0). --strict: exit 1 when any is missing.
# Always fails (exit 1) on a ready|done rule whose only Source is DRAFT (constitution §8).
# spec-index.js (generated from the specs by the prototype profile) never counts as coverage.
set -euo pipefail
source "$(dirname "$0")/_lib.sh"
need_rg

SPECS="$ROOT/$DOCS_DIR/specs"
TESTS="$ROOT/$TEST_DIR"
STRICT=0
[[ "${1:-}" == "--strict" ]] && STRICT=1

if ! find "$SPECS" -name spec.md 2>/dev/null | grep -q .; then
  echo "No specs yet under $DOCS_DIR/specs — nothing to trace."
  exit 0
fi

missing=0 found=0 skipped=0 draft=0
while IFS= read -r line; do
  id="$(awk -F'|' '{gsub(/^ +| +$|`/,"",$2); print $2}' <<<"$line")"
  pri="$(awk -F'|' '{gsub(/^ +| +$/,"",$3); print $3}' <<<"$line")"
  status="$(awk -F'|' '{gsub(/^ +| +$/,"",$6); print $6}' <<<"$line")"
  source="$(awk -F'|' '{gsub(/^ +| +$|`/,"",$5); print $5}' <<<"$line")"
  [[ "$id" =~ ^[A-Z]+-R[0-9]+$ ]] || continue
  if [[ "$status" =~ ^(ready|done)$ ]] && [[ "$source" =~ DRAFT ]] && ! [[ "$source" =~ USER|D-[0-9]+ ]]; then
    echo "DRAFT-ONLY $id is $status but its Source is only DRAFT — confirm with the user (USER / D-nnn) or set it back to proposed"
    draft=$((draft + 1))
  fi
  [[ "$pri" == "MUST" ]] || continue
  case "$status" in
    ready|done) ;;
    *) skipped=$((skipped + 1)); continue ;;
  esac
  if [[ -d "$TESTS" ]] && rg -l --glob "$TEST_GLOB" --glob '!**/spec-index.js' -F "$id" "$TESTS" >/dev/null 2>&1; then
    found=$((found + 1))
  else
    echo "MISSING test for $id (status=$status)"
    missing=$((missing + 1))
  fi
done < <(rg -N --no-filename '^\| `?[A-Z]+-R[0-9]+`? \|' "$SPECS" --glob '**/spec.md' || true)

echo "---"
echo "Covered: $found  Missing: $missing  Skipped (not ready/done): $skipped  Draft-only ready: $draft"
[[ "$draft" -gt 0 ]] && exit 1
[[ "$STRICT" -eq 1 && "$missing" -gt 0 ]] && exit 1
exit 0
