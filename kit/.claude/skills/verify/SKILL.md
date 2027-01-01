---
name: verify
description: Mandatory post-implementation Verify quality gate for {{PROJECT}} ({{DOCS}}/templates/verify.md) — checklist, SDD scripts, blind-review trigger detection, and the Verify summary. Use after any change to source, tests, or docs before claiming done; pass "gate" for the feature gate before human review.
argument-hint: "[gate] [feature]"
---

# Verify

Source of truth: `{{DOCS}}/templates/verify.md` — read it first; this skill only operationalizes it. Fix failures in place; don't just report them. A doc-only edit may use a short Verify (privacy scan + context budget when relevant).

## 1. Collect the diff

```bash
git status --short
git diff --stat HEAD
git diff HEAD -- {{SRC}} {{TESTDIR}} docs
```

Count touched `{{SRC}}/` + `{{TESTDIR}}/` files (blind trigger ≥ 8). Note any new/replaced remote client, mapper, or DI registration, and any MUST rule status/statement change in `spec.md`.

## 2. Checklist

Walk the checklist table in `templates/verify.md` against the diff (its only home).

## 3. Run gates (scoped — keep it fast)

```bash
{{ANALYZE}} <touched source and test paths>
{{TEST}} <touched test files / feature test folder> [touched contract tests]
bash scripts/sdd/traceability.sh
bash scripts/sdd/forbidden_terms.sh
bash scripts/sdd/docs_privacy_scan.sh     # if docs/fixtures/tests touched
bash scripts/sdd/context_budget.sh        # if CLAUDE.md / constitution / .claude/rules touched
```

**Time budget — do not:**

- run the full test suite (only touched/feature tests + touched contract tests);
- create a clean worktree / stash to prove failures are pre-existing — failures **outside** the touched paths are assumed pre-existing; list them only if you happened to see them;
- run slow/hanging codegen yourself when the stack notes say the user runs it — finish edits, ask once;
- regenerate golden images by default — a golden that fails because of an intentional UI change is replaced by a layout smoke test (constitution §7.4).

A script exiting 2 (missing dependency) is a **failed** gate, not a pass: say so and check manually.

Also check: no tokens / auth headers / coordinates / emails in logs; no hardcoded colors/sizes/strings in widgets.

## 4. Blind review

Any trigger fired → invoke `blind-review <feature> [task]`. The task is not done until it passes.

## 5. Feature gate (`$ARGUMENTS` contains `gate`)

1. All slice tasks `done` with per-task Verify passed.
2. One blind pass over the whole slice diff vs `spec.md` + `deviations.md` (`blind-review <feature> slice`).
3. All scripts above green (`traceability.sh --strict` for the feature when it's ready).
4. Offer a `retro` (feature gate is a checkpoint).

## 6. Output (append to the final summary)

Format in `templates/verify.md` §Output: one line for a normal task; the full `## Verify` block only when a blind trigger fired or for the feature gate.
