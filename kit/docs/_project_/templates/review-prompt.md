# Blind review — brief for the separate agent

Used by the `blind-reviewer` subagent (or a fresh chat) after Verify passed and a blind trigger fired (`templates/verify.md`), or as the feature gate. Never use the implementation chat's history.

---

Review the diff of task <TASK-ID> / feature slice / PR / uncommitted changes for feature <feature>.

Read:
- `{{DOCS}}/templates/verify.md`
- `{{DOCS}}/specs/<feature>/spec.md` (rules + scenarios touched)
- `{{DOCS}}/specs/<feature>/deviations.md` (if present)
- `{{DOCS}}/constitution.md`, `engineering.md`
- Related contracts (if any): `{{DOCS}}/contracts/<endpoint>.md` + fixtures
- The diff only — don't guess intent beyond diff + spec

Tasks:
1. Run the Verify checklist against the diff.
2. Report prioritised findings: **blockers** (must fix before done), then **nits** (optional).
3. Check dead/leftover code, fit with the chosen architecture (`engineering.md` §1), `.Sn` scenario gaps vs ID'd tests, spec rule rows/scenarios + `deviations.md` when behavior/deviation is in the diff.
4. Don't rewrite the feature, don't invent answers to `Q-nnn`, don't change specs — report a conflict as a blocker for the user to decide.

Done: summary of blockers / nits / pass, with the rule IDs checked.
