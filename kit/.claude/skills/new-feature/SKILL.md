---
name: new-feature
description: Start a new feature in {{PROJECT}} — pick a prefix, create {{DOCS}}/specs/<feature>/{spec,plan,tasks}.md from the templates, register the prefix in the feature map, and turn settled requirements into ID'd rules. Use when the user wants to start, specify, or add a feature that has no specs/<feature>/ folder yet.
argument-hint: <feature-name> [PREFIX]
---

# New feature (Specify)

Feature: `$ARGUMENTS`.

1. **Clarify first.** Requirement vague or from meeting notes → run `grilling` and land its results before writing rules. Needs someone outside the chat → `to-questionnaire`.
2. **Prefix.** 2–6 uppercase letters, unique: check `architecture.md` §8 and `grep -rn '^| `\?<PREFIX>-R' {{DOCS}}/specs`. Propose it; the user confirms.
3. **Create** `{{DOCS}}/specs/<feature>/spec.md`, `plan.md`, `tasks.md` from `{{DOCS}}/templates/` (English). No `deviations.md` yet (on touch).
4. **Rules.** Each statement → one testable row `<PREFIX>-Rnnn` worded in `GLOSSARY.md` terms (a new domain concept → `domain-modeling` first) with Pri (MUST/SHOULD), Source (`USER` / `D-nnn` / `DRAFT`, see `templates/spec.md`), Status:
   - `ready` only when fully decided by the user, with Source `USER` or `D-nnn` (never `DRAFT` alone); cite decisions by ID, don't copy their text;
   - gaps/conflicts → `blocked(Q-nnn)` + a `Q-nnn` in `DECISIONS.md` §Open questions — never guess;
   - everything else `proposed`.
5. **Scenarios** `.Sn` for branching MUST rules, including edge/error cases.
6. **Tasks** of ≤3 MUST rules each, tests in the same task, no prompt blocks.
7. **Register** the prefix: `architecture.md` §8 (folder), `product.md` §2, `roadmap.md` §1.
8. **Architecture.** "Application architecture" in `DECISIONS.md` still `proposed` → now that requirements exist, offer `choose-architecture` and fill in `plan.md` after it (prototype profile: skip).
9. **Summary:** rules created (ready / proposed / blocked), new `Q-nnn`, docs changed. Ask the user to confirm `proposed` and `blocked` items before any implementation (`sdd-task`).
