# {{PROJECT}} — Claude Code guide

<!-- Fill in at project start (2–3 lines): what the app is, who uses it, locales, deferred scope (link the D-nnn). -->
{{PROJECT}}: <one-line product summary>. Locales: <e.g. `id` (default) + `en`>. **Deferred:** <features + D-nnn> — don't build unless asked.

**Spec-Driven Development:** docs in `{{DOCS}}/` are the source of truth; code follows specs. Missing/conflicting rule, open `Q-nnn`, or non-`ready` rule → stop and ask, never guess (record a `Q-nnn` in `DECISIONS.md` §Open questions if the user wants it kept).

@{{DOCS}}/constitution.md

Path-scoped rules in `.claude/rules/` load only when touching matching files.

## Where to find what (`{{DOCS}}/`) — read by ID (`grep -n`, then a Read range), not whole files

`DECISIONS.md` (D/Q) · `GLOSSARY.md` (domain terms) · `specs/<feature>/{spec,plan,tasks,deviations}.md` · `contracts/` + `fixtures/` · `DESIGN.md` + `design/` · `product.md` · `engineering.md` (naming), `architecture.md` (feature map) · `testing.md` · `templates/` (verify, review-prompt, spec…) · `roadmap.md` · `runbooks/` · backlogs: `todo.md` (TD), `guardrails.md` (GR), `code-quality.md` (CQ).

Doc language: new docs English; existing docs keep their language. UI text only via the i18n files.

## Modes (per prompt; sticky only when the user says so)

Questions, explanations, and exploration need no loop — just answer.

- **Full** (default): `sdd-task` → tests first → implement → `verify` → ask to commit (`commit` skill).
- **Hemat** (`hemat:` / `[hemat]` / `mode hemat`): do only what's asked — no `sdd-task`/`verify`/blind review/Sync; check = `{{ANALYZE}} <touched>` + directly related test; no commit unless asked; summary 2–4 lines.
- Hemat is **not allowed** when the change edits MUST behavior/`spec.md`; touches auth/session/token/secure storage/logging/network/permissions/release build; adds/replaces remote/service/mapper/DI; or touches ≥4 `{{SRC}}/` files → stop and ask once: Full or narrower prompt.
- Always on, any mode: constitution §2, §4, §5, §6, §9; no fields outside contracts.

## Skills — invoke them yourself (the user doesn't type slash commands)

`sdd-task` (task/rule ID or feature change) · `new-feature` (start a feature's spec folder) · `choose-architecture` (before the first app code, or when the structure no longer fits) · `verify` (after **any** change to `{{SRC}}/`, `{{TESTDIR}}/`, `docs/`; it decides blind review; `verify gate` when a slice is ready for human review) · `commit` (before any commit/branch/push/PR — always ask first, never merge) · `diagnosing-bugs` (unknown-cause bug) · `grilling` (vague requirement) · `domain-modeling` (a domain term is unclear, conflicts with `GLOSSARY.md`, or is settled) · `orchestrate` (large read-only job over several parts: audit, review, research) · `to-questionnaire` · `handoff` · `retro` (only when the user reflects on the workflow). Progress summary for a manager → from `git log` in chat, no file.

## Commands

```bash
{{RUN}}
{{ANALYZE}} <touched paths>                 # must be clean
{{TEST}} <touched test files / feature>     # scoped; never the full suite
bash scripts/sdd/{traceability,forbidden_terms,docs_privacy_scan,context_budget}.sh
```

Project settings for the scripts and the git hook: `scripts/sdd/sdd.conf`. Failures outside touched paths = pre-existing.

Editing: find with `grep`/`rg` → Read a range → Edit/Write (diff visible). No `sed -i`/script edits except large mechanical changes, then show `git diff --stat`.

<!-- stack-notes -->

## While working

- A doc that contradicts code/fixture/another doc → one line in `doc-feedback.md` (`date · path · what · fixed|open`).
- A defect that could silently reach prod, leak secrets/PII, or lose work → say it in one line, even mid-task.
- End of task: `sdd-task` §5 summary (Full) or 2–4 lines (Hemat).
