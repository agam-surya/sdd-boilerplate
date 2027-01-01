---
name: commit
description: When and how the AI may commit, branch, push, and open PRs in {{PROJECT}} — ready criteria, branch naming, Conventional Commit format, PR-only merging. Use before proposing or making any commit, branch, push, or PR.
---

# Git commit — when the AI may commit

Goal: small, reviewable save points per task instead of one huge uncommitted working tree. A local commit is reversible; push/merge are not the AI's call.

**Always ask first.** The AI never commits and never creates a branch on its own. When a change is *ready* (below), propose it — branch, files to stage, commit message — and wait for an explicit yes in that conversation. Approval covers that one commit only. "Put it in the same commit" is not "commit now". Never commit while the user is still testing on a device.

## Branches

- Never commit directly on a protected branch (`PROTECTED_BRANCHES` in `scripts/sdd/sdd.conf`). Work on `feat/<feature>-<short>`, `fix/<feature>-<short>`, `docs/<short>`, `chore/<short>`. One branch per feature slice: its spec docs and implementation travel together, one PR at the slice's end.
- Current branch not protected → propose committing there; don't create a new branch unless asked.
- On a protected branch → propose a branch name; create it from the current HEAD, keeping the working tree, only after the user agrees.
- Before committing: `git fetch`; if `git merge-base --is-ancestor HEAD origin/dev` succeeds, the branch is already merged → propose a new branch from `origin/dev`.

## Ready to commit (Full mode; Hemat commits only when asked)

All must hold:

1. Verify passed (`{{DOCS}}/templates/verify.md`).
2. No **new** failing tests (pre-existing failures are listed in the commit body, not hidden).
3. One task / one logical change; its spec, deviations, contracts, and tests are in the **same** commit.
4. Blind review passed when a trigger fired.
5. Only this change's files staged — by explicit path, never `git add -A` / `git add .` with unrelated edits in the tree.
6. `bash scripts/sdd/docs_privacy_scan.sh` clean when `docs/` or tests are staged; no secrets / tokens / `.env` / keystores / `*.live.json` / `reference/local/**`.

## Not ready (don't propose — say why)

Verify failed or analyze issues · a new failing test · open `Q-nnn` / non-`ready` rule touched or spec/contract conflict · exploratory work the user hasn't accepted · golden baselines would change before the user saw the new render.

## Message — Conventional Commits

```
<type>(<scope>): <what changed, imperative, lowercase, ≤72 chars>

<why / rule IDs covered, e.g. AUTH-R004>
<pre-existing failures, if any>

<attribution line from the session>
```

| Type | When |
|---|---|
| `feat` | new behavior |
| `fix` | bug fix |
| `refactor` | structure, same behavior |
| `test` | tests only |
| `docs` | docs/spec only |
| `chore` | tooling, config, dependencies, AI setup |
| `build` | build system, signing, flavors |
| `style` | formatting only |

`<scope>` = lowercase feature prefix (`auth`, `home`, …) or area (`core`, `ui`, `l10n`, `ai`, `android`, `ios`); omit for repo-wide. Breaking → `feat(auth)!: …` + `BREAKING CHANGE:` line.

## Merging: PR only

The AI **never merges** into a protected or shared branch, not even with approval in chat. Furthest it goes: push the feature branch, then open a PR (`gh pr create`, target usually `dev`) — or hand over the compare URL + PR text. Integration merges (`dev` → `main`) use a merge commit, not rebase/squash (rebase creates duplicate commits and false conflicts next time).

## Never without explicit approval in that conversation

`git commit`, creating a branch, `git push`, merge/rebase into a protected branch, force-push, `git reset --hard`, deleting branches, amending pushed commits.

**Enforced by hook:** `.claude/hooks/block-dangerous-git.sh` hard-blocks `reset --hard`, `clean -f`, `branch -D`, `checkout .`/`checkout -f`/`restore .`, force/mirror/delete push, push to protected branches (also a bare `git push` while on one), merge/rebase while on them, `gh pr merge`, and commits on `COMMIT_BLOCKED_BRANCHES`. Write branch names out in `git push`; a variable can't be checked. The hook doesn't see inside script files or other programs, so keep branch protection on at the git host. When blocked, ask the user to run it in their own terminal; never work around the hook.
