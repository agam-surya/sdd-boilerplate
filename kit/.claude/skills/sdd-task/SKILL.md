---
name: sdd-task
description: Implement one SDD task (e.g. AUTH-T03) or one spec rule from {{DOCS}}/specs/<feature>/ end to end — read spec, gate checks, tests first, implement, Verify, Sync, summary. Use when the user asks to "kerjakan", work on, implement, add, or fix feature behavior, with or without a task ID.
argument-hint: <TASK-ID | RULE-ID> [extra scope notes]
---

# SDD task loop

Task: `$ARGUMENTS`. Prefix → feature folder via `{{DOCS}}/architecture.md` §8. Without a task ID, run the same steps against the relevant `spec.md` rules.

## 1. Read (before touching code)

Read by ID, not whole files: `grep -n` the ID, then Read only that range. Follow any ID the read text references.

1. `{{DOCS}}/specs/<feature>/tasks.md`: the task block only.
2. `spec.md`: only the rule rows + scenarios in scope; `plan.md` / `deviations.md`: only sections naming them.
3. `DECISIONS.md`: only the cited `D-nnn` / `Q-nnn` entries.
4. Contracts + fixtures only if the task touches the wire.
5. UI only: the `DESIGN.md` section + the one design screen; check its status in `DESIGN.md` §Sources (`draft` = ideas only, not a requirement).
6. Existing code in the feature folder: extend, don't duplicate.

## 2. Gate checks — stop and ask the user if any fails

- "Application architecture" in `DECISIONS.md` is `accepted` → otherwise run `choose-architecture` first. Missing in an older project → propose recording the structure its code already has. (Prototype profile: skip.)
- Every rule in scope has status `ready` (not `proposed` / `blocked(Q-nnn)` / `removed`).
- No open `Q-nnn` needs answering to implement it; no contradiction between spec, DECISIONS, contract.
- Task size ≤3 MUST rules; if it will hit a blind trigger (`templates/verify.md`), propose a split first.
- Fields used exist in the contract — never invent fields.
- New/changed UI with no agreed wireframe or only a `draft` screen → agree the layout with the user first (layout, colors from tokens, states); record it as `approved` in `DESIGN.md` §Sources when the user accepts it.

## 3. Implement (red → green, same task)

1. Write ID-named tests first (`'AUTH-R004.S2 …'`). Cover every `.Sn` of touched rules including edge/error cases. Parser changes → contract fixture tests.
2. Run them, confirm red: `{{TEST}} <file>`.
3. Implement following `engineering.md` and the path-scoped rules in `.claude/rules/`.
4. Codegen needed (stack notes in `CLAUDE.md`) → finish all edits, then ask the user once to run it.
5. Green: `{{TEST}}` on the touched test files only (Verify adds the related ones).

## 4. Verify + Sync

- Run the `verify` skill (same session; fix in place).
- Sync docs in the same change, each fact in its one home: spec rule row + scenarios (if behavior changed), `DECISIONS.md` (D/Q), `deviations.md` (create on touch), task **Status** → `done`, `roadmap.md` if relevant, contracts if shape changed. No spec changelog rows, date stamps, per-task prompts, or cross-references that repeat another doc — `git log` is the history.
- Blind trigger fired → `blind-review <feature> <TASK-ID>`; not done until it passes.

## 5. Summary (required)

Rule IDs covered · IDs not covered · docs changed · assumptions · 3–5 risky spots worth a human look (`file:line` + why) · Verify line or block (`templates/verify.md` §Output). Then, if *ready* per the `commit` skill, ask before committing.
