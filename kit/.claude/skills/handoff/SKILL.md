---
name: handoff
description: Compact the current conversation into a handoff document so a fresh chat can continue the work. Use when the user asks for a handoff, ends a session with unfinished work, or context is getting long.
argument-hint: "What will the next session be used for?"
---

# Handoff

Every new chat is a new employee on day one. Write the onboarding note it needs, nothing more.

Save it **outside the repo** (scratchpad dir, else `$TMPDIR`) as `handoff-<yyyy-mm-dd-hhmm>.md` and report the full path.

## Contents

1. **Timestamp** + a warning: every claim was true then; re-check branch, working tree, and PR state before acting.
2. **Goal** of the work, and the focus of the next session (from the argument, if given).
3. **State** — run and summarize: current branch, whether it's already merged into `origin/dev`, `git log --oneline -5`, `git status --short` and which task each file belongs to.
4. **SDD position**: task ID(s), rule IDs covered / not yet, open `Q-nnn` hit, last Verify result, blind review required or not, codegen still pending for the user or not.
5. **Next steps**, ordered, each ending on a checkable done-criterion.
6. **Gotchas** learned this session that no doc records yet (and whether they belong in `doc-feedback.md`).
7. **Suggested skills** for the next agent.

## Rules

- Reference, don't copy: point to `specs/<feature>/spec.md#ID`, `tasks.md`, `D-nnn`, commits, and paths.
- Redact secrets, tokens, auth headers, coordinates, and personal data (constitution §4).
- English, unless the user asks otherwise.

---
Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) `handoff` (MIT, © 2026 Matt Pocock; see `.claude/skills/LICENSE-mattpocock-skills`).
