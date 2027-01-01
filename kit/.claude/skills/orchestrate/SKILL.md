---
name: orchestrate
description: Split a large read-only job (audit, review, research, comparing options, mapping a codebase) over a few parallel scout agents and merge their findings, while keeping duplicated context small. Use when the user asks for parallel agents or orchestration, or when a read-only job covers several parts that need different files. Not for writing code, not for a question one agent can answer in a few steps, and not for blind review.
argument-hint: "<the question or job>"
---

# Orchestrate (read-only)

Split by **the context each part needs**, not by role. One agent per module reads different files; a "coder + tester + reviewer" trio reads the same files three times.

Agents only read. Changes that follow from the result go through `sdd-task`.

## 1. Is it worth it?

Do it yourself when any of these holds:

- it takes a few searches or reads;
- a later part needs an earlier part's answer (do those in order);
- you can't say how a finding would be checked.

## 2. Map once

Find the relevant paths, IDs, and sources yourself with Grep/Glob, without reading the files in full. Every scout would otherwise repeat this search.

List what each part must read. **Overlap test:** if more than about 30% of a part's material is also needed by another part, merge the two. What all parts need goes into the packet as a few lines, not as "read this file".

At most **3 scouts** at a time. More parts → a second round, after the first is merged.

## 3. Task packet

```markdown
Question: <one question, answerable from the scope>
Scope: <paths, line ranges, rule IDs, or source types>
Known facts: <only what this part needs, ≤10 lines>
Out of scope: <what the other scouts cover>
Web: no | yes, for <topic>
Limit: <n> lines
```

The user approves the split when it uses more than one round, the web, or parts they didn't name: show the questions, the scopes, and what is left out. Otherwise say the split in one line and start.

## 4. Run

Start all scouts of a round in one message (`subagent_type: "scout"`), each with its packet only: no conversation history, no expected answer. Scouts don't talk to each other. While they run, don't read their material yourself.

## 5. Merge and check

1. Group by topic; drop duplicates. Two scouts that found the same thing from the same line are one piece of evidence.
2. Open the evidence for every finding that changes a decision, and for every contradiction. A confident tone is not evidence.
3. Go through "Not checked" and "Outside scope": run one more scout, or report the gap.
4. Answer the user's question first, then the findings with `file:line`, then what was not covered. Label what you checked yourself and what only a scout reported.

Findings get a home only when the user wants it: quality → `code-quality.md`, cross-feature → `todo.md`, decision → `DECISIONS.md`.

## 6. Measure

Add one row to `{{DOCS}}/orchestration-log.md`, using the tokens and duration each agent reports when it finishes (`?` when not shown; never estimate). `retro` uses the log to correct the 30% and 3-scout limits above, which are starting points, not measured values.
