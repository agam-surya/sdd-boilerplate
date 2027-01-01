# {{DOCS}} — doc map

Principle: **one fact, one home** (constitution §1.1).

| Question | Doc |
|---|---|
| Which rules must never be broken? | `constitution.md` |
| What is the product, who uses it, how is it navigated? | `product.md` |
| How is the code organised? Which prefix maps to which folder? | `architecture.md` |
| Code-quality standards, naming, network, fakes, logging? | `engineering.md` |
| What does it look like (tokens, components)? | `DESIGN.md` + `design/` |
| What was decided, what is still open? | `DECISIONS.md` |
| What does a domain word mean, which word do we use? | `GLOSSARY.md` |
| What must feature X do, and how is it tested? | `specs/<feature>/spec.md` |
| How is feature X built technically? | `specs/<feature>/plan.md` |
| What is the next task of feature X? | `specs/<feature>/tasks.md` |
| Which design inputs are draft vs approved? | `DESIGN.md` §Sources |
| Where does feature X deviate from approved design/plan? | `specs/<feature>/deviations.md` (on touch) |
| Data shapes between app and backend? | `contracts/` + `contracts/fixtures/` |
| Setup, release, signing? | `runbooks/` |
| Which feature is where? | `roadmap.md` |
| How to write tests and IDs? | `testing.md` |
| Cross-feature backlog (`TD-nn`) / long-term guardrails (`GR-nn`) / quality findings (`CQ-nn`)? | `todo.md` / `guardrails.md` / `code-quality.md` |
| Docs found wrong vs code? | `doc-feedback.md` |
| Workflow signals, assumptions, declined ideas? | `workflow-signals.md` (read during a retro only) |
| What did parallel agents cost and return? | `orchestration-log.md` (read during a retro only) |
| Live captures (never committed) | `reference/local/` |

## Feature workflow

Specify → Clarify → Plan → Tasks → Implement (tests first, same task) → Verify → Sync → Feature gate.

- **Verify** = `templates/verify.md` (same agent) + blind review by a separate agent when a trigger fires (`templates/review-prompt.md`).
- **Feature gate** = before human review of a slice: one blind pass + local SDD scripts.

## ID rules

Rule `<PREFIX>-R<nnn>` · scenario `<PREFIX>-R<nnn>.S<n>` · task `<PREFIX>-T<nn>` · screen `<PREFIX>-UI<nn>` · decision `D-nnn` · question `Q-nnn`. IDs are never reused. Rule status: `proposed` · `ready` · `blocked(Q-nnn)` · `done` · `removed`.
