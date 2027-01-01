# engineering.md — code-quality standards (Flutter)

Patterns reused across features. Behavior stays in `specs/` / `contracts/`. Agent mirror: `.claude/rules/feature-architecture.md`. `<Be>` below = a backend's name (e.g. `MainBe`).

## 1. Layers

One module per feature: `{{FEATURE_ROOT}}/<feature>/{data,domain,presentation}/`.

| Layer | May | Must not |
|---|---|---|
| presentation | BLoC, widgets, navigation | Dio, Retrofit, HTTP path strings |
| domain | DTOs, use cases, pure rules | import `package:dio` / retrofit |
| data | repository, mapper, fake, local adapters, Retrofit service | business rules that belong in domain |

Don't merge features into one shared `data/`/`domain/` unless explicitly asked.

## 1b. Lean data / domain

| Do | Don't |
|---|---|
| One Retrofit `*_service` per backend; extend it for a new endpoint | a service / remote data source / gateway per resource or per task |
| Typed request/response (`json_serializable`); small types co-located | separate files for envelope, meta, error body used in one place |
| One shared call + error mapper per backend format | clone `*Call` / `*ErrorMapper` / envelope helpers per feature |
| One path catalog per backend (`<Be>ApiPaths`) | scattered path literals; a path file per endpoint |
| Repository calls the service, then maps to DTO | a thin remote data source that only forwards one method |

## 1c. Naming

Domain words come from `GLOSSARY.md` (canonical term, never an `_Avoid_` word); their spelling in code follows the decision on code language (`D-nnn`).

Files `snake_case.dart`; types `PascalCase`. One name per role.

| Layer | Class | File / folder | Notes |
|---|---|---|---|
| Domain payload | `OrderDto` | `domain/models/*_dto.dart` | feature prefix when ambiguous |
| Domain value / enum | `OrderStatus` | `domain/models/` without `_dto` | not wire JSON |
| Transport JSON | `*Response`, `*Request` | `data/remote/` — co-locate small types | Retrofit / `fromJson` |
| Wire → domain | `OrderMapper` | `domain/mapper/` — one file per aggregate | `toDto` / `toDtoList` |
| Transport → `ErrorDto` | `<Be>ErrorMapper` | next to the shared call helper | not UX mapping |
| Repository | `FooRepository` / `FooRepositoryImpl` | `data/repository/` | |
| Use case | `FooUseCase` | `domain/usecases/` | `execute` → `FutureOrError` |
| HTTP client | `<Be>Service` | `data/remote/services/` | one per backend; never `*_api` |
| Path catalog | `<Be>ApiPaths` | one file per backend | |
| Fake | `Fake*Repository` | explicit fakes only | no silent prod fallback |

## 1d. Mandatory page components

Every page that loads data:

| # | Component | How |
|---|---|---|
| 1 | Pull to refresh | `RefreshIndicator` around the main scrollable with `AlwaysScrollableScrollPhysics`; `onRefresh` awaits the BLoC; resets to page 1; old content stays visible during refresh |
| 2 | Pagination by scroll | only when the API is paged: load `page+1` near the bottom while `page < total_pages`; append without duplicate ids; small bottom indicator; a failed next page keeps old content |
| 3 | BLoC status | enum with at least `initial`, `loading`, `success`, `failure` (extra states allowed); errors stored as code/`ErrorDto`, never server text |
| 4 | Loading & error UI | no data + loading → skeleton; no data + failure → error widget with **Retry**; failure with data → toast/banner, content stays |

Tests: BLoC transitions `initial → loading → success` and `loading → failure` (+ refresh, load more); widget test renders loading and error + Retry.

## 1e. Bloc vs Cubit and event concurrency

- **Bloc** for data pages (+ §1d). **Cubit** only for app-scope state with no data-load flow.
- Handlers that `await` use an explicit `bloc_concurrency` transformer — no manual in-flight flags.

| Transformer | Use for |
|---|---|
| `droppable()` | initial load, load more, submit, re-check on resume |
| `restartable()` | search/filter that changes fast |
| `sequential()` | order matters (save → send) |
| `concurrent()` | only truly independent events — comment why |

- After `await`, emit from the latest `state` (`state.copyWith`); check `isClosed` before emitting in a Cubit.
- Test at least one fast double event (two submits → one request).

## 2. Network (every HTTP backend)

1. One named `Dio` per backend (base URL + that backend's auth interceptor).
2. Paths only in that backend's path catalog.
3. Retrofit, typed returns, `*_service` naming, one client per backend.
4. Errors through one call wrapper + error mapper → `FutureOrError` / `ErrorDto`. In presentation, `ErrorDto` → text only via the shared error-text helper; `ErrorDto.message` is never displayed (`scripts/sdd/error_message_lint.sh`).
5. Repositories call the service; no ad-hoc `_dio.get` in features.
6. File/media hosts use a plain `Dio` with no auth interceptor — never send a token to a file host.

## 3. Special cases (non-Retrofit allowed)

Auth SDK, GPS, camera, secure storage, URL launcher, fakes — in the relevant feature's `data/`.

## 4. Fake vs remote

| Context | Policy |
|---|---|
| Production / normal flavor | repository calls remote; failure = error to UI |
| Feature without contract/API yet | explicit fake repository until remote is ready |
| Unit tests | fake repository or stubbed interface |

Silent remote→fake fallback in production is **forbidden**.

## 5. DI

Injectable + GetIt; `@module` for Dio + Retrofit clients. Detail: `.claude/rules/di.md`.

## 6. Logging and PII

No bearer/refresh/access tokens, emails, or coordinates in production logs. Repo samples are fictional; live dumps go to `reference/local/` (gitignored). Scan: `bash scripts/sdd/docs_privacy_scan.sh`.

## 6a. `*Config` — what may live in source

`DevConfig` / `ProdConfig` ship inside the binary; treat them as readable.

| Allowed (public client) | Never |
|---|---|
| public OAuth `clientId`, tenant, scopes | `client_secret`, JWTs, tokens |
| HTTPS base URLs | passwords, API keys, service-account JSON |
| redirect URI + signing-cert hash | LAN/HTTP URLs in `ProdConfig` |
| non-secret feature flags | network logging on in prod |

Prod binaries: `--obfuscate --split-debug-info=<dir outside the store listing>` + Android R8 minify/shrink (`android/app/proguard-rules.pro`); keep debug-info for crash symbolication.

## 7. Scripts

```bash
bash scripts/sdd/traceability.sh
bash scripts/sdd/forbidden_terms.sh
bash scripts/sdd/docs_privacy_scan.sh
bash scripts/sdd/error_message_lint.sh
```
