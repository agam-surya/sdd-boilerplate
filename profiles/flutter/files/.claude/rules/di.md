---
paths:
  - "lib/**/*.dart"
---

# GetIt / Injectable DI

Applies when registering dependencies, services, repositories, use cases, or BLoCs. Entry: `lib/di.dart` → generated `lib/di.config.dart` (never hand-edit).

| Approach | When |
|---|---|
| Annotate the class | owned types with normal constructors (repos, use cases, mappers, BLoCs) |
| `@module` | Retrofit clients, third-party factories, async/`@preResolve`, `@Named`, custom `Dio` |

| Kind | Annotation |
|---|---|
| Infra (`Dio`, config, prefs) | `@singleton` / `@lazySingleton` |
| Repository impl | `@Singleton(as: AbstractRepo)` |
| Use case / mapper / page BLoC | `@injectable` |
| Shell / session BLoC | `@lazySingleton` (rare — name them in `architecture.md` §5) |

Modules: `lib/core/di/` for shared infra; a backend's named Dio + Retrofit client in one module per backend. One Retrofit client per backend, `*_service` naming.

After DI changes the user runs `dart run build_runner build --delete-conflicting-outputs`. Any DI change is a blind-review trigger.
