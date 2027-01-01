#!/usr/bin/env bash
# Tests for kit/.claude/hooks/block-dangerous-git.sh. Nothing here runs the tested commands:
# each is only passed to the hook as JSON, inside throwaway repos.
set -uo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
HOOK="$HERE/kit/.claude/hooks/block-dangerous-git.sh"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/sdd-hook.XXXXXX")"; trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
pass=0 fail=0

repo() { # <branch>
  git init -q "$TMP/$1"; cd "$TMP/$1" || exit 1
  git config user.name t; git config user.email t@example.com
  git commit -q --allow-empty -m init; git branch -M main; git branch dev; git branch feat/a
  git remote add origin "$TMP/none"; git update-ref refs/remotes/origin/main HEAD
  git config alias.pf 'push --force'; git config alias.shove '!git push origin main'
  mkdir -p scripts/sdd
  printf 'PROTECTED_BRANCHES="main dev"\nCOMMIT_BLOCKED_BRANCHES="main"\n' > scripts/sdd/sdd.conf
  git checkout -q "$1"
}
check() { # <want exit> <branch> <command>
  local got
  jq -n --arg c "$3" --arg d "$TMP/$2" '{cwd:$d,tool_input:{command:$c}}' |
    CLAUDE_PROJECT_DIR="$TMP/$2" bash "$HOOK" >/dev/null 2>&1; got=$?
  if [[ "$got" == "$1" ]]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL want=%s got=%s [%s] %s\n' "$1" "$got" "$2" "$3"; fi
}
block() { check 2 "$@"; }
allow() { check 0 "$@"; }
(repo main); (repo dev); (repo feat/a)

# --- push to a protected branch
block main   'git push origin main'
block main   'git push'
block main   'git push origin'
block main   'git push -u origin HEAD'
block main   'git push origin @'
block dev    'git push'
block dev    'git push origin HEAD'
block feat/a 'git push origin HEAD:main'
block feat/a 'git push origin feat/a:refs/heads/dev'
block feat/a 'git push origin "main"'
block feat/a 'git push origin feat/a main'
block feat/a 'git push --all origin'
block feat/a 'git push origin refs/heads/*:refs/heads/*'
block feat/a 'git push origin $BRANCH'
block feat/a 'git -C . push origin main'
block feat/a 'git -c push.default=matching push'
block feat/a '/usr/bin/git push origin main'
block feat/a 'cd . && FOO=1 git push origin main'
block feat/a 'git checkout main && git push'
block feat/a 'bash -c "git push origin main"'
block feat/a 'echo "$(git push origin main)"'
block feat/a $'git push \\\n  origin main'
block feat/a 'git shove'
allow feat/a 'git push'
allow feat/a 'git push -u origin feat/a'
allow feat/a 'git push origin HEAD'
allow feat/a 'git push origin feat/main-menu'
allow feat/a 'git push origin v1.0.0'
allow main   'git push origin feat/a'

# --- force, delete, mirror
block feat/a 'git push --force'
block feat/a 'git push -f origin feat/a'
block feat/a 'git push -uf origin feat/a'
block feat/a 'git push -fu origin feat/a'
block feat/a 'git push --force-with-lease=feat/a origin feat/a'
block feat/a 'git push --forc origin feat/a'
block feat/a 'git push origin +feat/a'
block feat/a 'git push origin :feat/a'
block feat/a 'git push origin --delete feat/a'
block feat/a 'git push --mirror'
block feat/a 'git pf'
allow feat/a 'git push -o ci.skip-deploy origin feat/a'

# --- merging
block feat/a 'gh pr merge 1 --merge'
block feat/a 'gh -R o/r pr merge 1'
block feat/a 'gh pr merge --auto --squash'
block feat/a 'gh api -X PUT repos/o/r/pulls/1/merge'
block main   'git merge feat/a'
block dev    'git rebase feat/a'
block feat/a 'git switch dev && git merge feat/a'
allow feat/a 'git merge origin/dev'
allow main   'git merge --abort'
allow feat/a 'gh pr create --title "merge pr" --body "then gh pr merge"'
allow feat/a 'gh pr view 1'

