#!/usr/bin/env bash
# constitution §5: a raw ErrorDto.message must never reach the UI.
# Fails when presentation / common_ui code reads `<err|error|left|failure…>.message`.
# Map errors through the shared error-text helper instead.
# Exception: `// error-text-ok: <reason>` on the same line (e.g. used only for matching).
set -euo pipefail
source "$(dirname "$0")/_lib.sh"

# Portable ERE (BSD/GNU grep); no ripgrep dependency.
PATTERN='([A-Za-z0-9_]*(err|Err|error|Error|left|failure|Failure)[A-Za-z0-9_]*|(^|[^A-Za-z0-9_.])[a-z])\??\.message([^A-Za-z0-9_]|$)'

[[ -d "$ROOT/$SRC_DIR" ]] || { echo "OK: no $SRC_DIR yet."; exit 0; }
hits="$(grep -rnE --include='*.dart' --exclude='*.g.dart' "$PATTERN" "$ROOT/$SRC_DIR" || true)"

violations="$(printf '%s\n' "$hits" \
  | grep -E '/presentation/|/common_ui/' \
  | grep -vE '^[^:]+:[0-9]+:[[:space:]]*//' \
  | grep -v 'error-text-ok:' || true)"
missing_reason="$(printf '%s\n' "$hits" | grep -E 'error-text-ok:[[:space:]]*$' || true)"

failed=0
[[ -n "$violations" ]] && { echo "RAW ErrorDto.message in presentation:"; echo "$violations"; failed=1; }
[[ -n "$missing_reason" ]] && { echo "error-text-ok exception without reason:"; echo "$missing_reason"; failed=1; }
[[ "$failed" -eq 1 ]] && { echo "---"; echo "Map errors via the shared error-text helper (engineering.md §2)."; exit 1; }
echo "OK: no raw ErrorDto.message in presentation."
