# Verify — post-implementation quality gate

Mandatory after implementation is green, before claiming a task done. Fix failures in place; don't just report them. This file is the **only** home of the checklist; constitution, testing, and the `verify` skill link here.

**Definition of Done (AI task):** analyze clean; ID'd tests in the same task; no fields outside contracts; `deviations.md` when relevant; Verify pass; when blind review is required, not done until it passes.

## Checklist

| Area | Check |
|---|---|
| Spec vs diff | Only `ready` rules in the task's scope; no behavior outside spec/contract |
| Domain terms | New/renamed types, tests, i18n keys, and UI copy use `GLOSSARY.md` terms, not their `_Avoid_` words; a new domain concept → `domain-modeling` first |
| Dead / leftover | What this task made dead (follow the chain) is deleted in the same task, docs included; codegen needed → ask the user now |
| Architecture | Files, dependencies, and names follow the chosen architecture (`engineering.md` §1–1c); no layer or abstraction beyond it. No new remote microfiles; extend the backend client + path catalog; no silent remote→fake (`engineering.md`) |
| Tests vs scenarios | Every touched `.Sn` has an ID'd test **in this task**, including edge/error cases from the spec |
| Data pages | Touched data pages have pull to refresh, pagination (when paged), `initial`/`loading`/`success`/`failure`, loading + error/retry (`engineering.md` §1d) |
| Gates | Analyze clean on touched paths; relevant SDD scripts green (`testing.md` §4) |
| Docs sync | Spec rule rows + scenarios / tasks / roadmap / contracts in the same change when behavior changed; `deviations.md` updated or created; no duplicated facts (no history/stamps/prompts) |

## Blind review (separate agent)

Required when **any** trigger fires:

- ≥ 8 source/test files touched, or
- a remote / client / mapper / DI registration is new or replaced, or
- MUST spec behavior changed (status or statement in `spec.md`)

Run it with the `blind-review` skill (fresh agent, `templates/review-prompt.md`). The task is not done until it passes.

## Feature gate (before human review)

Local, not CI. Before asking for human review of a slice/milestone:

1. Every slice task `done` with its Verify passed.
2. One blind pass over the slice diff vs `spec.md` + `deviations.md`.
3. Local scripts green: analyze on touched paths, `traceability.sh` (`--strict` for the feature when ready), `forbidden_terms.sh`, `docs_privacy_scan.sh`.

## Output in the final summary

Normal task (no blind trigger, not a feature gate) — one line:

```markdown
**Verify:** pass · analyze ✓ · tests n/n ✓ (<ID.Sn>…) · docs: <file> | — · gap: <ID> | —
```

Full block only when a blind trigger fired or for the feature gate:

```markdown
## Verify
- Checklist: pass | fail→fixed
- Dead/leftover: none | removed …
- Scenarios: <ID.Sn> covered; gap …
- Docs sync: …; deviations …
- Blind review: not required | required (<trigger>) → pass
- Feature gate: n/a | pending | pass
```
