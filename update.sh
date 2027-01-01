#!/usr/bin/env bash
# Update a project to a newer kit version, or switch its profile, keeping the project's own edits.
#
# Usage:
#   ./update.sh <project-dir> [--check] [options]
#
#   --check              Show what would change; write nothing
#   --to <version>       Target version (default: newest release tag of this kit checkout)
#   --profile <p>        Switch profile (e.g. prototype → flutter); files of the old profile stay
#   --allow-dirty        Also change files that have uncommitted edits (no git undo for those)
#   --name --package --analyze --test --run --src --testdir --test-glob --feature-root
#                        Set an install option; needed only when a guessed value is wrong (kit < 1.2.0)
#
# How: both kit versions are rendered from their release tags with the project's options, then each
# file is merged three ways (installed kit version · project · new kit version).
#   only the kit changed it     → new version
#   only the project changed it → left alone
#   both changed it             → merged; on a conflict the file is left alone and
#                                 <file>.sdd-new holds the merge with conflict markers
# A file listed as `keep=<path>` in .sdd-kit is the project's own version: kit changes to it are only
# reported. To let the kit update it again, merge the kit's text into it and delete the line.
# Project-owned docs (decisions, product, specs, …) are never changed.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
die() { echo "update.sh: $*" >&2; exit 1; }
for t in git perl tar; do command -v "$t" >/dev/null 2>&1 || die "$t not found"; done
[[ $# -ge 1 && "$1" != -* ]] || die "usage: ./update.sh <project-dir> [--check] [--to X.Y.Z] [--profile p]"

TARGET="$1"; shift
CHECK=0 DIRTY_OK=0 TO="" NEW_PROFILE=""
OPTS=(name package analyze test run src testdir test_glob feature_root)
while [[ $# -gt 0 ]]; do
  case "$1" in
    --check) CHECK=1; shift; continue ;;
    --allow-dirty) DIRTY_OK=1; shift; continue ;;
  esac
  [[ $# -ge 2 ]] || die "missing value or unknown option: $1"
  case "$1" in
    --to) TO="${2#v}" ;;
    --profile) NEW_PROFILE="$2" ;;
    --name|--package|--analyze|--test|--run|--src|--testdir|--test-glob|--feature-root)
      o="${1#--}"; printf -v "O_${o//-/_}" '%s' "$2" ;;
    *) die "unknown option: $1" ;;
  esac
  shift 2
done

[[ -d "$TARGET" ]] || die "no such directory: $TARGET"
TARGET="$(cd "$TARGET" && pwd)"
META="$TARGET/.sdd-kit"
[[ -f "$META" ]] || die "$TARGET has no .sdd-kit; install the kit with init.sh first"
meta() { sed -n "s/^$1=//p" "$META" | head -1; }
FROM="$(meta version)"; PROFILE="$(meta profile)"; SLUG="$(meta slug)"
[[ -n "$FROM" && -n "$PROFILE" && -n "$SLUG" ]] || die ".sdd-kit lacks version, profile, or slug"
[[ -n "$NEW_PROFILE" ]] || NEW_PROFILE="$PROFILE"

pending="$(cd "$TARGET" && find . -name '*.sdd-new' -not -path './.git/*' -not -path '*/node_modules/*')"
[[ -z "$pending" ]] || die "finish the previous merge first (merge, then delete):"$'\n'"$pending"

# Versions come from release tags, never from the working tree, so every merge base is reproducible.
git -C "$HERE" rev-parse --git-dir >/dev/null 2>&1 || die "the kit must be a git checkout (release tags are needed)"
[[ -n "$TO" ]] || TO="$(git -C "$HERE" tag -l 'v[0-9]*' | sed 's/^v//' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -t. -k1,1n -k2,2n -k3,3n | tail -1)"
for v in "$FROM" "$TO"; do
  git -C "$HERE" rev-parse -q --verify "refs/tags/v$v^{commit}" >/dev/null || die "no release tag v$v in $HERE (try: git -C '$HERE' fetch --tags)"
