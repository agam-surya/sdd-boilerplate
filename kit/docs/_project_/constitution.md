# constitution.md — rules that don't change

These rules apply to every feature and change rarely. Feature behavior is not written here (see `specs/`). The AI agent loads this file in every session (via `CLAUDE.md`), so keep it short: a procedure belongs in a skill, a stack detail in `engineering.md` or a path-scoped rule.

**Phase.** With the `prototype` profile (`.sdd-kit`), the Design phase builds an HTML prototype, not the app: §2, §3, §6, §7.1–7.5, and §7.7–7.8 wait for the app phase; the prototype's own rules are `.claude/rules/prototype.md`.

## 1. How the docs work

1. **One fact, one home.** Feature rules in `specs/<feature>/spec.md`. Decisions and open questions only in `DECISIONS.md`. Domain terms only in `GLOSSARY.md` (one word per concept; docs, code, tests, and UI use it). Visuals only in `DESIGN.md`. Data shapes only in `contracts/`. Per-feature deviations from an `approved` design source or the plan in `specs/<feature>/deviations.md` (IDs only). Other docs link by ID; they don't copy.
2. **Spec first, code second.** Behavior changes → `spec.md` changes in the same PR (rule row + scenarios). History and dates live in `git log`, not in specs.
3. **ID'd rules, ID'd tests.** `<FEATURE>-R<nnn>` in the spec and in the test name. Only rules with status `ready` are implemented.
4. **Decisions are never deleted.** Ones that no longer apply are marked `superseded` and point to their replacement.
5. **Ask, don't guess.** When a rule is missing or conflicting, stop and write the question in `DECISIONS.md`. Never fill a gap with a silent assumption.
6. **Phases are not doc types.** No "phase 2" documents. Data-source changes are recorded per rule.
7. **Work log = git.** No daily reports in the repo. Progress comes from `git log` / PRs; a manager summary is written on request from commits and not stored.
8. **Doc language.** New docs are English. Existing docs are not translated; edit them in their language. One language per doc; IDs, code, and paths are never translated. UI text only via the i18n files.

## 2. Architecture

- The architecture follows from what is being built: the "Application architecture" decision in `DECISIONS.md`, made with the `choose-architecture` skill. Until it is `accepted`, no app code; the installed structure text (Clean Architecture) is a starting point, not a decision.
- Structure, naming table, and backend pattern: `engineering.md` + `architecture.md` (+ stack rules in `.claude/rules/`). Conflict with this file → stop and ask.
- Business rules (validation, grouping, filtering, calculations) are **pure code** (no I/O, no framework) with unit tests.
- Remote HTTP: one typed client per backend, one path catalog per backend, errors through one shared call + mapper per backend. Prefer few files.
- Features never import auth-SDK or transport types. Credentials are attached in one place per backend (an interceptor), never in a feature.

## 3. Scope: local vs API

- **Built locally now:** device features (camera, GPS, biometrics), local/secure storage, validation, clock.
- **Waiting for integration:** backend calls, push, third-party paid keys. Use repository + fake until the contract exists in `contracts/`.
- Don't delay local work with "the API isn't ready".

## 4. Security and privacy

1. HTTPS only.
2. Tokens live only in the auth SDK's cache or the platform secure storage, written and read in one place of the auth layer. Never in plain preferences, logs, URLs, or the repo. Passwords are never stored on the device.
3. No tokens, `Authorization`/`Cookie` headers, coordinates, or emails in production logs. Exceptions only as a `D-nnn`.
4. No secrets in the app binary. The app is a public client. Repo samples (`contracts/`, fixtures, tests, API collections) use fictional data only — no real people, no live tokens.
5. No embedded WebView for login. Biometrics are a second layer, never an identity provider.
6. Client checks are UX only; rules about security or money are re-enforced on the server. Exceptions only as a `D-nnn`.
7. Production builds are hardened per the release runbook (obfuscation / minify as the stack allows).

## 5. UI and text

- Colors, sizes, radii, and text styles only from `DESIGN.md` tokens. No literals in feature widgets.
- All user-facing text via i18n. Date/time formats per locale; times 24h unless a decision says otherwise.
- Switching language never loses scroll position or form contents.
- Business error messages are mapped from **codes**, never from free server text.
- Every page that loads data has: pull to refresh, pagination on scroll (when paged), state with at least `initial`/`loading`/`success`/`failure`, and loading + error/retry widgets.

## 6. Time and data

- Store UTC, display in the user's/business time zone (record the zone as a `D-nnn`).
- Authoritative business state comes from the server.
- Domain models are built through mappers; unknown fields are ignored; a missing required field → an `Unknown` error with no PII in logs.

## 7. Quality

1. Tests first (red), then implementation, in the **same task**. Never a separate "add tests later" task.
2. Test names carry the rule or scenario ID: `test('AUTH-R004.S2 ...')`.
3. Fakes and parsers are tested against `contracts/fixtures/*.json`.
4. New/changed screens get a layout smoke test (small/medium/large phone + text scale 1.3, no overflow). Golden images only for no-visual-change refactors, token changes, or on request.
5. Analyze/lint clean on touched files; touched tests (+ related contract tests) green before done. The agent never runs the full suite; failures outside touched paths are treated as pre-existing (noted when seen).
6. **Verify is mandatory** after every AI task; checklist, blind-review triggers, and feature gate live only in `templates/verify.md`.
7. New HTTP endpoint: extend the right backend client + its path catalog + shared error mapper.
8. No silent remote→fake fallback in production.
9. New task: ≤3 MUST rules. Definition of Done: `templates/verify.md`.

## 8. Working with AI

Modes (Full/Hemat) and the work loop: `CLAUDE.md`. Don't change docs unrelated to the task. Mockup-only chrome (device frames, side panels, demo buttons, dummy data) is not part of the app.

**Draft sources are hypotheses.** AI mockups, AI proposals, and unconfirmed notes are `draft` until the user approves them (`DESIGN.md` §Sources). A rule from a draft alone stays `proposed`; draft values (numbers, names, copy, terms, tokens) never reach contracts, fixtures, i18n, or `GLOSSARY.md` unconfirmed.

## 9. Forbidden terms

A search for these terms must be empty in source and `docs/` (except superseded entries in `DECISIONS.md`). Mechanism: `FORBIDDEN_TERMS` in `scripts/sdd/sdd.conf`, checked by `scripts/sdd/forbidden_terms.sh`.

<!-- List each term with the D-nnn that banned it, e.g. `WFH` (D-012). Empty = none yet. -->
