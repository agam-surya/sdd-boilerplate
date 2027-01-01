---
name: retro
description: Workflow retro — read findings as symptoms of the way of working and raise filtered system-level ideas (Must / Pattern / Foresight). Use only when the user reflects on the workflow/SOP, asks for a retro or pre-mortem, or at a feature gate / milestone. Not for normal tasks.
---

# Retro — improve the system, not the instance

## 0. Stance

The workflow (rules, skills, specs, gates, handoffs, memory) is this project's SOP, and the SOP comes before code and tests. Every concrete problem met while working (a bug, a spec conflict, a doc that lied, rework, an AI mistake, a late catch) is handled twice:

1. **Fix the instance** with the existing rules.
2. **Read it as a symptom**: *why did our way of working allow this, or catch it this late?*

**Blameless**: look for the missing, unclear, or unenforced part of the workflow, not for "be more careful". Every new chat is a new employee on day one, so onboarding (context, rules, docs) is first-class. **R&D mindset**: ideas are small reversible experiments, kept or dropped on evidence.

Two lanes: **looking back** (§1–2, findings → patterns) and **looking forward** (§2b, assumptions and pre-mortem).

## 1. From symptom to workflow root cause

Go up a few "why" steps until you reach a layer:

| Layer | Typical symptom |
|---|---|
| `missing-sop` | nobody defined how X is done, so each chat improvises |
| `unclear-sop` | two docs or rules disagree; spec ↔ contract ↔ code drift |
| `unenforced-sop` | the rule exists but depends on memory or goodwill |
| `late-gate` | caught at Verify, review, or on a device instead of at Specify/Plan |
| `info-flow` | backend ↔ mobile, decision ↔ spec, user intent ↔ agent; context lost between chats |
| `onboarding` | the agent misreads, over-reads, or under-reads the docs; rework |
| `slow-loop` | checks too slow or noisy, so they get skipped |
| `scale` | fine for one dev, breaks with two devs or more backends |

Prefer fixes in this order: **mechanism** (script, hook, CI, template field, type) > **structure** (where a fact lives, which stage checks it) > **instruction** (text rule — the weakest).

## 2. Pattern memory

Append one line to `{{DOCS}}/workflow-signals.md` **only for a Must-class finding** (§3) — in the repo, not machine-local memory, so it reaches another dev and every new chat. Pattern evidence = Must lines + `git log` + `doc-feedback.md`.

## 2b. Looking forward

| Input | Question | Where |
|---|---|---|
| Assumption register | What does the SOP silently rely on, and when does that break? | `workflow-signals.md` §Assumptions |
| Trends | Which numbers drift the wrong way? (always-loaded context size, doc count, diff size per commit, uncommitted age, test duration, `doc_usage.sh`) | baseline in §Assumptions |
| Horizon | What change is visible? (`roadmap.md`, `guardrails.md`, new backends, a second dev, new AI capabilities, store/SDK deadlines) | read, don't copy |
| Pre-mortem | "Six months from now this workflow failed badly. Most likely cause?" | milestone, feature gate, or on request |

Foresight ideas name a concrete assumption/trend/horizon item + a rough time horizon, and propose **cheap insurance now** (effort S, reversible).

## 3. Filter — what reaches the user

| Class | Raise when |
|---|---|
| **Must** | defects can reach `dev`/`main`/prod silently, a gate is broken or skipped unnoticed, work can be lost, or tooling can leak secrets/PII — regardless of effort |
| **Pattern** | the same layer shows up ≥ 2 times, and the fix is high impact AND (effort S OR risk low) |
| **Foresight** | an assumption is close to breaking, a trend crossed its baseline, or a pre-mortem found a likely failure — and cheap insurance exists |
| anything else | fix the instance only; don't log, don't raise |

Dedup first against `guardrails.md`, `todo.md`, `code-quality.md`, `DECISIONS.md`, `.claude/rules`, skills, and §Declined ideas. Re-raise only with materially new evidence.

## 4. When

Only when invoked: the user reflects on the way of working, asks for a retro/pre-mortem, a feature gate, or a milestone. During normal tasks the only duty is the one-line Must note in `CLAUDE.md`. At most 1 Foresight idea per retro; the rest updates the register.

## 5. Format (in the user's language, at the end of the reply)

```markdown
## 💡 Ide (workflow)
- **[Must | Pattern | Foresight]** <system-level improvement, one sentence>.
  Gejala: <concrete finding + evidence (file:line / commit / signal n×)> — Foresight: <assumption/trend/horizon + time>.
  Akar workflow: <layer> — <why the current way allows it / will break>.
  Eksperimen: <small revertible step> · sinyal berhasil: <what changes if right>.
  Dampak H · Effort S · Risiko L · Rumah: GR | rule | skill | hook | script | template.
```

## 6. Lifecycle — the user decides

- **Ya** → record it in `guardrails.md` as an experiment with its success signal; do it as its **own** change; report at a later retro whether the signal moved (keep / adjust / drop).
- **Nanti** → `guardrails.md` with status `todo`.
- **Tidak** → one line in `workflow-signals.md` §Declined ideas (idea, reason, what would change the answer).

Never implement, commit, or edit docs for an idea before the user says yes.

## 7. Ratchet brake — process may shrink, not only grow

- **One in, one out.** An idea that adds a rule, doc, section, template field, skill, or script removes or merges one of the same kind (name it). A mechanism that replaces a text rule counts as the "out" when the text is deleted.
- **One fact, one home.** Link by ID instead of restating. Spec history lives in `git log`.
- **Context budget.** `scripts/sdd/context_budget.sh` fails when always-loaded context exceeds its budget; new always-loaded text must fit, otherwise it goes into a skill or a path-scoped rule.
- **Measure the cost.** At each retro, report process commits (`docs` + `chore`) : product commits (`feat` + `fix`) since the previous retro. Rising ratio = prune before adding.