done
if [[ "$FROM" == "$TO" && "$PROFILE" == "$NEW_PROFILE" ]]; then echo "Up to date: kit $FROM ($PROFILE)."; exit 0; fi

# --- install options: flag > .sdd-kit > guess from the project's files (kit < 1.2.0) > profile default
conf() { sed -n "s/^$1=\"\([^\"]*\)\".*/\1/p" "$TARGET/scripts/sdd/sdd.conf" 2>/dev/null | head -1; }
guide() { perl -ne "$1" "$TARGET/CLAUDE.md" 2>/dev/null | head -1; }
guess() {
  case "$1" in
    name) guide 'print "$1\n" if /^# (.+) — Claude Code guide/' ;;
    package) guide 'print "$1\n" if /^- Package `([^`]+)`/' ;;
    run) guide '$c = 1, next if /^## Commands/; next unless $c; if (/^```bash/) { $b = 1; next } if ($b) { print; exit }' ;;
    analyze) guide 'print "$1\n" if /^(.+?) <touched paths>\s+#/' ;;
    test) guide 'print "$1\n" if /^(.+?) <touched test files/' ;;
    src) conf SRC_DIR ;;
    testdir) conf TEST_DIR ;;
    test_glob) conf TEST_GLOB ;;
    feature_root) perl -ne 'if (m{`([^`<]+)/<feature>/} || m{^\| `AUTH` \| `([^`]+)/auth/`}) { print "$1\n"; exit }' "$TARGET/docs/$SLUG/architecture.md" 2>/dev/null || true ;;
  esac
}
ARGS=() SWITCH_ARGS=() GUESSED=""
for o in "${OPTS[@]}"; do
  flag="--${o//_/-}"; var="O_$o"; val=""
  if grep -q "^$o=" "$META"; then val="$(meta "$o")"; else
    val="$(guess "$o")"
    [[ -z "$val" || -n "${!var:-}" ]] || GUESSED+="  $o = $val"$'\n'
  fi
  [[ "$PROFILE" == "$NEW_PROFILE" && -n "${!var:-}" ]] && val="${!var}"
  [[ -z "$val" ]] || ARGS+=("$flag" "$val")
  # A new profile brings its own commands and folders; only the identity carries over.
  case "$o" in name|package) [[ -n "${!var:-}" ]] && val="${!var}" ;; *) val="${!var:-}" ;; esac
  [[ -z "$val" ]] || SWITCH_ARGS+=("$flag" "$val")
done
[[ " ${ARGS[*]-} " == *" --name "* ]] || die "can't tell the project name; pass --name \"…\""
[[ "$PROFILE" != "$NEW_PROFILE" ]] || SWITCH_ARGS=("${ARGS[@]}")

WORK="$(mktemp -d "${TMPDIR:-/tmp}/sdd-update.XXXXXX")"; trap 'rm -rf "$WORK"' EXIT
render() { # <version> <out> <profile> <init options…>
  local v="$1" out="$WORK/$2" p="$3"; shift 3
  mkdir -p "$WORK/kit-$v" "$out"
  git -C "$HERE" archive "v$v" | tar -x -C "$WORK/kit-$v"
  bash "$WORK/kit-$v/init.sh" "$out" --slug "$SLUG" --profile "$p" "$@" >"$out.log" 2>&1 ||
    { cat "$out.log" >&2; die "could not render kit $v ($p)"; }
}
render "$FROM" base "$PROFILE" "${ARGS[@]}"
render "$TO" new "$NEW_PROFILE" "${SWITCH_ARGS[@]}"
BASE="$WORK/base" NEW="$WORK/new" OUT="$WORK/out" OURS="$WORK/ours"; mkdir -p "$OUT" "$OURS"

# .gitignore belongs to the project except for the kit's block, so only the block is merged.
block() { [[ -f "$1" ]] && sed -n '/^# >>> sdd-kit/,/^# <<< sdd-kit/p' "$1"; true; }
block "$TARGET/.gitignore" > "$OURS/.gitignore"
for d in "$BASE" "$NEW"; do block "$d/.gitignore" > "$d/.gitignore.block"; mv "$d/.gitignore.block" "$d/.gitignore"; done

