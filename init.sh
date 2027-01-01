#!/usr/bin/env bash
# Install the SDD workflow kit into a project.
#
# Usage:
#   ./init.sh <target-dir> --name "My App" [options]
#
# Options:
#   --name <text>        Project display name (required)
#   --slug <slug>        Docs folder name: docs/<slug> (default: name, lowercase, dashes)
#   --package <name>     Code package name (default: slug with underscores) — Flutter: pubspec `name`
#   --profile <p>        generic (default) | flutter | prototype (Design phase: HTML prototype as a Claude artifact)
#   --analyze <cmd>      Override analyze command      (e.g. "npm run lint")
#   --test <cmd>         Override scoped test command  (e.g. "npx jest")
#   --run <cmd>          Override run command
#   --src <dir> --testdir <dir> --test-glob <glob> --feature-root <dir>
#   --force              Overwrite files that already exist in the target
#   --dry-run            Show what would be written; change nothing
#
# In a project that already has some of these files, yours stay. The ones that differ are listed as
# `keep=` in .sdd-kit: update.sh then reports kit changes to them instead of merging.
# A project that already has the kit is updated, or switched to another profile, with update.sh.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
KIT_VERSION="$(cat "$HERE/VERSION" 2>/dev/null || echo dev)"
# update.sh needs the release tag as merge base, so an install should match it.
if [[ -e "$HERE/.git" ]] && ! git -C "$HERE" diff --quiet "v$KIT_VERSION" -- kit profiles init.sh 2>/dev/null; then
  echo "WARNING: this kit checkout differs from release v$KIT_VERSION; a later update.sh may show extra merges." >&2
fi

die() { echo "init.sh: $*" >&2; exit 1; }
[[ $# -ge 1 ]] || die "usage: ./init.sh <target-dir> --name \"My App\" [--profile generic|flutter|prototype] (see header)"

TARGET="$1"; shift
NAME="" SLUG="" PACKAGE="" PROFILE="generic" FORCE=0 DRY=0
O_ANALYZE="" O_TEST="" O_RUN="" O_SRC="" O_TESTDIR="" O_TEST_GLOB="" O_FEATURE_ROOT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) NAME="$2"; shift 2 ;;
    --slug) SLUG="$2"; shift 2 ;;
    --package) PACKAGE="$2"; shift 2 ;;
    --profile) PROFILE="$2"; shift 2 ;;
    --analyze) O_ANALYZE="$2"; shift 2 ;;
    --test) O_TEST="$2"; shift 2 ;;
    --run) O_RUN="$2"; shift 2 ;;
    --src) O_SRC="$2"; shift 2 ;;
    --testdir) O_TESTDIR="$2"; shift 2 ;;
    --test-glob) O_TEST_GLOB="$2"; shift 2 ;;
    --feature-root) O_FEATURE_ROOT="$2"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY=1; shift ;;
    *) die "unknown option: $1" ;;
  esac
done
[[ -n "$NAME" ]] || die "--name is required"
[[ -d "$HERE/profiles/$PROFILE" ]] || die "unknown profile '$PROFILE' (have: $(ls "$HERE/profiles" | tr '\n' ' '))"
[[ -d "$TARGET" ]] || die "target '$TARGET' does not exist (create the project first, e.g. flutter create; for --profile prototype: mkdir + git init)"
TARGET="$(cd "$TARGET" && pwd)"
[[ ! -f "$TARGET/.sdd-kit" || "$FORCE" -eq 1 ]] || die "the kit is already installed there; use: $HERE/update.sh '$TARGET' [--check] [--profile <p>]"

