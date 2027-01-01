#!/usr/bin/env bash
# Fail when the always-loaded agent context grows past its budget.
# Counts CLAUDE.md + every file it @imports (recursively) + .claude/rules/*.md without
# `paths:` frontmatter (those load in every session). Skills and path-scoped rules
# load on demand and are not counted (skill descriptions are reported separately).
# Usage: bash scripts/sdd/context_budget.sh [--quiet]   Budget: CONTEXT_BUDGET_BYTES in sdd.conf.
set -euo pipefail
source "$(dirname "$0")/_lib.sh"
BUDGET="$CONTEXT_BUDGET_BYTES"
QUIET="${1:-}"
cd "$ROOT"

FILES=()
seen() { local f; for f in "${FILES[@]:-}"; do [[ "$f" == "$1" ]] && return 0; done; return 1; }
collect() {
  local file="$1" imp
  [[ -f "$file" ]] || return 0
  seen "$file" && return 0
  FILES+=("$file")
  while IFS= read -r imp; do collect "${imp#@}"; done < <(grep -oE '^@[^[:space:]]+' "$file" || true)
}

collect CLAUDE.md
for rule in .claude/rules/*.md; do
  [[ -f "$rule" ]] || continue
  head -5 "$rule" | grep -q '^paths:' || collect "$rule"
done

total=0
for f in "${FILES[@]}"; do
  size=$(wc -c < "$f" | tr -d ' ')
  total=$((total + size))
  [[ "$QUIET" == "--quiet" ]] || printf '%7d B  %s\n' "$size" "$f"
done
skills=$( (sed -n 's/^description: //p' .claude/skills/*/SKILL.md 2>/dev/null || true) | wc -c | tr -d ' ')

if (( total > BUDGET )); then
  echo "FAIL context budget: always-loaded ${total} B > ${BUDGET} B (+ skill descriptions ${skills} B)." >&2
  echo "Move procedures into a skill or a path-scoped rule instead of always-loaded text." >&2
  exit 1
fi
[[ "$QUIET" == "--quiet" ]] || echo "OK context budget: always-loaded ${total} B / ${BUDGET} B (+ skill descriptions ${skills} B)."
