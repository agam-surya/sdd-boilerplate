# MVVM (client apps: UI layer + data layer)

**Use when** a mobile or desktop app mainly shows, edits, and submits data.
**Avoid when** view models fill up with rules or repeat each other's logic → add a domain layer for those features, or `clean.md`.

## Layout

```
{{SRC}}/
  ui/core/                 shared widgets, theme
  ui/<feature>/            view + view model
  data/repositories/       one per data type, source of truth
  data/services/           API clients, device plugins
  models/                  immutable app models
```

Feature-first also works (`<feature>/{ui,data}/`); choose one and keep it.

| Part | Holds | Must not |
|---|---|---|
| View | layout, animation, simple show/hide | business logic, I/O |
| View model (or BLoC, Cubit, store) | UI state, user commands | import widgets, call services directly |
| Repository | fetch, cache, map, retry | know about views or other repositories |
| Service | one wrapper per external source, stateless | rules |

Naming: `HomeScreen`, `HomeViewModel`, `UserRepository`, `<Backend>Service`.

## Best practices

- Data flows one way: repository → view model → view; events go back as method calls.
- State is immutable and covers loading, data, empty, and failure.
- Inject dependencies through constructors; repositories are abstract so that tests use fakes.
- Separate API and app models only when their shapes really differ.
- Pure rules are plain functions beside the model, not methods on a view.
- Add a use case only for logic that is complex or used by several view models.

**Tests:** unit for view model, repository, and service with fakes; widget tests for views, routing, and wiring.
**Import check:** `ui/` never imports `data/services/`; `data/` never imports `ui/`.
**Revisit when** several view models share rules, or one needs many repositories.

Sources: [Flutter recommendations](https://docs.flutter.dev/app-architecture/recommendations) · [Flutter guide](https://docs.flutter.dev/app-architecture/guide) · [Android recommendations](https://developer.android.com/topic/architecture/recommendations)
