# workflow-signals.md — workflow/SOP signals (looking back) + assumptions (looking forward)

Append-only. Read and written only by the `retro` skill, never per task. Only **Must**-class findings are logged here as symptoms of the way of working. The same layer showing up ≥ 2 times is a **Pattern** worth an idea. Accepted ideas move to `guardrails.md` (`GR-nn`); only the status here changes. No PII, tokens, or names in entries.

## Layers

`missing-sop` · `unclear-sop` · `unenforced-sop` · `late-gate` · `info-flow` · `onboarding` · `slow-loop` · `scale` (definitions: `retro` skill §1)

## Signals

Format: `YYYY-MM-DD · <symptom + evidence> · <layer> · instance fixed: y/n · <logged | raised | accepted GR-nn | declined | done>`

## Assumptions the SOP relies on

Status: `holds` · `early signs` · `broken`. Baseline {{DATE}}: always-loaded agent context = <run `bash scripts/sdd/context_budget.sh`> · 1 commit author · no CI.

| # | Assumption | Breaks when | Early signs | Status |
|---|---|---|---|---|
| A1 | Few developers; the SOP lives in the docs + agent rules | another dev or another AI tool joins | onboarding questions, new author in `git log` | holds |
| A2 | Quality gates are run by the agent, not a machine | someone commits without the agent, or a step is skipped | commit without a Verify trail; red script found later | holds — no CI (GR-01) |
| A3 | The agent reads and follows the always-loaded context | context grows past what an agent applies reliably | `context_budget.sh` near its limit; rules ignored | holds |
| A4 | Spec, decisions, and contracts stay in sync because the agent asks before guessing | the backend changes a contract without telling mobile | spec ↔ contract conflicts found during implementation | holds |

## Declined ideas

Format: `YYYY-MM-DD · <idea> · <reason> · re-raise only if: <what would change the answer>`
