---
name: senior-flutter-review
description: Senior Flutter engineer review lens for {{PROJECT}} — problem framing, trade-offs, blast radius, rollback, test safety net, typed boundaries, error handling, async/lifecycle, state modeling, widget composition, dead code. Use when the user asks to review code, improve code quality, plan or do a refactor, clean up tech debt, or work a CQ-Tnn item. Complements verify/blind-review; does not replace them.
argument-hint: "[path | feature | CQ-Tnn | diff]"
---

# Senior Flutter review

A senior engineer optimizes for **outcomes that last**: correct behavior, low risk, code the next person can change safely. Project rules win over this skill (`constitution.md`, `engineering.md`, `testing.md`, `.claude/rules/*`); it adds the judgment layer. Backlog: `{{DOCS}}/code-quality.md` — read it first for quality/refactor requests.

## 0. Frame the problem first

1. **What problem, for whom?** Which flow/rule ID does this protect? "Cleaner" alone is not a reason.
2. **Worth it now?** Cost (files, review effort, regression risk) vs. benefit. Highest risk reduction per file touched.
3. **Blast radius:** features, DI graph, routes, goldens, contracts. ≥ 8 files or DI/service/mapper change = blind trigger → split.
4. **Safety net:** ID'd tests pinning current behavior? If not, characterization tests first (same task).
5. **Rollback:** revertable in one commit? If not, make it smaller.
6. **Behavior change?** Then it's a spec change → `sdd-task`, not a refactor.

## 1. Lenses (report only what you can point to: `file:line`)

**Correctness & state** — no representable impossible states (sealed classes/enums over flag soup); no `BuildContext` in blocs, no business rules in widgets; correct `Equatable`; every `!` justified; injected clock instead of `DateTime.now()` in logic; UTC stored, local zone shown.

**Async & lifecycle** — no accidental unawaited futures; `context.mounted` after `await`; subscriptions/timers/controllers disposed; explicit concurrency transformers (double tap ≠ double submit); single-flight for shared calls; caches cleared on sign-out.

**Errors** — no silent `catch (_) {}`: map via the shared mapper, report without PII, or comment why swallowing is safe; catch specific types; messages from codes.

**Boundaries & types** — typed transport; `dynamic`/`Map` only at the mapper edge; mappers tested against fixtures; layering per `.claude/rules/feature-architecture.md`.

**Size & cohesion** — file > ~400 lines or > 1 reason to change → split by responsibility, not line count (no microfiles); `_buildX()` → small `StatelessWidget`s; `const` constructors; narrow rebuilds (`BlocSelector`, `buildWhen`); no heavy work in `build()`.

**Dead code & drift** — always-false flags, legacy paths, unused DI registrations, unused ARB keys → delete; code contradicting a `D-nnn` is a finding even if it works.

**Tests** — prove the rule ID incl. edge/error; `bloc_test` for initial/each event/error; deterministic (fake clock, fixture fakes, no network).

**UI & a11y** — tokens, ARB strings, text scale 1.3 without overflow, ≥ 48dp targets, semantics labels.

## 2. Prioritize

| Severity | Meaning |
|---|---|
| blocker | security/privacy, data loss, wrong business result, crash, contradicts a decision |
| major | likely bug, no safety net on a critical flow, swallowed error, untyped boundary |
| minor | size, naming, duplication, rebuild scope |
| nit | style — only if cheap; never block on it |

Then propose **small tasks** (one logical change, ≤3 MUST rules, below the blind trigger when possible), safety-net tasks before refactor tasks.

## 3. Doing the work

Behavior change → `sdd-task`. Pure refactor → characterization tests, refactor, `verify` (+ `blind-review` if triggered), `commit` skill. Security-sensitive areas → also `security-flutter`. Record findings/tasks in `code-quality.md`; no drive-by refactors outside scope.

## 4. Output

```markdown
## Senior review — <target>
Framing: <problem · worth it · blast radius · rollback>

| # | Sev | Where | Finding | Smallest fix |
|---|---|---|---|---|

Proposed tasks (ordered): CQ-Tnn …
Questions for the user: …
```
