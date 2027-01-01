#!/usr/bin/env bash
# Release hygiene: VERSION and CHANGELOG agree, and released files don't change without a new version.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
v="$(cat VERSION)"; rc=0
[[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "FAIL VERSION '$v' is not X.Y.Z"; rc=1; }
top="$(sed -n 's/^## //p' CHANGELOG.md | head -1)"
[[ "$top" == "$v" ]] || { echo "FAIL newest CHANGELOG entry is $top, VERSION is $v"; rc=1; }
if git rev-parse -q --verify "refs/tags/v$v" >/dev/null 2>&1; then
  [[ -z "$(git diff --name-only "v$v" -- kit profiles init.sh; git ls-files -o --exclude-standard kit profiles)" ]] ||
    { echo "FAIL kit files changed since release v$v: add a CHANGELOG entry and raise VERSION"; rc=1; }
fi
[[ "$rc" -ne 0 ]] || echo "version: $v ok"
exit "$rc"
