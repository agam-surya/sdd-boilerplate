# DECISIONS.md — {{PROJECT}}

The only home for **decisions** (`D-nnn`) and **open questions** (`Q-nnn`). Specs cite them by ID. Decisions are never deleted: one that no longer applies is marked `superseded` and points to its replacement. IDs are never reused. New entries use `templates/decision.md`.

| Status | Meaning |
|---|---|
| `accepted` | Decided explicitly |
| `accepted-default` | Default in use while waiting for confirmation |
| `proposed` | Proposal, not yet approved; never the basis for a `ready` rule |
| `superseded` | No longer valid; see its replacement |

Group decisions by area. Add a section when a new feature prefix appears.

---

## A. Product and scope

**D-001 — Docs are the source of truth (Spec-Driven Development)** · accepted · {{DATE}}
Behavior lives in `specs/<feature>/spec.md`, decisions here, data shapes in `contracts/`. Code follows the docs; a change in behavior changes the spec in the same PR.
Reason: one shared source for every developer and every AI session. Affects: all.

**D-002 — Doc language** · accepted · {{DATE}}
New docs are English; existing docs keep their language; UI text only via i18n files.
Reason: one language per doc, readable by any future contributor. Affects: all.

**D-003 — Application architecture** · proposed · {{DATE}}
Not chosen yet. Run the `choose-architecture` skill before the first implementation task; it fills in the choice, reason, accepted cost, and revisit trigger.
Reason: the structure must fit what is being built. Affects: all.

## B. Data and backend

## C. Security and session

## D. Way of working

## Superseded

## Open questions

<!-- Q-nnn rows: question · open · blocks: <PREFIX> · temporary default · answer owner. -->
