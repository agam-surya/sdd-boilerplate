---
name: diagnosing-bugs
description: Diagnosis loop for hard bugs and performance regressions whose cause is unknown. Use when the user says "diagnose"/"debug this", or reports something broken, throwing, failing, crashing, or slow.
---

# Diagnosing bugs

A discipline for hard bugs. When the cause is already obvious, skip this skill and go straight to `sdd-task`.

Before exploring, read the relevant `specs/<feature>/spec.md` (expected behavior = the rule IDs), `deviations.md`, related `D-nnn`, and `contracts/fixtures/*.json` for the wire shape.

## Redact

Write `<REDACTED>` for tokens, auth headers, coordinates, emails, and personal data in every command output you show (constitution §4). Quote only the lines that carry the signal. Backend loops run against **dev**, never prod.

## Phase 1: Build a feedback loop

**This is the skill.** With a **tight** pass/fail signal that goes **red** on _this_ bug, you will find the cause. Without one, no amount of reading code will save you.

Ways to build one, roughly in this order:

1. **Failing test** at the seam that reaches the bug (domain unit, state-holder test, widget test, mapper test).
2. **Fixture replay**: a (redacted) captured payload or fixture variant through the mapper/repository.
3. **Script / CLI** with a fixture input, diffing output against a known-good snapshot.
4. **HTTP call against dev** (curl), credentials from env vars, never printed.
5. **Throwaway harness** wiring only the failing path with fakes.
6. **Property / fuzz loop** for "sometimes wrong" bugs (dates/time zones, pagination edges).
7. **Bisection**: `git bisect run <loop command>` between two known commits.
8. **Differential loop**: same input through old vs new version or two configs; diff outputs.
9. **HITL script** (last resort, device-only bugs): copy `scripts/hitl-loop.template.sh` from this skill folder to the scratchpad, edit the steps, have the user run it; values come back as `KEY=VALUE`.

Tighten it: narrower scope (faster), assert the exact symptom (sharper), fixed clock/seeded randomness/fakes (deterministic). Flaky bugs: raise the reproduction rate (loop 100×, stress, narrow timing windows).

Can't build a loop → stop and say so, list what you tried, and ask for an environment, a redacted artifact (stack trace, log, recording), or permission for temporary instrumentation.

**Done when** you can name **one command you've already run** (show it + redacted output) that is red-capable on the user's exact symptom, deterministic, fast, and agent-runnable (or HITL). No such command → no Phase 2.

## Phase 2: Reproduce + minimise

Watch it go red; confirm it's the user's failure, not a nearby one. Shrink to the smallest scenario that still goes red: cut inputs, callers, config, steps one at a time.

## Phase 3: Hypothesise

3–5 ranked, falsifiable hypotheses: "If <X> is the cause, then <changing Y> makes the bug disappear." **Show the list to the user** before testing; don't block if they're away.

## Phase 4: Instrument

One probe per prediction, one variable at a time. Debugger/assertions first; then targeted logs tagged with a unique prefix (`[DEBUG-a4f2]`), never logging secrets or personal data. Perf: measure a baseline first, then bisect.

## Phase 5: Fix + regression test (through the SDD loop)

- Bug means the **spec is wrong or silent** → stop: it's a spec change; ask the user (open a `Q-nnn` if needed).
- Otherwise write the regression test **before** the fix, at a seam that exercises the real bug, named with the rule ID. No correct seam → note it in `code-quality.md`.
- Fix via `sdd-task` steps, then re-run the Phase 1 loop on the un-minimised scenario.

## Phase 6: Cleanup + Verify

- [ ] Original repro gone · regression test green · `[DEBUG-` prefix grep empty · harness/HITL copies deleted
- [ ] Confirmed hypothesis goes in the commit body
- [ ] `verify` before claiming done

---
Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) `diagnosing-bugs` (MIT, © 2026 Matt Pocock; see `.claude/skills/LICENSE-mattpocock-skills`).
