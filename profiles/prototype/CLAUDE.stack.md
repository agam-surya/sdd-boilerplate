## Stack notes (prototype — Design phase)

- **Output is a prototype, not an app:** `{{SRC}}/` (HTML/CSS/JS) published as a Claude artifact with the `prototype` skill (build, publish, feedback from artifact comments, screen approval, prototype gate). No app framework, backend, or build step. Path-scoped rule: `prototype`.
- **"Tests" here:** a MUST rule is covered when an element of the prototype carries `data-rule="<ID>"` and its scenarios can be reached from the demo panel. `sdd-task` §3 = mark + build, then `{{TEST}}` (traceability) and `{{ANALYZE}}` (prototype check). Which constitution sections wait for the app phase: constitution "Phase".
- **Verify:** `templates/verify.md` rows Spec vs diff, Dead/leftover, Domain terms, Docs sync, Gates + the checklist in `.claude/rules/prototype.md`. `verify gate` = prototype gate (`prototype` skill §6). Blind review triggers: ≥8 files or a MUST rule change.
- **Approved screens are the design truth** for the app phase (`DESIGN.md` §0, pinned to an artifact version). Sharing the artifact link is the user's step on claude.ai.
