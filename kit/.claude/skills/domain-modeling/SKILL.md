---
name: domain-modeling
description: Keep {{PROJECT}}'s domain language sharp in {{DOCS}}/GLOSSARY.md — challenge terms that conflict with it, propose one canonical term for fuzzy words, stress-test terms with concrete scenarios, and update the glossary the moment a term is settled. Use when discussing domain terminology, when the user uses a word the glossary avoids or doesn't have, during grilling or new-feature, or when writing or editing GLOSSARY.md. Not for merely reading the glossary to pick a word.
---

# Domain modeling (glossary)

`{{DOCS}}/GLOSSARY.md` is the only home of **domain terms** (constitution §1.1). It is a glossary and nothing else: no rules, statuses, formulas, fields, or implementation choices — those live in `spec.md`, `contracts/`, and `DECISIONS.md`, which use the glossary's words.

## While talking with the user

1. **Challenge conflicts at once.** A word listed under some term's `_Avoid_`, or used with a different meaning than its definition → say so in one line and name the canonical term ("'purchase' → **Order**?"). Don't silently translate.
2. **Sharpen fuzzy words.** One word covering two concepts (e.g. "completed order" = approved? delivered? paid?) → name the concepts, propose one precise term for each, ask which is meant.
3. **Stress-test with scenarios.** Check a term's edges with concrete cases: role changes, cancellation, two of them at once, outside the normal region/state. A scenario the definition can't answer means the term is not settled.
4. **Cross-check the repo.** Look up how code, specs, contracts, fixtures, and i18n files already name the concept. A mismatch → report it; a doc mismatch also goes to `doc-feedback.md`.
5. **Decisions are the user's.** Propose the term and definition with your recommendation; the user picks. A choice that is a real trade-off (e.g. code identifiers in English vs the domain language) is a `D-nnn`, not a glossary line.

## Updating GLOSSARY.md

- Update it **right when** a term is settled — don't batch to the end. During `grilling`, settled terms are still listed in the landing list first; write them once confirmed.
- One entry per concept, in this shape:

  ```markdown
  **Order**:
  A request to deliver one **Product** to one **Customer**.
  _Avoid_: purchase, transaction
  ```

- Rules: **pick one word** and list the others under `_Avoid_`; definition **1–2 sentences, what it IS, not what it does**; **bold** other glossary terms inside a definition; **only project-specific concepts** (not token, timeout, cache, pagination); group under `##` subheadings when clusters appear (e.g. roles, ordering, billing).
- A term that changes meaning: edit the entry; if code/specs already use the old meaning, list the places to rename in the task summary.
- An `_Avoid_` word that must never reach UI or code (would mislead users, legal/brand reasons) → propose a `D-nnn` and a `FORBIDDEN_TERMS` entry in `scripts/sdd/sdd.conf` (constitution §9). Ordinary `_Avoid_` words stay guidance only.

## Downstream

Specs, task names, test names, UI copy keys, and type names use the canonical term (naming: `engineering.md` §1c). `verify` checks touched names against the glossary.

---
Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) `domain-modeling` (MIT, © 2026 Matt Pocock; see `.claude/skills/LICENSE-mattpocock-skills`). ADR parts dropped: decisions live in `DECISIONS.md`.
