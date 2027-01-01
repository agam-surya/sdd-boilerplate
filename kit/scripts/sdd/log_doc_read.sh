#!/usr/bin/env bash
# PostToolUse hook (Read): append one line per read of a project doc to
# .claude/doc-usage.log (gitignored). Input = hook JSON on stdin.
# Line: <UTC ISO time>\t<session id>\t<repo-relative path>. Never blocks.
set -euo pipefail
source "$(dirname "$0")/_lib.sh"
input="$(cat)"
file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
session="$(printf '%s' "$input" | jq -r '.session_id // "-"')"
[[ -n "$file" ]] || exit 0

rel="${file#"$ROOT"/}"
case "$rel" in
  "$DOCS_DIR"/*|CLAUDE.md|.claude/rules/*|.claude/skills/*) ;;
  *) exit 0 ;;
esac
printf '%s\t%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$session" "$rel" >> "$ROOT/.claude/doc-usage.log"
