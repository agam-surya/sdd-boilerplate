# sdd-boilerplate — Spec-Driven Development workflow kit for Claude Code

A drop-in workflow for new projects: AI rules, skills, hooks, gate scripts, and an empty docs skeleton, so every project works the same way from day one. It holds **no app code** — create the app with its own tool first (`flutter create`, `npm create`, …), then install the kit. Or start one step earlier with the **prototype** profile: the first output is an interactive prototype published as a Claude artifact, and only its approved screens go on to the app (§Two phases).

Extracted from the workflow of a mobile project (context-diet version, 2026-12). Every project-specific fact was removed: no names, decisions, endpoints, or live data.

## Install

```bash
flutter create my_app && cd my_app && git init        # or your stack's equivalent
/path/to/sdd-boilerplate/init.sh . --name "My App"     # Flutter profile (default)

# Design phase first (no app yet): interactive prototype as a Claude artifact
mkdir my_app && cd my_app && git init
/path/to/sdd-boilerplate/init.sh . --name "My App" --profile prototype

# Another stack:
/path/to/sdd-boilerplate/init.sh . --name "Web Portal" --profile generic \
  --analyze "npm run lint" --test "npx jest" --src src --test-glob "*.test.ts"
```

Options: `--slug` (docs folder, default from name), `--package`, `--feature-root`, `--testdir`, `--run`, `--force`, `--dry-run`. Requires `bash`, `perl`, `rg` (ripgrep), `jq`.

Then:

1. Fill the product summary at the top of `CLAUDE.md` and `docs/<slug>/product.md`.
2. Review `scripts/sdd/sdd.conf` — protected branches, forbidden terms, context budget.
3. `bash scripts/sdd/context_budget.sh && bash scripts/sdd/traceability.sh`
4. In Claude Code: "mulai fitur login" → `new-feature`; "pilih arsitektur" → `choose-architecture` (required once, before the first app code); "kerjakan AUTH-T01" → `sdd-task`.

## What you get

| Path | What | Loaded |
|---|---|---|
| `CLAUDE.md` | modes (Full / Hemat), skill triggers, commands | every session |
| `docs/<slug>/constitution.md` | non-negotiable rules (docs, architecture, security, UI, quality) | every session (`@import`) |
| `docs/<slug>/` | DECISIONS (D/Q), GLOSSARY (domain terms), product, architecture, engineering, testing, DESIGN, roadmap, backlogs (TD/GR/CQ), logs, `specs/`, `contracts/`, `templates/` | on demand, by ID |
| `.claude/skills/` | `sdd-task`, `new-feature`, `choose-architecture`, `verify`, `blind-review`, `commit`, `grilling`, `domain-modeling`, `to-questionnaire`, `diagnosing-bugs`, `orchestrate`, `handoff`, `retro` | when triggered |
| `.claude/agents/blind-reviewer.md` | isolated reviewer with no implementation history | via `blind-review` |
| `.claude/agents/scout.md` | read-only worker for parallel audits, reviews, and research | via `orchestrate` |
| `.claude/hooks/block-dangerous-git.sh` | hard-blocks reset --hard, force push, push to protected branches, commit on `main`, … | every Bash call |
| `.claude/settings.json` | permissions (allow gates, deny secrets/live data), 3 hooks | — |
| `scripts/sdd/` | gates: `traceability` (+ draft-only `ready` rules), `forbidden_terms`, `docs_privacy_scan`, `context_budget`, `doc_usage` (+ `log_doc_read` hook); settings in `sdd.conf` | — |
| `.gitignore` block | `.env*`, `*.live.json`, `reference/local/`, local Claude files | — |
| `.sdd-kit` | installed kit version + profile | — |

**Flutter profile** adds path-scoped rules (`feature-architecture`, `di`, `ui`, `dummy-data` — loaded only when touching `lib/`), skills `security-flutter` and `senior-flutter-review`, a filled-in Flutter `engineering.md` (lean Clean Architecture, BLoC, Retrofit, DI, page components), `error_message_lint.sh`, and stack notes in `CLAUDE.md`.

**Prototype profile** (Design phase) adds the `prototype` skill (build, publish as a Claude artifact, feedback from artifact comments, per-screen approval pinned to an artifact version, prototype gate), the path-scoped rule `prototype` (structure, `data-screen`/`data-rule` markers, demo panel, artifact limits), `prototype_check.sh`, and stack notes in `CLAUDE.md`. Rule coverage = `data-rule` markers, checked by `traceability.sh`.

## The workflow in one picture

```
Clarify (grilling: fence scope, ask only blocking questions, default the rest / to-questionnaire)
  → Specify (new-feature: spec.md rules <PREFIX>-Rnnn, Source USER / D-nnn / DRAFT, ready only when decided)
  → Architecture (choose-architecture: once per project, D-003)
  → Plan / Tasks (≤3 MUST rules per task)
  → Implement (sdd-task: tests first, ID-named, same task)
  → Verify (verify: checklist + gates; blind-review when a trigger fires)
  → Commit (commit: ask first, branch, Conventional Commit, PR only — never merge)
  → Feature gate (verify gate) → retro (optional, at checkpoints)
```

Principles kept from the source project:

- **One fact, one home** — decisions only in `DECISIONS.md`, domain terms only in `GLOSSARY.md`, behavior only in specs, shapes only in contracts; others link by ID. History lives in `git log`.
- **Ask, don't guess** — missing/conflicting rule, open `Q-nnn`, non-`ready` rule → stop and ask. But ask only what blocks the work in scope; safe choices become stated defaults (`accepted-default`).
- **Drafts are hypotheses** — AI mockups, AI proposals, and rough notes are `draft` in `DESIGN.md` §Sources until the user approves them (per screen). The user is the approver; there may be no designer or analyst. A rule from a draft alone can't be `ready` (`traceability.sh` fails).
- **Mechanism > structure > instruction** — the hook and scripts enforce what text rules can't.
- **Gates fail loudly** — a script whose tool is missing exits 2, never prints OK.
- **Context diet** — always-loaded text stays under `CONTEXT_BUDGET_BYTES` (checked at session start); procedures live in skills, stack detail in path-scoped rules.
- **Ratchet brake** — a new rule/skill/doc removes or merges one (`retro` §7).

## Architecture

No architecture is assumed. `choose-architecture` weighs the product's facts, recommends one option with a runner-up, and after your approval records it in `DECISIONS.md` (`D-003`) and applies it to `engineering.md`, `architecture.md`, and the path-scoped rules. `sdd-task` doesn't write app code until `D-003` is `accepted`.

Options, each with best practices in `references/`: MVVM, Clean Architecture, feature-based components, simple layered, vertical slice, hexagonal, pipeline; for backends also modular monolith, microservices, event-driven.

The structure text that the kit installs (`engineering.md`, Flutter's `feature-architecture` and `di` rules) is the Clean Architecture version, used unchanged when Clean is chosen. After choosing another one, `update.sh` keeps your version and only merges later kit changes into it; don't run `init.sh --force`.

## Two phases

For projects with no designer or analyst, the user is the approver, and a validated prototype takes the place of a reviewed design file.

```
DESIGN (profile prototype)                          BUILD (profile flutter / generic)
grilling → specs → prototype (Claude artifact)      sdd-task: tests first → code → verify → PR
  → feedback (artifact comments) → approve screens    UI from approved screens, behavior from ready rules
  → prototype gate: D-nnn "prototype @ version
    is the design truth for release n"  ───────────►
```

Switch in the same repo, so docs, IDs, and history carry over:

1. Create the app with its tool (`flutter create .`).
2. Commit, then `/path/to/sdd-boilerplate/update.sh . --profile flutter` (add `--check` first for a preview). Project docs (decisions, product, design, glossary, specs) are never touched; the prototype skill and rule stay.
3. Merge any `.sdd-new` (Claude can do it), delete the copies, and keep `prototype/` as the visual reference. Later releases go through the prototype again first.

## Customising per project

| Change | Where |
|---|---|
| Protected branches, commit-blocked branches | `scripts/sdd/sdd.conf` |
| Forbidden product terms | `sdd.conf` `FORBIDDEN_TERMS` + list them in constitution §9 with their `D-nnn` |
| Real identities that must never be committed | `scripts/sdd/privacy-banned.local.txt` (gitignored, one string per line) |
| Commit scopes | `.claude/skills/commit/SKILL.md` |
| Stack commands | `CLAUDE.md` §Commands + `.claude/settings.json` allow list |

## Updating a project

```bash
cd /path/to/sdd-boilerplate && git pull --tags
./update.sh /path/to/project --check     # preview: changelog + what happens to each file
./update.sh /path/to/project             # apply, then review with git diff and commit
```

Each file is merged three ways between the installed kit version, the project, and the new version. What only the kit changed is updated, what only the project changed stays, and a real conflict leaves your file alone with a `.sdd-new` beside it. Files to be changed must be committed first, so `git checkout` is the undo. `.sdd-kit` records the version and the install options; commit it.

**Project → kit:** when a project improves the workflow (a retro idea accepted), port the generic part here and release it. Project facts never come back into the kit.

## Releasing the kit

1. Add a `CHANGELOG.md` entry (with `Action:` when projects must do something) and set `VERSION` to the same number.
2. `bash tests/run.sh` — it also fails when released files changed without a new version.
3. Commit, tag `v<version>`, push both (`git push --follow-tags` needs an annotated tag: `git tag -a v1.2.0 -m v1.2.0`). Never move a published tag: projects use it as their merge base.

## Adding a profile

`profiles/<name>/profile.conf` (`P_ANALYZE`, `P_TEST`, `P_RUN`, `P_SRC`, `P_TESTDIR`, `P_TEST_GLOB`, `P_FEATURE_ROOT`), optional `CLAUDE.stack.md` (inserted into `CLAUDE.md`), optional `files/` overlay mirroring the target layout (`files/docs/_project_/…` maps to `docs/<slug>/…`).

## Testing the kit

`bash tests/run.sh` (a few seconds) checks the git hook, `traceability.sh`, `update.sh`, and the version. Run it after every change; the tests are not installed into projects.

## Licence

The selection logic in `choose-architecture` is adapted from vudovn/ag-kit, MIT (© 2026 VUDOVN, `.claude/skills/choose-architecture/LICENSE-ag-kit`). Skills marked "Adapted from mattpocock/skills" and the git hook are MIT (© 2026 Matt Pocock, `.claude/skills/LICENSE-mattpocock-skills`).
