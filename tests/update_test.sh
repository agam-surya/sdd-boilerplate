#!/usr/bin/env bash
# Tests for init.sh + update.sh, using a throwaway kit repo with two made-up releases.
set -uo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/sdd-upd.XXXXXX")"; trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
pass=0 fail=0
ok() { # <what> <command…>
  local w="$1"; shift
  if "$@" >/dev/null 2>&1; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL $w"; fi
}
no() { local w="$1"; shift; if "$@" >/dev/null 2>&1; then fail=$((fail + 1)); echo "FAIL $w"; else pass=$((pass + 1)); fi; }
has() { grep -qF -- "$2" "$1"; }
commit() { git -C "$1" add -A && git -C "$1" commit -qm x; }

# --- kit repo: 7.0.0, then 7.1.0
K="$TMP/kit"; mkdir -p "$K"; cp -R "$HERE/kit" "$HERE/profiles" "$HERE/init.sh" "$HERE/update.sh" "$K/"
git init -q "$K"; D="$K/kit/docs/_project_"
echo 7.0.0 > "$K/VERSION"; printf '# Changelog\n\n## 7.0.0\n\n- old\n' > "$K/CHANGELOG.md"
echo gone > "$K/kit/scripts/sdd/gone.sh"; echo gone > "$K/kit/scripts/sdd/gone2.sh"
commit "$K"; git -C "$K" tag v7.0.0
echo 7.1.0 > "$K/VERSION"; printf '# Changelog\n\n## 7.1.0\n\n- news\n\n## 7.0.0\n\n- old\n' > "$K/CHANGELOG.md"
rm "$K/kit/scripts/sdd/gone.sh" "$K/kit/scripts/sdd/gone2.sh"
echo '# kit 7.1' >> "$K/kit/scripts/sdd/_lib.sh"
echo 'kit line 7.1' >> "$D/constitution.md"
perl -pi -e 's/^# testing\.md.*/# testing.md — kit title 7.1/' "$D/testing.md"
echo 'starter 7.1' >> "$D/DECISIONS.md"
echo new > "$D/brand-new.md"; echo '#!/bin/bash' > "$K/kit/scripts/sdd/brand_new.sh"
perl -pi -e 's/^\.env$/.env\n.env71/' "$K/kit/gitignore.sdd"
perl -pi -e 's/"timeout": 5/"timeout": 7/' "$K/kit/.claude/settings.json"
echo 'flutter 7.1' >> "$K/profiles/flutter/files/.claude/rules/di.md"
commit "$K"; git -C "$K" tag v7.1.0
git -C "$K" tag v7.1.0-rc1 v7.0.0   # not a release: must be ignored

project() { # <name> <profile> [init options…]
  local p="$TMP/$1" prof="$2"; shift 2; mkdir -p "$p"; git init -q "$p"; echo 'own-ignore' > "$p/.gitignore"
  rm -rf "$TMP/k70"; mkdir "$TMP/k70"; git -C "$K" archive v7.0.0 | tar -x -C "$TMP/k70"
  bash "$TMP/k70/init.sh" "$p" --name "My & App / x" --slug app --profile "$prof" "$@" >/dev/null 2>&1; commit "$p"
}

# --- a project with its own edits
project a generic --analyze 'npm run lint' --test 'npx jest' --run 'npm start' --src app --testdir spec --test-glob '*.test.ts'
A="$TMP/a"; X="$A/docs/app"
ok "options stored" has "$A/.sdd-kit" 'analyze=npm run lint'
ok "name stored" has "$A/.sdd-kit" 'name=My & App / x'
no "init refuses an installed project" bash "$K/init.sh" "$A" --name x
perl -pi -e 's/^# constitution.md.*/# constitution.md — my title/' "$X/constitution.md"
perl -pi -e 's/^# testing\.md.*/# testing.md — my own title/' "$X/testing.md"
echo 'my decision' >> "$X/DECISIONS.md"; echo 'mine' >> "$A/scripts/sdd/gone2.sh"
rm "$A/.claude/skills/handoff/SKILL.md"
perl -pi -e 's/"Bash\(git log:\*\)",/"Bash(git log:*)",\n      "Bash(mine:*)",/' "$A/.claude/settings.json"
commit "$A"

bash "$K/update.sh" "$A" --check > "$TMP/check.txt" 2>&1
ok "check exits 0 and shows the changelog" has "$TMP/check.txt" '- news'
no "check hides old changelog entries" has "$TMP/check.txt" '- old'
ok "check writes nothing" test -z "$(git -C "$A" status --porcelain)"

perl -pi -e 's/^# Shared helpers.*/# dirty/' "$A/scripts/sdd/_lib.sh"
no "refuses uncommitted edits in files to update" bash "$K/update.sh" "$A"
ok "refusal writes nothing" has "$A/.sdd-kit" 'version=7.0.0'
git -C "$A" checkout -q -- scripts/sdd/_lib.sh
echo draft > "$X/DRAFT.md"   # unrelated uncommitted work is fine

