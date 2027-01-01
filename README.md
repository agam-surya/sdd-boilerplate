<div align="center">

# sdd-boilerplate

### Your coding agent says "done". This kit asks for the evidence.

**A Spec-Driven Development workflow for Claude Code, with checks that don't take the agent's word for it.**

[![Release](https://img.shields.io/github/v/tag/agam-surya/sdd-boilerplate?style=for-the-badge&label=release&color=2563eb)](CHANGELOG.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)
[![Made for Claude Code](https://img.shields.io/badge/Made_for-Claude_Code-d97757?style=for-the-badge)](https://claude.com/claude-code)
[![Shell: Bash](https://img.shields.io/badge/Shell-Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](init.sh)

[The story](#a-familiar-afternoon) · [What's different](#what-makes-it-different) · [Quick start](#quick-start) · [How it works](#how-it-works) · [What you get](#what-you-get) · [Changelog](CHANGELOG.md)

</div>

---

## A familiar afternoon

You ask your agent for a login screen. Twenty minutes later: *"Done. All tests pass."* The code is clean and the demo works. You move on.

A week later someone asks why an account locks after five attempts. Who decided five? You search the code, then the commits. The answer was in a chat you closed. Perhaps you said it. Perhaps the agent picked a sensible number and never mentioned it.

Then you open the test for the lockout. It is there, with the right name. It is also skipped.

Nobody lied to you. The agent filled a gap, as it does when nothing tells it to stop, and "all tests pass" was true.

**Now the same afternoon with the kit.** The lockout is a rule with an ID, and the spec says where it came from. Before you accept "done", one script compares the specs with the tests:

```console
$ bash scripts/sdd/traceability.sh
MISSING test for AUTH-R004 (status=ready) — only in a comment or skipped test: test/a.test.ts:1
DRAFT-ONLY AUTH-R005 is ready but its Source is only DRAFT — confirm with the user (USER / D-nnn) or set it back to proposed
MISSING test for AUTH-R005 (status=ready)
---
Covered: 0  Missing: 2  Skipped (not ready/done): 0  Draft-only ready: 1
```

That is real output. The first line caught the skipped test. The second caught a rule that **the agent proposed and nobody approved**.

## What makes it different

A better prompt asks the agent to behave. This kit also checks some of what it did, with plain shell scripts that you can read.

**1. It knows who decided.** Every rule names its source: you, a recorded decision, or a draft. An AI mockup or proposal stays a draft until you approve it. Mark a draft-only rule as ready, and the check fails.

**2. A skipped test is not a test.** Rule IDs link the spec to the tests. An ID in a comment doesn't count as coverage, and neither does one in an unconditionally skipped test (recognized in Dart, JavaScript, TypeScript, and Python).

**3. It stops the command, not just the intention.** Before Claude Code runs a Bash command, a hook looks for dangerous git operations. It reads the command's words, so it blocks the push but not a commit message that mentions one:

```console
git push --force    →  BLOCKED by .claude/hooks/block-dangerous-git.sh: force/mirror/delete push.
gh pr merge 12      →  BLOCKED by .claude/hooks/block-dangerous-git.sh: gh pr merge; merging is the user's step.
```

**4. You can make it yours and still update it.** Edit any rule or skill. `update.sh` merges the new kit version with your edits, three ways, as git does. On a conflict your file is left alone.

**5. It watches its own weight.** Workflow kits tend to grow until the instructions crowd out the work. Here the text loaded in every session has a budget, 15,000 bytes by default, and a script fails when it is exceeded.

### How it compares

[Spec Kit](https://github.com/github/spec-kit), [OpenSpec](https://github.com/Fission-AI/OpenSpec), and [BMad Method](https://github.com/bmad-code-org/BMAD-METHOD) also put specs before code. They are larger projects and work with many coding agents. This kit is narrower on purpose: one agent, and more effort on checking the result.

| If you want | Look at |
| --- | --- |
| One process across many coding agents, with extensions and presets | **Spec Kit** |
| A light spec layer with no rigid phase gates | **OpenSpec** |
| Specialist agents that coach you from idea to delivery | **BMad Method** |
| Claude Code, with specs checked against tests, a git guard, and updates that merge with your edits | **this kit** |

<details>
<summary>What happens to your edits when the workflow files are updated</summary>

From each project's documentation, read in January 2027. Check the links for the current behavior.

| Project | A workflow file that you edited |
| --- | --- |
| Spec Kit | The integration upgrade detects the edit and stops, so you can inspect it or use `--force` ([upgrade guide](https://github.com/github/spec-kit/blob/main/docs/upgrade.md)) |
| OpenSpec | Generated files belong to OpenSpec, and it advises keeping your own instructions elsewhere ([CLI reference](https://github.com/Fission-AI/OpenSpec/blob/main/docs/cli.md)) |
| BMad Method | Customizations live in a separate folder, `_bmad/custom/`, and are kept across updates ([README](https://github.com/bmad-code-org/BMAD-METHOD)) |
| This kit | You edit the file itself; the update merges it three ways |

</details>

### Is it for you?

**A good fit** when you build with Claude Code, the project will outlive this week, and you are the one who answers for the result. It also suits people working without a designer or analyst: the [prototype profile](#two-phases) lets you approve screens before there is an app.

**Not a good fit** for a throwaway script, for a team that uses several coding agents, or if you don't want to write requirements down. The process costs time. For small changes there is a light mode that skips most of it.

## Quick start

You need [Claude Code](https://claude.com/claude-code), `git`, `bash`, `perl`, [`jq`](https://jqlang.org), and [`rg`](https://github.com/BurntSushi/ripgrep) (ripgrep).

**1. Get the kit.** Keep the checkout: updates are run from it.

```bash
git clone https://github.com/agam-surya/sdd-boilerplate.git
```

**2. Install it into your project.** The kit adds workflow files, not app code, so create the app with its own tool first. This example is for a TypeScript project; the commands are the ones your project uses for linting and testing.

```bash
./sdd-boilerplate/init.sh /path/to/my-app --name "My App" --profile generic \
  --analyze "npm run lint" --test "npx jest" --src src --test-glob "*.test.ts"
```

Your existing files are not overwritten. Add `--dry-run` to see the list of files first.

**3. Check the result.**

```bash
cd /path/to/my-app
bash scripts/sdd/context_budget.sh && bash scripts/sdd/traceability.sh
```

The first script prints `OK context budget`, the second `No specs yet`.

**4. Fill in the product summary** at the top of `CLAUDE.md` and in `docs/my-app/product.md`, and review `scripts/sdd/sdd.conf`.

**5. Open Claude Code in the project and say what you want.** You don't need slash commands; Claude picks the skill from the request.

```text
Start a new feature: login
Choose the architecture
Implement AUTH-T01
```

> [!NOTE]
> The kit is written in English, with a few Indonesian words: the installer's closing hints, one trigger phrase (`kerjakan` = "work on"), and the name of the light mode, `hemat` ("economical"). English requests work.

<details>
<summary>All <code>init.sh</code> options</summary>

| Option | Meaning | Default |
| --- | --- | --- |
| `--name <text>` | Project display name | required |
| `--profile <p>` | `generic`, `prototype`, or `flutter` | `generic` |
| `--slug <slug>` | Docs folder name, `docs/<slug>` | from the name |
| `--package <name>` | Code package name | slug with underscores |
| `--analyze <cmd>` | Lint or analyze command | from the profile |
| `--test <cmd>` | Test command for selected files | from the profile |
| `--run <cmd>` | Run command | from the profile |
| `--src <dir>` | Source folder | from the profile |
| `--testdir <dir>` | Test folder | from the profile |
| `--test-glob <glob>` | Which files count as tests | from the profile |
| `--feature-root <dir>` | Folder that holds the features | from the profile |
| `--dry-run` | Show what would be written, change nothing | off |
| `--force` | Overwrite files that already exist | off |

The `generic` profile has placeholder commands, so pass at least `--analyze` and `--test`.

</details>

## How it works

```mermaid
flowchart TD
    A["Clarify<br/>ask only what blocks the work"] --> B["Specify<br/>rules with IDs in spec.md"]
    B --> C["Choose architecture<br/>once per project"]
    C --> D["Plan tasks<br/>at most 3 MUST rules each"]
    D --> E["Implement<br/>tests first, named by rule ID"]
    E --> F["Verify<br/>checklist and scripts"]
    F --> G{"Large or<br/>risky change?"}
    G -- yes --> H["Blind review<br/>by a separate agent"]
    H -- blockers --> E
    H -- pass --> I["Commit<br/>after you say yes"]
    G -- no --> I
    I --> J["Pull request<br/>you merge"]
    J -- next task --> E
```

A rule is one testable sentence. Its ID links the spec, the task, and the test:

```text
spec.md   | `AUTH-R004` | MUST | Five failed logins lock the account for 15 minutes. | USER | ready |
test      test('AUTH-R004.S1 locks the account after five failed logins', ...)
```

Months later, searching for `AUTH-R004` finds the rule, who decided it, and the test.

### Principles

| Principle | In practice |
| --- | --- |
| **One fact, one home** | Decisions only in `DECISIONS.md`, domain terms only in `GLOSSARY.md`, behavior only in specs. Other docs link by ID. |
| **Ask, don't guess** | A missing or conflicting rule stops the work. Questions that don't block it become stated defaults. |
| **Drafts are hypotheses** | An AI mockup or proposal is a draft until you approve it. `traceability.sh` fails when a rule is marked ready with only a draft as its source. |
| **Scripts over reminders** | What can be checked by a hook or a script is not left to an instruction. |
| **Checks fail loudly** | A check that misses a required tool exits with an error; it never prints OK. |
| **Small context** | Always-loaded text has a budget (15,000 bytes by default). Procedures live in skills that load when needed. |

### What is enforced, and what is not

The hook and the scripts are mechanical. The rest is instruction that Claude is asked to follow, and a model can miss an instruction.

- The **git hook** checks the Bash commands that Claude Code runs. It can't see inside script files, and it doesn't apply to your own terminal. Use branch protection on your git host as the real boundary.
- **`traceability.sh`** checks that a live test *names* a rule. It can't tell whether the test is good. Missing tests are reported; add `--strict` to make them fail.
- **The scripts are not run for you** in CI. Claude runs them during `verify`, and you can add them to your pipeline.

## What you get

| Path | What it is | When it loads |
| --- | --- | --- |
| `CLAUDE.md` | Working modes, skill triggers, commands | every session |
| `docs/<slug>/constitution.md` | Rules that rarely change: docs, architecture, security, UI, quality | every session |
| `docs/<slug>/` | Decisions, glossary, product, design, testing, roadmap, specs, contracts, templates | on demand |
| `.claude/skills/` | 13 skills, listed below | when needed |
| `.claude/agents/` | `blind-reviewer` and the read-only `scout` | when a skill starts them |
| `.claude/hooks/` | The git guard | before every Bash command |
| `.claude/settings.json` | Permissions and three hooks | every session |
| `scripts/sdd/` | The checks and their settings, `sdd.conf` | when run |
| `.sdd-kit` | Installed version and options, used by `update.sh` | when updating |

<details>
<summary><strong>Skills</strong> (13)</summary>

| Skill | Use |
| --- | --- |
| `grilling` | Turn a vague requirement into decisions, asking only the questions that block the work |
| `to-questionnaire` | Prepare questions for someone outside the chat |
| `domain-modeling` | Settle what a domain term means and record it in the glossary |
| `new-feature` | Create a feature's spec, plan, and tasks |
| `choose-architecture` | Recommend an architecture from the product's facts, with a runner-up |
| `sdd-task` | Implement one task from spec to summary, tests first |
| `verify` | Run the checklist and the checks after a change |
| `blind-review` | Review a diff with an agent that hasn't seen the implementation reasoning |
| `commit` | Propose a branch and a commit, and wait for your yes |
| `diagnosing-bugs` | Work through a bug whose cause is unknown |
| `orchestrate` | Split a large read-only job over at most three parallel agents at a time |
| `handoff` | Write a handoff document for a fresh chat |
| `retro` | Review the workflow itself |

</details>

<details>
<summary><strong>Checks</strong> in <code>scripts/sdd/</code></summary>

| Script | What it does |
| --- | --- |
| `traceability.sh` | Lists MUST rules marked `ready` or `done` that no live test names. IDs in comments and unconditionally skipped tests don't count. |
| `docs_privacy_scan.sh` | Fails on private keys, common secret shapes, live-looking JWTs, and your own list of banned strings in docs and tests |
| `forbidden_terms.sh` | Fails when a product term you ruled out appears in docs or source |
| `context_budget.sh` | Fails when always-loaded text is over budget; also runs when a session starts |
| `doc_usage.sh` | Shows which docs the agent reads, and which nobody read |

</details>

<details>
<summary><strong>Git guard</strong>: what the hook blocks</summary>

- `git reset --hard`, `git clean -f`, force-deleting a branch, discarding all working-tree changes
- force, mirror, and delete pushes, and pushing every branch at once
- pushing to, merging into, or rebasing a protected branch (`main` and `dev` by default)
- committing directly on `main`
- `gh pr merge`

It reads the command's words, so a commit message that mentions `git push --force` is not blocked. Set the branches in `scripts/sdd/sdd.conf`.

</details>

<details>
<summary><strong>Architectures</strong> that <code>choose-architecture</code> can weigh</summary>

MVVM, Clean Architecture, feature-based components, simple layered, vertical slice, hexagonal, and pipeline. For backends also modular monolith, microservices, and event-driven. Each has a reference page with best practices.

After you approve one, it is recorded as decision `D-003` in `DECISIONS.md` and applied to the structure docs. `sdd-task` is told not to write app code before that. The structure text that the kit installs describes Clean Architecture. It is a starting point, not a decision.

</details>

## Profiles

| Profile | For | Adds to the base kit |
| --- | --- | --- |
| `generic` (default) | Any stack | Nothing. You pass your own commands. |
| `prototype` | The design phase, before there is an app | A skill, a rule, and a check for an interactive HTML prototype published as a Claude artifact |
| `flutter` | Flutter apps | Path-scoped rules, a Flutter `engineering.md` (BLoC, Retrofit, dependency injection), the skills `security-flutter` and `senior-flutter-review`, and a check for raw error messages |

Publishing a prototype needs a Claude Code setup that can publish artifacts.

```bash
# Prototype first, before there is an app
mkdir my-app && (cd my-app && git init)
./sdd-boilerplate/init.sh my-app --name "My App" --profile prototype
```

You can also [add your own profile](#developing-the-kit).

### Two phases

When there is no designer or analyst, you are the approver, and an approved prototype takes the place of a reviewed design file.

```mermaid
flowchart LR
    subgraph Design["Design: prototype profile"]
        A["Specs"] --> B["Prototype<br/>as a Claude artifact"]
        B --> C["Feedback in<br/>artifact comments"]
        C --> B
        C --> D["You approve<br/>each screen"]
    end
    subgraph Build["Build: app profile"]
        E["Tests first"] --> F["Code"] --> G["Verify"] --> H["Pull request"]
    end
    D -- "recorded as a decision" --> E
```

<details>
<summary>Switch from prototype to app in the same repository</summary>

Docs, IDs, and history carry over.

1. Create the app in this folder with its own tool.
2. Commit, then preview and run the switch:

   ```bash
   /path/to/sdd-boilerplate/update.sh . --profile generic --analyze "npm run lint" --test "npx jest" --check
   /path/to/sdd-boilerplate/update.sh . --profile generic --analyze "npm run lint" --test "npx jest"
   ```

3. Merge any `.sdd-new` file and delete the copy. Keep `prototype/` as the visual reference.

Your decisions, product, design, glossary, and specs are not changed. The prototype skill and rule stay.

</details>

## Updating a project

```bash
cd /path/to/sdd-boilerplate && git pull --tags
./update.sh /path/to/my-app --check     # preview: changelog and what happens to each file
./update.sh /path/to/my-app             # apply, then review with git diff and commit
```

Each file is merged three ways: the kit version you installed, your project, and the new kit version.

| Who changed the file | Result |
| --- | --- |
| Only the kit | Updated |
| Only you | Left alone |
| Both, without a conflict | Merged |
| Both, with a conflict | Your file is left alone; the merge is written next to it as `<file>.sdd-new` |

Files to be changed must be committed first, so git is your undo. Commit `.sdd-kit` too: it records the version and the options.

<details>
<summary>A project that already has its own <code>CLAUDE.md</code>, rules, or skills</summary>

Run `init.sh` in it. It adds what is missing, leaves your files alone, and lists the kit files that differ from yours as `keep=<path>` in `.sdd-kit`.

`update.sh` never changes a kept file; it shows what the kit changed there. To let a file follow the kit again, merge the kit's text into it and delete its `keep=` line. A kit file you delete stays deleted.

</details>

## Customizing

| To change | Edit |
| --- | --- |
| Protected branches | `scripts/sdd/sdd.conf` |
| Context budget | `CONTEXT_BUDGET_BYTES` in `sdd.conf` |
| Forbidden product terms | `FORBIDDEN_TERMS` in `sdd.conf`, and constitution §9 |
| Names and IDs that must never be committed | `scripts/sdd/privacy-banned.local.txt` (ignored by git, one per line) |
| Commit scopes | `.claude/skills/commit/SKILL.md` |
| Stack commands | `CLAUDE.md` §Commands and `.claude/settings.json` |

## Developing the kit

```bash
bash tests/run.sh
```

The tests cover the git hook, `traceability.sh`, `update.sh`, and the version number. They are not installed into projects.

<details>
<summary>Add a profile</summary>

Create `profiles/<name>/profile.conf` with `P_ANALYZE`, `P_TEST`, `P_RUN`, `P_SRC`, `P_TESTDIR`, `P_TEST_GLOB`, and `P_FEATURE_ROOT`. Optional:

- `CLAUDE.stack.md` is inserted into `CLAUDE.md`.
- `files/` mirrors the target layout. `files/docs/_project_/…` becomes `docs/<slug>/…`.

</details>

<details>
<summary>Release a version</summary>

1. Add a `CHANGELOG.md` entry, with `Action:` when projects must do something, and set `VERSION` to the same number.
2. Run `bash tests/run.sh`. It also fails when released files changed without a new version.
3. Commit, create an annotated tag (`git tag -a v1.2.3 -m v1.2.3`), and push with `git push --follow-tags`.

Never move a published tag: projects use it as their merge base.

</details>

## License

[MIT](LICENSE) © 2026 Agam Surya Armanda

Parts of the kit are adapted from other MIT-licensed work, and their notices are installed with it:

| Source | Used in | Notice |
| --- | --- | --- |
| [mattpocock/skills](https://github.com/mattpocock/skills) © 2026 Matt Pocock | The git hook and the skills `grilling`, `domain-modeling`, `to-questionnaire`, `diagnosing-bugs`, `handoff` | [LICENSE-mattpocock-skills](kit/.claude/skills/LICENSE-mattpocock-skills) |
| [vudovn/ag-kit](https://github.com/vudovn/ag-kit) © 2026 VUDOVN | The selection logic in `choose-architecture` | [LICENSE-ag-kit](kit/.claude/skills/choose-architecture/LICENSE-ag-kit) |
