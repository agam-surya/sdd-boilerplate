# engineering.md — code-quality standards

Stack-neutral skeleton. A stack profile (e.g. `profiles/flutter`) replaces this file with a filled-in version.

## 1. Layers

| Layer | Holds | Must not |
|---|---|---|
| `domain/` | models, use cases, pure rules | import transport/HTTP/SDK types |
| `data/` | repository impl, client calls, mappers, fakes | contain UI |
| `presentation/` | state holders, screens, widgets | call HTTP or know paths |

## 1b. Lean files

Prefer few files. No remote data source / gateway / envelope / error-body file per resource. New endpoint → extend the existing backend client + repository.

## 1c. Naming

Domain words come from `GLOSSARY.md` (canonical term, never an `_Avoid_` word); their spelling in code follows the decision on code language (`D-nnn`).

| Kind | Name |
|---|---|
| Domain model | `*Dto` (value/enum without suffix) |
| Transport | `*Response` / `*Request` |
| Wire → domain | `*Mapper` (one per aggregate) |
| Repository | `*Repository` / `*RepositoryImpl` |
| Use case | `*UseCase.execute` |
| HTTP client | `*Service` (one per backend) |

## 1d. Mandatory page components

Pull to refresh · pagination on scroll (when paged) · state `initial`/`loading`/`success`/`failure` · loading + error/retry widget.

## 2. Network

One client per backend · one path catalog per backend · one shared call + error mapper per backend · timeouts set.

## 3. Fake vs remote

Fakes read `contracts/fixtures/*.json`. The choice fake/remote is explicit per flavor/config; never a silent remote→fake fallback in production.

## 4. Logging and PII

No tokens, auth headers, coordinates, emails in production logs.

## 5. Config in source

Allowed: public client IDs, HTTPS base URLs, non-secret flags. Never: secrets, passwords, service-account keys.

## 6. Scripts

`scripts/sdd/` — see `testing.md` §4.
