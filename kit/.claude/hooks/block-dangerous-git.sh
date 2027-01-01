#!/bin/bash
# PreToolUse(Bash) guard — enforces .claude/skills/commit/SKILL.md mechanically.
# Blocks destructive / never-without-approval git commands. Exit 2 = blocked.
# Branch lists come from scripts/sdd/sdd.conf (PROTECTED_BRANCHES, COMMIT_BLOCKED_BRANCHES).
# Adapted from mattpocock/skills git-guardrails-claude-code (MIT, © 2026 Matt Pocock).

INPUT=$(cat)
COMMAND=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null) || COMMAND="$INPUT"
[ -z "$COMMAND" ] && exit 0

# Only inspect commands that call git.
printf '%s' "$COMMAND" | grep -qE '(^|[^[:alnum:]_-])git[[:space:]]' || exit 0

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"
PROTECTED_BRANCHES="main dev"
COMMIT_BLOCKED_BRANCHES="main"
# shellcheck source=/dev/null
[ -f "$PROJECT_DIR/scripts/sdd/sdd.conf" ] && source "$PROJECT_DIR/scripts/sdd/sdd.conf" >/dev/null 2>&1
PROTECTED_RE=$(printf '%s' "$PROTECTED_BRANCHES" | tr -s ' ' '|')

block() {
  echo "BLOCKED by .claude/hooks/block-dangerous-git.sh: $1. Per .claude/skills/commit/SKILL.md this needs the user's explicit approval — ask the user to run it in their own terminal." >&2
  exit 2
}

# One git invocation per segment (split on ; & |).
SEGMENTS=$(printf '%s' "$COMMAND" | tr ';&|' '\n\n\n')

while IFS= read -r seg; do
  printf '%s' "$seg" | grep -qE '(^|[^[:alnum:]_-])git[[:space:]]' || continue
  s=" $seg "
  echo "$s" | grep -qE 'reset[[:space:]]+(.*[[:space:]])?--hard' && block "git reset --hard"
  echo "$s" | grep -qE 'clean[[:space:]]+(.*[[:space:]])?-[a-zA-Z]*f' && block "git clean -f"
  echo "$s" | grep -qE 'branch[[:space:]]+(.*[[:space:]])?(-D|--delete[[:space:]]+--force|-d[[:space:]]+-f)([[:space:]]|$)' && block "deleting a branch with force"
  echo "$s" | grep -qE '(checkout|restore)[[:space:]]+(--[[:space:]]+)?\.([[:space:]]|$)' && block "discarding all working-tree changes"
  if echo "$s" | grep -qE 'push([[:space:]]|$)'; then
    echo "$s" | grep -qE '[[:space:]](--force|--force-with-lease[^[:space:]]*|-f|--mirror|--delete|-d)([[:space:]]|$)' && block "force/mirror/delete push"
    echo "$s" | grep -qE '[[:space:]]\+[^[:space:]]' && block "force push via +refspec"
    [ -n "$PROTECTED_RE" ] && echo "$s" | grep -qE "[[:space:]:](${PROTECTED_RE})([[:space:]]|\$)" && block "pushing to a protected branch (${PROTECTED_BRANCHES}) — PR only"
  fi
done <<< "$SEGMENTS"

# Branch-aware checks. symbolic-ref also works on a fresh repo before its first commit
# (rev-parse --abbrev-ref returns "HEAD" there, which let a commit on main through).
BRANCH=$(git -C "$PROJECT_DIR" symbolic-ref --short -q HEAD 2>/dev/null || git -C "$PROJECT_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null)
for b in $PROTECTED_BRANCHES; do
  if [ "$BRANCH" = "$b" ]; then
    echo "$COMMAND" | grep -qE '(^|[^[:alnum:]_-])git[[:space:]]+(.*[[:space:]])?(merge|rebase)([[:space:]]|$)' && block "merge/rebase while on $BRANCH (PR only)"
  fi
done
for b in $COMMIT_BLOCKED_BRANCHES; do
  if [ "$BRANCH" = "$b" ]; then
    echo "$COMMAND" | grep -qE '(^|[^[:alnum:]_-])git[[:space:]]+(.*[[:space:]])?commit([[:space:]]|$)' && block "committing directly on $BRANCH"
  fi
done

exit 0
