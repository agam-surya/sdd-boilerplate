---
paths:
  - "assets/dummy/**"
  - "**/fake_*.dart"
---

# Dummy data

Applies when adding or changing mock, fake, or seed data.

A dummy catalog is a JSON file in `assets/dummy/`, listed in `pubspec.yaml`. No seed rows in a repository, bloc, or `const` list.

Envelope: `{ "success": true, "data": [] }` — `data` is a list, or one object for a single record. Extra fields sit beside `data`. Match the backend envelope in `{{DOCS}}/contracts/README.md` once it exists.

Load path: response `fromJson` → mapper `toDto` → `@lazySingleton` fake that `rootBundle.loadString`s the asset. The repository loads on first read and keeps an in-memory copy when later calls mutate the list.

Relative dates use offsets in JSON (`daysAgo`, `hour`, `minute`); the repository converts. Fixed dates stay `yyyy-MM-dd`.

Device fakes (GPS, biometric, permission, launchers, auth) are not catalogs — leave those in code. Seed data is fictional only (no real names/emails/IDs/phones).
