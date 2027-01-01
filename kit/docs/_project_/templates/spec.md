# <Feature> — spec

Prefix: `<PREFIX>` · Status: draft | ready | in-progress | done
Design screens: <ids from DESIGN.md §Sources> · Depends on: <features> · Data source: fake | api (<contracts/ file>)

## 1. Goal and scope

One-sentence goal.

**Out of scope:** …

## 2. Rules

| ID | Pri | Statement | Source | Status |
|---|---|---|---|---|
| `<PREFIX>-R001` | MUST | One testable sentence. | USER / D-nnn / DRAFT | proposed |

Status: `proposed` · `ready` · `blocked(Q-nnn)` · `done` · `removed`. Removed rules stay listed as `removed`.

Source: `USER` (the user stated or confirmed it) · `D-nnn` (recorded decision) · `DRAFT` (only from a draft source: AI mockup, AI proposal, unconfirmed notes). A rule whose only source is `DRAFT` stays `proposed`; `traceability.sh` fails on `ready`/`done` + `DRAFT`.

## 3. Scenarios

Only for MUST rules that branch (validation, status, errors).

### <PREFIX>-R001
- **S1** Given … — When … — Then …
- **S2** Given … — When … — Then …

## 4. States and errors

| State | Display / behavior |
|---|---|
| Loading | |
| Empty | |
| Error (validation / upstream / unknown) | |
| Offline | |
| Permission denied (if relevant) | |
| 401 / 403 | per `architecture.md` §4 |

## 5. Data

Link `contracts/<endpoint>.md` and fixtures. If the feature uses a fake, name the fixture it reads.

## 6. New i18n keys

| Key | <locale 1> | <locale 2> |
|---|---|---|

## 7. Deviations

See [`deviations.md`](deviations.md) (create on first deviation; IDs only).

<!-- One fact, one home: open questions only in DECISIONS.md, history and dates only in git log. A `blocked(Q-nnn)` status already links its question. -->
