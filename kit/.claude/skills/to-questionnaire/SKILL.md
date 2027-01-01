---
name: to-questionnaire
description: Turn a decision the user can't answer alone into a questionnaire for a stakeholder (end user, HR, ops, backend dev) to fill in async or in a meeting. Use when requirements must come from someone outside the chat, e.g. meeting prep.
---

# To questionnaire

Turn something the user can't answer alone into a **questionnaire**: a Markdown document for one person to fill in async, or to go through together in a meeting.

**Grill the send, not the subject.** Ask the user only about the _send_, which they can always answer: who it goes to, and what they need back.

1. **Who is it going to?** In one exchange: the recipient's role, expertise, relationship to the user, preferred language. Done when you know what they know that the user doesn't.
2. **What do you need back?** In one exchange: the decisions or facts needed. Seed the list yourself from open `Q-nnn` in `{{DOCS}}/DECISIONS.md` and non-`ready` rules in the relevant `spec.md`; the user confirms or trims.
3. **Write the questionnaire** with the template below, in the recipient's language. Save it **outside the repo** (scratchpad dir, else `$TMPDIR`) as `to-questionnaire-<slug>.md` and report the full path.
4. **When answers come back**, run `grilling` on them (or land them directly): decisions → `D-nnn`, behavior → `spec.md` rules, still open → `Q-nnn`.

Privacy: no personal data, tokens, internal URLs with secrets, or live data in the questionnaire.

## Template

Order questions most-important-first (async may get one pass), grouped under `##` themes once there are more than a handful.

```markdown
# <Questionnaire title>

**Purpose:** why this exists and the decision riding on it.
**From:** <the user> · **To:** <the recipient> · **How your answers will be used:** <where they go>

## Context
One paragraph orienting someone who wasn't in the user's head.

## How to answer
Deadline and rough effort. Partial answers and "I don't know" are useful — flag uncertainty instead of skipping.

## <Theme>
### <One question, never compound>
_Why this matters: <only where it could be misread>_
>

## Anything else?
Anything we didn't ask that we should know?
```

---
Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) `to-questionnaire` (MIT, © 2026 Matt Pocock; see `.claude/skills/LICENSE-mattpocock-skills`).