# --- commit
block main   'git commit -m x'
block main   'git add a && git commit -m x'
block main   'git checkout README.md && git commit -m x'
block main   'git checkout -b feat/b; git commit -m x'
block main   'git cherry-pick abc'
block feat/a 'git checkout main && git commit -m x'
allow main   'git checkout -b feat/b && git commit -m x'
allow dev    'git commit -m x'
allow feat/a 'git commit -m "explain git push --force and git reset --hard"'
allow feat/a $'git commit -F - <<\'E\'\nfix: don\'t allow this\n\ngit push origin main\nE'
allow feat/a $'git commit -m "$(cat <<\'EOF\'\nfix: it\'s blocked\ngit push --force\nEOF\n)"'
block feat/a $'git commit -F - <<\'E\'\nmsg\nE\ngit push origin main'
block feat/a $'bash <<\'E\'\ngit push origin main\nE'

# --- losing work
block feat/a 'git reset --hard'
block feat/a 'git reset HEAD~1 --hard'
block feat/a 'git clean -fd'
block feat/a 'git clean --force'
block feat/a 'git branch -D x'
block feat/a 'git branch -d -f x'
block feat/a 'git branch --delete --force x'
block feat/a 'git checkout .'
block feat/a 'git checkout -- .'
block feat/a 'git checkout HEAD -- .'
block feat/a 'git checkout -f dev'
block feat/a 'git restore .'
block feat/a 'git restore --staged --worktree .'
allow feat/a 'git restore --staged .'
allow feat/a 'git restore lib/a.dart'
allow feat/a 'git reset --soft HEAD~1'
allow feat/a 'git clean -n'
allow feat/a 'git branch -d x'

# --- ordinary shell around git
block main   'git push 2>&1 | tail -5'
block main   'git push origin 2>&1'
block main   'git push > /tmp/log'
block main   'if true; then git push; fi'
block main   '(git push)'
block main   'sudo git push'
block main   'command git push'
block main   'true || git push'
block feat/a 'git checkout dev; git push'
block feat/a 'git push origin feat/a && gh pr merge'
block feat/a 'git push origin feat/a & git push -f'
block feat/a $'# comment\ngit push origin main'
block feat/a 'git log "a << b"; git push origin main'
allow feat/a 'git push origin feat/a 2>&1 | tail -5'
allow feat/a 'git push origin feat/a # not main'
allow feat/a $'cat > x.sh <<\'E\'\ngit push origin main\nE'
allow feat/a 'git checkout dev -- lib/a.dart && git push'
allow main   'git fetch origin main && git diff origin/main'
allow main   'git log --format="%h (main)" -- .'
allow main   'git stash push -m main'
allow main   'git worktree add ../x feat/a'
allow feat/a "git commit -m \"$(printf 'x%.0s' $(seq 40000))\""

# --- not git commands
allow main   'echo git push origin main'
allow main   'rg "git push --force" docs'
allow main   'git status && git log --oneline | head'
allow main   'ls .git hooks'

# --- the message names the branch on one line
msg="$(jq -n --arg d "$TMP/main" '{cwd:$d,tool_input:{command:"git push"}}' | CLAUDE_PROJECT_DIR="$TMP/main" bash "$HOOK" 2>&1)"
[[ "$msg" == *"protected branch (main) "* ]] && pass=$((pass + 1)) || { fail=$((fail + 1)); echo "FAIL message: $msg"; }

# --- cannot inspect → refuse git, leave the rest alone
printf 'git push not json' | CLAUDE_PROJECT_DIR="$TMP/main" bash "$HOOK" >/dev/null 2>&1
[[ $? == 2 ]] && pass=$((pass + 1)) || { fail=$((fail + 1)); echo "FAIL unreadable input with git must block"; }

echo "hook: $pass passed, $fail failed"; [[ "$fail" -eq 0 ]]
