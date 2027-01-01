---
name: choose-architecture
description: Choose the architecture that fits what {{PROJECT}} actually builds, record it as a D-nnn, and apply its structure and best practices to engineering.md, architecture.md, and the path-scoped rules. Use before the first implementation task, when the "Application architecture" decision is still proposed, when the user asks which architecture or folder structure to use, or when the current one no longer fits. Not for designing one feature (that is plan.md).
argument-hint: "[product or component to decide for]"
---

# Choose the architecture

Requirements pick the architecture; habit doesn't. Start with the simplest one that handles the known problems: adding structure later is cheaper than removing it.

## 1. Collect the facts

Read before asking: `{{DOCS}}/product.md`, `DECISIONS.md`, `roadmap.md`, `specs/*/spec.md` (how many rules are calculations or state transitions, how many are plain CRUD), the manifest (`pubspec.yaml`, `package.json`, `go.mod`, …), and existing code.

| Fact | Why it matters |
|---|---|
| Kind: client app, web frontend, backend/API, fullstack, CLI/job/data | narrows the candidates |
| Rule complexity: CRUD · some rules · many interacting rules | decides whether a domain layer pays for itself |
| Integrations: how many, how likely to be swapped | decides whether ports/adapters pay |
| Teams that must deploy independently; parts with very different load | the only good reasons for distribution |
| Lifetime: throwaway, MVP, long-lived | how much structure to buy now |
| Framework conventions | don't fight them without a reason |

Ask only what is missing **and** would change the result (`grilling` §1 filter), usually 0–3 questions, each with a recommendation.

Existing code with a consistent structure: that structure is the default. Changing it is a migration and needs a concrete problem.

## 2. Pick on two axes

**A. Code structure** — one per app or deployable:

| What is being built | Start with | Reference (`references/`) |
|---|---|---|
| Client app (mobile/desktop), mostly display and forms over an API | MVVM | `mvvm.md` |
| Client app with complex, offline, or widely reused business rules | Clean Architecture | `clean.md` |
| Web frontend (React, Vue, Svelte, Next, …) | Feature-based components | `feature-components.md` |
| Backend, small, mostly CRUD | Simple layered | `layered.md` |
| Backend with many distinct operations that change separately | Vertical slice | `vertical-slice.md` |
| Backend or library with a rich rule core and several or swappable integrations | Hexagonal | `hexagonal.md` |
| CLI, script, scheduled job, ETL, data processing | Pipeline | `pipeline.md` |

**B. System shape** — backends only; default is one plain deployable:

| Signal | Shape | Reference (`references/`) |
|---|---|---|
| One small domain | single app, no extra reference | — |
| Several business areas, one deployable is enough | Modular monolith | `modular-monolith.md` |
| Independent deploys by several teams **and** stable boundaries **and** operations maturity — all three | Microservices | `microservices.md` |
| Work that must happen later, be retried, or fan out | add Event-driven to any shape, for those flows only | `event-driven.md` |

Fullstack or monorepo: decide per app. Nothing fits (game, embedded, ML, plugin): use the framework's official structure, say so, and write the same sections as `references/` has.

## 3. Challenge the pick

1. Which **known** problem does each layer or split solve? No answer → drop it.
2. What is the next simpler option, and what exactly breaks with it? Nothing → take the simpler one.
3. Can it be added later at low cost? Yes → defer it, and write down the trigger.

Read the reference of the pick and of the runner-up only.

## 4. Propose, then wait

```markdown
**Recommendation:** <A> [+ <B>] — <one sentence tied to the facts>
Facts: <kind · rules · integrations · team · lifetime>; assumed: <…>
Runner-up: <X> — not now because <…>
Cost accepted: <…>
Revisit when: <observable trigger>
```

The user decides. Write nothing before they agree.

## 5. Record

In `DECISIONS.md`, fill in the "Application architecture" entry (the installed `D-003`; none there → next free ID): status `accepted`, the choice, reason, cost, revisit trigger. Replacing an accepted choice → new `D-nnn`, old one `superseded`. No separate ADR files (constitution §1.1).

## 6. Apply

**Clean Architecture:** the installed files already describe it. Change nothing except `architecture.md` §1. Done.

**Anything else:** the installed structure text describes Clean Architecture, so replace it. Show the user the list of files first.

1. `engineering.md` §1–1c: layers, file rules, and naming from the reference, adapted to the stack. Keep the other sections; reword only lines that name a layer or class that no longer exists.
2. `architecture.md` §1 (layout) and §8 (folders).
3. `.claude/rules/`: for each rule that describes the old structure, **edit in place** (never delete: a kit re-run would restore it) and fix its `paths:` globs. No structure rule yet → create `feature-architecture.md` with `paths: ["{{SRC}}/**"]`, ≤40 lines.
4. `scripts/sdd/*.sh`: a gate that greps a folder that no longer exists passes silently. Point it at the new folder and prove it still fails on a sample violation.
5. Leftovers: `rg -n 'presentation|domain/|UseCase|RepositoryImpl' .claude/rules scripts/sdd {{DOCS}}/engineering.md {{DOCS}}/architecture.md CLAUDE.md` → every hit is deliberate or fixed.
6. Boundaries: propose the reference's import check as a lint rule when the stack has one (ask before adding a package).

Existing code is not moved here; a migration gets its own tasks. Then run `verify`.

---
Selection logic adapted from [vudovn/ag-kit](https://github.com/vudovn/ag-kit) `architecture` (MIT, © 2026 VUDOVN; see `LICENSE-ag-kit`). Its ADR files were dropped: decisions live in `DECISIONS.md`.