kit_owned() {
  case "$1" in
    "docs/$SLUG/"constitution.md|"docs/$SLUG/"engineering.md|"docs/$SLUG/"testing.md|"docs/$SLUG/"README.md) ;;
    "docs/$SLUG/templates/"*|"docs/$SLUG/contracts/README.md"|"docs/$SLUG/reference/local/README.md") ;;
    "docs/$SLUG/"*) return 1 ;;
  esac
}

kept() { grep -qxF "keep=$1" "$META"; }

# --- plan: one line per file, "<action> <path>"
PLAN="$WORK/plan"; : > "$PLAN"
while IFS= read -r f; do
  [[ "$f" != .sdd-kit ]] || continue
  ours="$TARGET/$f"; [[ "$f" != .gitignore ]] || ours="$OURS/.gitignore"
  b="$BASE/$f" n="$NEW/$f"
  if [[ ! -e "$n" ]]; then
    # Gone from the kit. After a profile switch the old profile's files stay.
    [[ -e "$ours" && "$PROFILE" == "$NEW_PROFILE" ]] && kit_owned "$f" && ! kept "$f" || continue
    if cmp -s "$ours" "$b"; then echo "remove $f"; else echo "orphan $f"; fi
  elif [[ ! -e "$ours" ]]; then
    if [[ -e "$b" ]]; then echo "absent $f"; else echo "add $f"; fi
  elif ! kit_owned "$f"; then
    [[ -e "$b" ]] && cmp -s "$b" "$n" || echo "starter $f"
  elif cmp -s "$ours" "$n"; then :
  elif [[ -e "$b" ]] && cmp -s "$b" "$n"; then :
  elif kept "$f"; then echo "kept $f"
  elif [[ -e "$b" ]] && cmp -s "$ours" "$b"; then echo "replace $f"
  else
    mkdir -p "$(dirname "$OUT/$f")"; base="$b"; [[ -e "$b" ]] || base=/dev/null
    rc=0; git merge-file -p -L "this project" -L "kit $FROM" -L "kit $TO" "$ours" "$base" "$n" > "$OUT/$f" 2>/dev/null || rc=$?
    # A textual merge can still break JSON; treat that as a conflict.
    if [[ "$rc" -eq 0 && "$f" == *.json ]]; then perl -MJSON::PP -e 'local $/; decode_json(<>)' "$OUT/$f" >/dev/null 2>&1 || rc=1; fi
    if [[ "$rc" -ne 0 ]]; then echo "conflict $f"; elif cmp -s "$OUT/$f" "$ours"; then :; else echo "merge $f"; fi
  fi
done < <({ (cd "$BASE" && find . -type f); (cd "$NEW" && find . -type f); } | sed 's|^\./||' | sort -u) >> "$PLAN"

of() { sed -n "s/^$1 //p" "$PLAN"; }
show() { local l; l="$(of "$1")"; [[ -z "$l" ]] || { echo; echo "$2"; printf '%s\n' "$l" | sed 's/^/  /'; }; }
label="$FROM → $TO"; [[ "$PROFILE" == "$NEW_PROFILE" ]] || label+=", profile $PROFILE → $NEW_PROFILE"
echo "Kit $label   ($TARGET)"
git -C "$HERE" show "v$TO:CHANGELOG.md" 2>/dev/null |
  awk -v from="## $FROM" -v to="## $TO" '$0 == from { exit } $0 == to { on = 1 } on' | sed 's/^/  /' || true
[[ -z "$GUESSED" ]] || { echo; echo "Guessed install options (override with a flag when wrong):"; printf '%s' "$GUESSED"; }
show add "New files:"
show replace "Updated (the project had not changed them):"
show merge "Merged with the project's edits:"
show conflict "CONFLICT (your file is left alone; merge <file>.sdd-new by hand):"
show kept "Your own version is kept (keep= in .sdd-kit), but the kit changed its version:"
if [[ -n "$(of kept)" ]]; then
  echo; echo "  What the kit changed there:"
  while IFS= read -r f; do diff -u -L "kit $FROM" -L "kit $TO  $f" "$BASE/$f" "$NEW/$f" 2>/dev/null | sed 's/^/    /' || true; done <<<"$(of kept)"
