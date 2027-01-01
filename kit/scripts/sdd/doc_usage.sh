#!/usr/bin/env bash
# How often AI agents read each project doc (from the Read hook log) and which docs
# nobody read in the window. Usage: bash scripts/sdd/doc_usage.sh [days]  (default 30)
# Pair with $DOCS_DIR/doc-feedback.md (docs found wrong vs code).
set -euo pipefail
source "$(dirname "$0")/_lib.sh"
log="$ROOT/.claude/doc-usage.log"
days="${1:-30}"

if [[ ! -s "$log" ]]; then
  echo "No data yet: $log is empty (the Read hook in .claude/settings.json fills it)."
  exit 0
fi
since="$(date -u -v-"${days}"d +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d "-${days} days" +%Y-%m-%dT%H:%M:%SZ)"

echo "== Reads per doc, last ${days} days (reads · sessions) =="
awk -F'\t' -v since="$since" '$1 >= since { n[$3]++; k=$3 SUBSEP $2; if (!(k in s)) { s[k]=1; m[$3]++ } }
  END { for (f in n) printf "%5d %4d  %s\n", n[f], m[f], f }' "$log" | sort -rn

echo
echo "== Docs not read in the last ${days} days =="
read_list="$(awk -F'\t' -v since="$since" '$1 >= since { print $3 }' "$log" | sort -u)"
(cd "$ROOT" && find "$DOCS_DIR" -name '*.md' -not -path '*/design/*' | sort) |
  while read -r doc; do
    printf '%s\n' "$read_list" | grep -qxF "$doc" || echo "  $doc"
  done
echo
echo "Unread ≠ useless (contracts are used through fixture tests). Check doc-feedback.md for docs that were wrong."
