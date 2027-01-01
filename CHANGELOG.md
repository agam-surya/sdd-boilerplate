# Changelog

Versions follow SemVer, seen from a project that uses the kit:

- **major** — the project must do something by hand, or a workflow step changes meaning
- **minor** — new skill, rule, or option; existing ones keep working
- **patch** — fix or wording

`Action:` marks what a project should do after updating. `update.sh` shows the entries between the installed and the new version.

## 1.3.0

- A project that had its own workflow files before the kit can now follow it: `init.sh` leaves those files alone and lists them as `keep=` in `.sdd-kit`; `update.sh` shows what the kit changed there instead of merging.
- `init.sh` installs the `generic` profile by default instead of `flutter`. Installed projects are not affected.
- Action: pass `--profile flutter` when you install the kit into a new Flutter project.
- The kit has an MIT licence, and the README is rewritten for new users.

## 1.2.0

- New `orchestrate` skill and `scout` agent: split read-only work (audit, review, research) over a few parallel agents, with small task packets and a cost log (`orchestration-log.md`).
- New `update.sh`: brings a project to a newer kit version with a three-way merge, so the project's own edits stay.
- `traceability.sh` accepts rule IDs in function names (`test_AUTH_R004_S2_…`), for Python and similar.
- `.sdd-kit` stores the install options. `init.sh` refuses a project that already has the kit, and `--merge-new` is gone: `update.sh` covers both updating and switching profile.

## 1.1.1

- The git hook parses commands: it now blocks a bare `git push` on a protected branch, `push HEAD`, `-uf`, aliases, and `gh pr merge`, and allows commit messages that mention git commands.
- `traceability.sh` no longer counts rule IDs in comments or skipped tests.
- Action: run `bash scripts/sdd/traceability.sh`; rules may newly show as `MISSING`.

## 1.1.0

- New `choose-architecture` skill. Clean Architecture is one option instead of the fixed choice.
- Action: `sdd-task` now needs an accepted "Application architecture" entry in `DECISIONS.md`. An existing project records the structure its code already has.

## 1.0.0

- First version, extracted from a mobile project's workflow.
