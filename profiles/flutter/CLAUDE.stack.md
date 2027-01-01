## Stack notes (Flutter)

- Package `{{PACKAGE}}`; imports use `package:{{PACKAGE}}/...`. Features in `{{FEATURE_ROOT}}/<feature>/`. Path-scoped rules: `feature-architecture`, `di`, `ui`, `dummy-data`.
- `dart run build_runner build --delete-conflicting-outputs` after Retrofit / injectable / json_serializable changes — the **user** runs it (it hangs in the agent sandbox); ask once after all edits. Never hand-edit `*.g.dart` / `lib/di.config.dart`.
- Extra skills: `security-flutter` (auth, session, tokens, storage, logging, network, permissions, release) · `senior-flutter-review` (review, refactor, tech debt, `CQ-Tnn`). Extra gate: `bash scripts/sdd/error_message_lint.sh`.
- iOS/Android release builds: the user runs them per `runbooks/`; the agent doesn't run platform builds on a dirty tree.