[[ -n "$SLUG" ]] || SLUG="$(printf '%s' "$NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"
[[ "$SLUG" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "invalid slug '$SLUG'"
[[ -n "$PACKAGE" ]] || PACKAGE="${SLUG//-/_}"

# shellcheck source=/dev/null
source "$HERE/profiles/$PROFILE/profile.conf"
export S_PROJECT="$NAME"
export S_DOCS="docs/$SLUG"
export S_PACKAGE="$PACKAGE"
export S_ANALYZE="${O_ANALYZE:-$P_ANALYZE}"
export S_TEST="${O_TEST:-$P_TEST}"
export S_RUN="${O_RUN:-$P_RUN}"
export S_SRC="${O_SRC:-$P_SRC}"
export S_TESTDIR="${O_TESTDIR:-$P_TESTDIR}"
export S_TEST_GLOB="${O_TEST_GLOB:-$P_TEST_GLOB}"
export S_FEATURE_ROOT="${O_FEATURE_ROOT:-$P_FEATURE_ROOT}"
export S_DATE="$(date +%Y-%m-%d)"

# 1. Stage: kit + profile overlay, docs/_project_ → docs/<slug>.
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/sdd-kit.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
cp -R "$HERE/kit/." "$STAGE/"
[[ -d "$HERE/profiles/$PROFILE/files" ]] && cp -R "$HERE/profiles/$PROFILE/files/." "$STAGE/"
mv "$STAGE/docs/_project_" "$STAGE/docs/$SLUG"

# 2. Stack notes into CLAUDE.md at the marker.
STACK="$HERE/profiles/$PROFILE/CLAUDE.stack.md"
if [[ -f "$STACK" ]]; then
  STACK_FILE="$STACK" perl -0pi -e 'BEGIN { local $/; open my $f, "<", $ENV{STACK_FILE} or die; $s = <$f>; } s/<!-- stack-notes -->\n/$s/' \
    "$STAGE/CLAUDE.md"
else
  perl -0pi -e 's/<!-- stack-notes -->\n\n//' "$STAGE/CLAUDE.md"
fi

# 3. Placeholders (perl reads values from env: no escaping issues with / & |).
while IFS= read -r -d '' f; do
  perl -pi -e '
    s/\{\{PROJECT\}\}/$ENV{S_PROJECT}/g;   s/\{\{DOCS\}\}/$ENV{S_DOCS}/g;
    s/\{\{PACKAGE\}\}/$ENV{S_PACKAGE}/g;   s/\{\{ANALYZE\}\}/$ENV{S_ANALYZE}/g;
    s/\{\{TEST\}\}/$ENV{S_TEST}/g;         s/\{\{RUN\}\}/$ENV{S_RUN}/g;
    s/\{\{SRC\}\}/$ENV{S_SRC}/g;           s/\{\{TESTDIR\}\}/$ENV{S_TESTDIR}/g;
    s/\{\{TEST_GLOB\}\}/$ENV{S_TEST_GLOB}/g;
    s/\{\{FEATURE_ROOT\}\}/$ENV{S_FEATURE_ROOT}/g; s/\{\{DATE\}\}/$ENV{S_DATE}/g;
  ' "$f"
done < <(find "$STAGE" -type f \( -name '*.md' -o -name '*.sh' -o -name '*.json' -o -name '*.conf' -o -name '*.sdd' \) -print0)

left="$(grep -rnoE '\{\{[A-Z_]+\}\}' "$STAGE" || true)"
[[ -n "$left" ]] && { echo "WARNING: unreplaced placeholders:"; echo "${left//$STAGE\//}"; }

# Path-scoped rules use the source dir in their globs.
if [[ "$S_SRC" != "lib" ]]; then
  find "$STAGE/.claude/rules" -name '*.md' -exec perl -pi -e 's#"lib/\*\*#"$ENV{S_SRC}/**#g' {} + 2>/dev/null || true
fi

GITIGNORE_BLOCK="$STAGE/gitignore.sdd"
GITIGNORE_TMP="$(mktemp "${TMPDIR:-/tmp}/sdd-gitignore.XXXXXX")"
mv "$GITIGNORE_BLOCK" "$GITIGNORE_TMP"

# 4. Copy into the target.
written=0 skipped=0
SKIPPED_LIST="" KEEP_LIST=""
while IFS= read -r -d '' src; do
  rel="${src#"$STAGE"/}"
  dst="$TARGET/$rel"
  if [[ -e "$dst" && "$FORCE" -eq 0 ]]; then
    case "$rel" in
      .gitignore) ;;
      "docs/$SLUG/"constitution.md|"docs/$SLUG/"engineering.md|"docs/$SLUG/"testing.md|"docs/$SLUG/"README.md) cmp -s "$src" "$dst" || KEEP_LIST+="keep=$rel"$'\n' ;;
      "docs/$SLUG/templates/"*|"docs/$SLUG/contracts/README.md"|"docs/$SLUG/reference/local/README.md") cmp -s "$src" "$dst" || KEEP_LIST+="keep=$rel"$'\n' ;;
      "docs/$SLUG/"*) ;;
      *) cmp -s "$src" "$dst" || KEEP_LIST+="keep=$rel"$'\n' ;;
    esac
    skipped=$((skipped + 1)); SKIPPED_LIST+="  $rel"$'\n'; continue
  fi
  if [[ "$DRY" -eq 1 ]]; then
    echo "would write $rel"
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
  fi
  written=$((written + 1))
done < <(find "$STAGE" -type f -print0)

if [[ "$DRY" -eq 0 ]]; then
  chmod +x "$TARGET"/scripts/sdd/*.sh "$TARGET"/.claude/hooks/*.sh "$TARGET"/.claude/skills/diagnosing-bugs/scripts/*.sh 2>/dev/null || true
  touch "$TARGET/.gitignore"
  if ! grep -q '^# >>> sdd-kit' "$TARGET/.gitignore"; then
    { echo; cat "$GITIGNORE_TMP"; } >> "$TARGET/.gitignore"
    echo "appended sdd-kit block to .gitignore"
  fi
  {
    printf 'version=%s\nprofile=%s\nslug=%s\ninstalled=%s\n' "$KIT_VERSION" "$PROFILE" "$SLUG" "$S_DATE"
    # update.sh renders the kit again with these.
    printf 'name=%s\npackage=%s\nanalyze=%s\ntest=%s\nrun=%s\n' "$NAME" "$PACKAGE" "$S_ANALYZE" "$S_TEST" "$S_RUN"
    printf 'src=%s\ntestdir=%s\ntest_glob=%s\nfeature_root=%s\n' "$S_SRC" "$S_TESTDIR" "$S_TEST_GLOB" "$S_FEATURE_ROOT"
    printf '%s' "$KEEP_LIST" | sort
  } > "$TARGET/.sdd-kit"
fi
rm -f "$GITIGNORE_TMP"

echo "---"
echo "sdd-kit $KIT_VERSION ($PROFILE) → $TARGET"
echo "written: $written  skipped (already exist): $skipped"
[[ -n "$SKIPPED_LIST" ]] && { echo "your files, left as they are (kit files that differ are keep= in .sdd-kit):"; printf '%s' "$SKIPPED_LIST"; }
cat <<EOF

Next steps:
  1. Fill the product summary at the top of CLAUDE.md and $S_DOCS/product.md.
  2. Check scripts/sdd/sdd.conf (branches, forbidden terms) and .claude/settings.json (commands).
  3. Install the gate dependencies: ripgrep (rg) and jq.
  4. Run: bash scripts/sdd/context_budget.sh && bash scripts/sdd/traceability.sh
  5. Open Claude Code and say: "mulai fitur <name>" (new-feature) or "grill <topic>".
  6. Before the first app code (not for a prototype): "pilih arsitektur" (choose-architecture).
EOF
