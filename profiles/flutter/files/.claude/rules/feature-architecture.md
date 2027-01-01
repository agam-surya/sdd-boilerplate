---
paths:
  - "lib/**/*.dart"
---

# Feature architecture — lean Clean Architecture

Detail: `{{DOCS}}/engineering.md`, `architecture.md`.

## Layout

- Each feature: `{{FEATURE_ROOT}}/<feature>/{data,domain,presentation}/`.
- Don't merge features into one shared `data/` / `domain/`, and don't move feature folders, unless explicitly asked.

## Lean files

- Prefer **few files**. Don't split one type/helper/endpoint into its own file.
- **No** remote data source / gateway / envelope / meta / error_body per resource or per task.
- New endpoint: **extend** the existing `*_service` + repository.

## Data / remote

- **One** Retrofit `*_service` per backend (not per resource); never `*_api`.
- Typed models (`json_serializable` / `fromJson`) whenever possible.
- One path catalog per backend (`<Be>ApiPaths`) — no scattered literals.
- Errors: the shared call + error mapper per backend (`<be>Call` / `<Be>ErrorMapper`). **Never** clone them per feature.
- Repository calls the service; wire→domain mapping in the mapper.

## Domain / presentation

- Domain: DTOs, use cases (`*UseCase.execute` → `FutureOrError`), pure rules — no Dio/Retrofit imports.
- Presentation: BLoC, widgets, navigation — no Dio / HTTP paths.

## Naming

`*Dto` (value/enum without suffix) · `*Response` / `*Request` · `*Mapper` (one per aggregate) · `*Repository` / `*RepositoryImpl` · `*UseCase` · `*Service`. Full table: `engineering.md` §1c.

## Special cases (non-Retrofit allowed)

Auth SDK, GPS, camera, secure storage, URL launcher, fakes — in the relevant feature's `data/`. No silent remote→fake fallback in production.
