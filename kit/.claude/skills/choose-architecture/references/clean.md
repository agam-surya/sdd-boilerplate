# Clean Architecture

**Use when** business rules are many, interact, must work offline, or are reused across screens, and the product is long-lived.
**Avoid when** the app mostly shows and edits server data: use cases that only forward a call are pure overhead → `mvvm.md` or `layered.md`.

**Structure, naming, and best practices:** the installed files are the only home; don't restate or change them here.

- `{{DOCS}}/engineering.md` §1–1c (and the rest of that file)
- `.claude/rules/feature-architecture.md` and `di.md`, when the profile installs them

**Revisit when** most use cases only forward to a repository.