fi
show remove "Removed (no longer in the kit, unchanged here):"
show orphan "No longer in the kit, but changed here, so kept:"
show absent "Deleted in this project, so not restored:"
show starter "Project-owned, not touched; the kit's starter text differs (see the changelog):"
[[ "$CHECK" -eq 0 ]] || { echo; echo "Check only: nothing was written."; exit 0; }

# --- git is the undo: every file about to change must be committed
changed="$( { of replace; of merge; of remove; } )"
if [[ "$DIRTY_OK" -eq 0 ]]; then
  git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1 || die "the project is not a git repo, so there is no undo; --allow-dirty to go on. Nothing was written."
  dirty=""
  while IFS= read -r f; do
    [[ -n "$f" ]] || continue
    s="$(git -C "$TARGET" status --porcelain --ignored -- "$f")"
    [[ -z "$s" ]] || dirty+="  $f"$'\n'
  done <<<"$changed"
  [[ -z "$dirty" ]] || die "uncommitted edits in files to update; commit them first (or --allow-dirty). Nothing was written."$'\n'"$dirty"
fi

put() { mkdir -p "$(dirname "$TARGET/$2")"; if [[ -e "$TARGET/$2" ]]; then cat "$1" > "$TARGET/$2"; else cp -p "$1" "$TARGET/$2"; fi; }
put_ignore() { # replace the kit's block, or append it
  local t="$TARGET/.gitignore"
  if [[ -s "$OURS/.gitignore" ]]; then
    BLOCK="$1" perl -0pi -e 'BEGIN { local $/; open my $f, "<", $ENV{BLOCK} or die; $b = <$f> } s/^# >>> sdd-kit.*?^# <<< sdd-kit[^\n]*\n?/$b/ms' "$t"
  else { echo; cat "$1"; } >> "$t"; fi
}
while read -r action f; do
  from="$NEW/$f"; [[ "$action" != merge ]] || from="$OUT/$f"
  case "$action" in
    add|replace|merge) if [[ "$f" == .gitignore ]]; then put_ignore "$from"; else put "$from" "$f"; fi ;;
    conflict) cp "$OUT/$f" "$TARGET/$f.sdd-new" ;;
    remove) rm "$TARGET/$f" ;;
  esac
done < "$PLAN"
chmod +x "$TARGET"/scripts/sdd/*.sh "$TARGET"/.claude/hooks/*.sh 2>/dev/null || true

# The new render's .sdd-kit holds version, profile, and options; keep the first install date.
installed="$(meta installed)"
sed "s/^installed=.*/installed=${installed:-unknown}/" "$NEW/.sdd-kit" > "$WORK/meta"
keep="$(grep '^keep=' "$META" || true)"
grep -q '^name=' "$WORK/meta" || sed -n '/^name=/,$p' "$META" >> "$WORK/meta"
{
  grep -v '^keep=' "$WORK/meta"; echo "updated=$(date +%Y-%m-%d)"
  # A kept file that now equals the kit's version follows the kit again.
  while IFS= read -r k; do
    [[ -z "$k" ]] || cmp -s "$TARGET/${k#keep=}" "$NEW/${k#keep=}" || echo "$k"
  done <<<"$keep"
} > "$WORK/meta2"
cat "$WORK/meta2" > "$META"

echo
echo "Done. Next:"
n="$(of conflict | grep -c . || true)"
[[ "$n" -eq 0 ]] || echo "  - $n conflict(s): in Claude Code say \"merge every .sdd-new into its file, keep the project's decisions, then delete the copies\"."
echo "  - Review with git diff, follow each \"Action:\" above, then run:"
echo "    bash scripts/sdd/context_budget.sh && bash scripts/sdd/traceability.sh"
echo "  - Commit it as its own change (chore: update sdd-kit to $TO)."