ok "update runs" bash "$K/update.sh" "$A"
ok "untouched file updated" has "$A/scripts/sdd/_lib.sh" '# kit 7.1'
ok "merged: kit's change" has "$X/constitution.md" 'kit line 7.1'
ok "merged: project's change" has "$X/constitution.md" 'my title'
ok "conflict keeps the project's file" has "$X/testing.md" 'my own title'
no "conflict leaves no markers in it" has "$X/testing.md" '<<<<<<<'
ok "conflict copy has both" has "$X/testing.md.sdd-new" 'kit title 7.1'
ok "project doc untouched" has "$X/DECISIONS.md" 'my decision'
no "project doc gets no starter text" has "$X/DECISIONS.md" 'starter 7.1'
ok "new file added" test -f "$X/brand-new.md"
ok "new script executable" test -x "$A/scripts/sdd/brand_new.sh"
ok "hook still executable" test -x "$A/.claude/hooks/block-dangerous-git.sh"
no "removed file deleted" test -e "$A/scripts/sdd/gone.sh"
ok "removed but edited file kept" has "$A/scripts/sdd/gone2.sh" mine
no "file the project deleted stays deleted" test -e "$A/.claude/skills/handoff/SKILL.md"
ok "settings merged" bash -c "jq -e '.permissions.allow | index(\"Bash(mine:*)\")' '$A/.claude/settings.json' && grep -q '\"timeout\": 7' '$A/.claude/settings.json'"
ok "gitignore block updated" has "$A/.gitignore" '.env71'
ok "own gitignore lines kept" has "$A/.gitignore" 'own-ignore'
ok "one gitignore block" test "$(grep -c '>>> sdd-kit' "$A/.gitignore")" = 1
ok "project options still used" has "$A/CLAUDE.md" 'npm run lint <touched paths>'
ok "version recorded" has "$A/.sdd-kit" 'version=7.1.0'
ok "options recorded" has "$A/.sdd-kit" 'test_glob=*.test.ts'
ok "unrelated work kept" has "$X/DRAFT.md" draft
bash "$K/update.sh" "$A" > "$TMP/again.txt" 2>&1
ok "refuses while a conflict is pending" has "$TMP/again.txt" 'finish the previous merge'
rm "$X/testing.md.sdd-new"; commit "$A"
bash "$K/update.sh" "$A" > "$TMP/again.txt" 2>&1
ok "then up to date" has "$TMP/again.txt" 'Up to date'

# --- .sdd-kit from before 1.2.0 has no options: they are guessed from the project
project b generic --analyze 'ruff check' --test pytest --run 'python -m b' --src src --testdir tests --test-glob 'test_*.py' --feature-root src/b
B="$TMP/b"; perl -ni -e 'print if /^(version|profile|slug|installed)=/' "$B/.sdd-kit"; commit "$B"
ok "old install updates" bash "$K/update.sh" "$B"
for o in 'analyze=ruff check' 'test=pytest' 'run=python -m b' 'testdir=tests' 'test_glob=test_*.py' 'feature_root=src/b' 'name=My & App / x'; do ok "guessed $o" has "$B/.sdd-kit" "$o"; done
ok "old install: no conflicts" test -z "$(find "$B" -name '*.sdd-new')"
ok "old install: commands kept" has "$B/CLAUDE.md" 'ruff check <touched paths>'

# --- profile switch
project c prototype; C="$TMP/c"
perl -pi -e 's/<one-line product summary>/a shop app/' "$C/CLAUDE.md"; echo 'D-009 mine' >> "$C/docs/app/DECISIONS.md"; commit "$C"
ok "switch runs" bash "$K/update.sh" "$C" --profile flutter
ok "switch: new profile's rules" has "$C/.claude/rules/di.md" 'flutter 7.1'
ok "switch: new commands" has "$C/CLAUDE.md" 'dart analyze'
ok "switch: project summary kept" has "$C/CLAUDE.md" 'a shop app'
ok "switch: new source dir" has "$C/scripts/sdd/sdd.conf" 'SRC_DIR="lib"'
ok "switch: old profile's skill stays" test -f "$C/.claude/skills/prototype/SKILL.md"
ok "switch: decisions kept" has "$C/docs/app/DECISIONS.md" 'D-009 mine'
ok "switch: profile recorded" has "$C/.sdd-kit" 'profile=flutter'

# --- a project that had its own workflow files before the kit
E="$TMP/e"; mkdir -p "$E/docs/app" "$E/scripts/sdd"; git init -q "$E"
echo 'konstitusi kami' > "$E/docs/app/constitution.md"; echo 'panduan kami' > "$E/CLAUDE.md"; echo 'keputusan' > "$E/docs/app/DECISIONS.md"
cp "$TMP/k70/kit/scripts/sdd/_lib.sh" "$E/scripts/sdd/"
bash "$TMP/k70/init.sh" "$E" --name E --slug app >/dev/null 2>&1; commit "$E"
ok "adopt: own files stay" has "$E/docs/app/constitution.md" 'konstitusi kami'
ok "adopt: differing kit file is kept" has "$E/.sdd-kit" 'keep=docs/app/constitution.md'
no "adopt: identical file is not kept" has "$E/.sdd-kit" 'keep=scripts/sdd/_lib.sh'
no "adopt: project doc needs no keep" has "$E/.sdd-kit" 'keep=docs/app/DECISIONS.md'
bash "$K/update.sh" "$E" > "$TMP/e.txt" 2>&1
ok "adopt: update runs" has "$E/.sdd-kit" 'version=7.1.0'
ok "adopt: kept file untouched" test "$(cat "$E/docs/app/constitution.md")" = 'konstitusi kami'
ok "adopt: kit change is shown" has "$TMP/e.txt" '+kit line 7.1'
ok "adopt: no conflict copies" test -z "$(find "$E" -name '*.sdd-new')"
ok "adopt: other files updated" has "$E/scripts/sdd/_lib.sh" '# kit 7.1'
ok "adopt: keep survives the update" has "$E/.sdd-kit" 'keep=docs/app/constitution.md'

# --- errors
project d generic; sed -i.bak 's/^version=.*/version=6.6.6/' "$TMP/d/.sdd-kit"
bash "$K/update.sh" "$TMP/d" > "$TMP/d.txt" 2>&1
ok "unknown installed version is explained" has "$TMP/d.txt" 'no release tag v6.6.6'
no "unknown option fails" bash "$K/update.sh" "$A" --nope 1

echo "update: $pass passed, $fail failed"; [[ "$fail" -eq 0 ]]
