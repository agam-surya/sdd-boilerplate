# guardrails.md — long-term quality guardrails (`GR-nn`)

A plan for the future, not a source of behavior. Accepted workflow ideas from a `retro` land here as experiments with a success signal.

Why this exists: almost every quality rule here is an **instruction to the AI**, not a machine check. Instructions get skipped (context summarised, another tool, someone forgets a script). When nobody reads every diff, the only defense that really works is an **automatic fence that rejects code** without anyone remembering it. Prefer mechanism > structure > instruction.

## Backlog

| ID | Guardrail | Effort | Status |
|---|---|---|---|
| GR-01 | Minimal CI on PR: analyze + touched tests + SDD scripts | M | todo |
| GR-02 | Feature import-boundary lint (no feature imports another feature's `data/`) | S | todo |
| GR-03 | Ready for a second developer (onboarding doc, branch protection, CODEOWNERS) | M | todo |
| GR-04 | Process cost per task: one-in-one-out for rules/skills/docs, measure process : product commits | S | accepted |
| GR-05 | Gate scripts fail hard when a dependency is missing | S | done (kit) |
| GR-06 | `main` accepts merge commits only (no rebase/squash on integration merges) | S | todo |

<!-- ### GR-nn — <title>
Experiment: … · Success signal: … · Status: todo | experiment | kept | dropped -->
