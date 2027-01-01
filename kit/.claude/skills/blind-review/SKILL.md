---
name: blind-review
description: Run the SDD blind review in an isolated subagent with no implementation history ({{DOCS}}/templates/review-prompt.md). Use when a Verify blind trigger fires (≥8 source/test files, remote/client/mapper/DI change, MUST spec change) or for the feature gate before human review.
argument-hint: <feature> [TASK-ID | slice | PR#]
---

# Blind review

Target: `$ARGUMENTS`.

Spawn the `blind-reviewer` subagent (`subagent_type: "blind-reviewer"`). It starts with fresh context, which is the point — **do not** pass your implementation reasoning, intent, or justifications. Give it only:

- feature name + task ID / "slice" / PR number
- how to get the diff (`git diff HEAD`, `git diff main...HEAD`, or `gh pr diff <n>`)
- the spec rule IDs in scope (IDs only)
- relevant contract file names, if any

```
Blind review for feature <feature>, <task/slice>.
Diff: <command>
Rules in scope: <IDs>
Contracts: <files or none>
Follow {{DOCS}}/templates/review-prompt.md and templates/verify.md.
```

When it returns:

- **Blockers** → fix them in the main session, re-run `verify`, then run this skill again (a new blind pass) until it reports pass.
- **Nits** → fix if cheap, else list them in the summary.
- A spec conflict or open `Q-nnn` → stop and ask the user; don't resolve it yourself.

Record the outcome in the `## Verify` block (`Blind review: required (<trigger>) → pass`). The built-in `/code-review` can complement this for general bugs but does not replace it.
