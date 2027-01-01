---
name: grilling
description: Interview the user until a plan, requirement, or decision is resolved — asking only questions that block the work in scope and covering the rest with stated defaults. Use when a requirement is vague before Specify, after meeting notes with stakeholders, before a new feature spec, or when the user says "grill".
---

# Grilling (Clarify step)

Reach a shared understanding with the **fewest questions that matter**. Map it as a **design tree**: every decision branches into the decisions that hang off it. The user's time is the scarce resource: a question you could have answered yourself is a cost, not diligence.

## 0. Before round 1

1. **Read what is settled** so you never re-ask it: `{{DOCS}}/DECISIONS.md` (D-nnn, open Q-nnn), `{{DOCS}}/GLOSSARY.md` (ask in its terms; run `domain-modeling` when a word is fuzzy or conflicts), `DESIGN.md` §Sources (which sources are `draft`), and, when a feature is named, `specs/<feature>/spec.md` + `deviations.md`. A settled D-nnn is a fact, not a question; an open Q-nnn is a frontier question.
2. **Fence the scope** in one short message (3–5 lines): what this session settles (release / feature / flow) and what is out of it (deferred features, later releases, other features). Wait for the user's OK. Questions outside the fence are not asked; at most list them once as "parked".

Content of a `draft` source (AI mockup, AI proposal, rough notes) is a set of claims to confirm, not facts: confirm the ones that pass the filter below, default the rest.

## 1. Filter every question

Ask a question only when **all three** hold:

1. **In the fence and it changes what gets built** — a different answer changes a rule, a data shape, a screen flow, or a task.
2. **Not findable** — code, specs, contracts, fixtures, git, and settled decisions don't answer it. Facts are your job; decisions are the user's.
3. **No safe default** — any reasonable choice could be costly or hard to undo: money or value calculations, personal data, access rights, legal, irreversible data or migrations, or a choice that contradicts another decision.

Fails any test → don't ask:

| Case | Do |
|---|---|
| Outside the fence / not needed now | park it (one line, or a `Q-nnn` only if it blocks a later feature) |
| Findable | look it up and state the fact |
| Has a safe default (layout, copy, ordering, cosmetic states, conventional behavior) | pick it and add it to the defaults list |

While designing, sweep these privately for gaps — they are a checklist for you, not a questionnaire: roles × actions; states and transitions (who triggers, reversible?); value calculations (formula, rounding, when fixed); personal data (what, how long, who sees it); input validation and messages; admin steps outside the app; documented error/status codes, offline, permission denied, two sessions/states coexisting, restore after restart, empty and very large data. Each gap becomes a default or, only if it passes the filter, a question.

## 2. Rounds

Ask the questions that pass the filter and whose prerequisites are settled, numbered, each with your recommended answer. Put the defaults list after them. Then wait.

```
❓ **Q1** - **<question title>**: <question body, may include options>

➡️ <your recommended answer>

---

**Defaults I'll use** (reply with a number to change one; the rest stand):
1. <situation> → <behavior>
2. ...
```

- Word each question so "yes" accepts your recommendation. Ask in the user's language.
- A question that depends on another one still open belongs to a later round.
- After each round, recompute what remains and filter again.
- The user may say **`cukup`** / **`pakai default`** (stop: everything open takes your recommendation as a default) or **`skip`** on a question (park it).

## 3. Done

Done when no remaining question passes the filter. Then present a **landing list**:

| Settled item | Home |
|---|---|
| Feature behavior | rule in `specs/<feature>/spec.md`, Source `USER` or `D-nnn` (status `proposed` until the user marks it `ready`) |
| Product/technical decision | new `D-nnn` in `DECISIONS.md` (`accepted`) |
| Default the user didn't change | `D-nnn` with status `accepted-default`, grouped in one entry per topic when small |
| Domain term (name + meaning) | entry in `GLOSSARY.md` (`domain-modeling`) |
| Draft screen the user approved | `DESIGN.md` §Sources → `approved (D-nnn)` |
| Still unknown / needs someone else | `Q-nnn` in `DECISIONS.md`, or `to-questionnaire` for the person who knows |
| Parked | not written, unless it blocks a later feature (`Q-nnn`) |

Write nothing until the user confirms the landing list. Then continue the loop (`new-feature` or `sdd-task`).

---
Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) `grilling` (MIT, © 2026 Matt Pocock; see `.claude/skills/LICENSE-mattpocock-skills`).
