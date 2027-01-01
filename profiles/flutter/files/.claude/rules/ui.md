---
paths:
  - "**/presentation/**/*.dart"
  - "**/common_ui/**/*.dart"
  - "**/theme/**/*.dart"
  - "lib/l10n/*.arb"
---

# UI

Applies when building or changing screens and widgets.

- New/changed UI: agree a wireframe with the user first (layout, token colors/sizes, states) before coding.
- Colors, sizes, radii, text styles only from `{{DOCS}}/DESIGN.md` tokens via the theme code (or feature-private dimens next to the feature). No literals in feature widgets. Promote to shared only when a second screen reuses it.
- Prefer existing shared widgets over new one-offs.
- All user-facing strings via ARB; add every key to every locale file in `lib/l10n/`.
- Language switch must not wipe scroll position or form contents.
- Business errors mapped from **codes**, never server text (`scripts/sdd/error_message_lint.sh`).
- Data pages: pull to refresh, pagination on scroll (when paged), BLoC status `initial`/`loading`/`success`/`failure`, loading + error/Retry widgets (`engineering.md` §1d). Exempt from refresh/pagination: pages with no data load (splash, login, pure forms).
- Mockup-only chrome (device frame, side panels, demo buttons, dummy identities) is not the app.
- New/changed screens need a layout smoke test (3 phone sizes + text scale 1.3, no overflow, no PNG); golden PNGs only per constitution §7.4.
- Accessibility: tap targets ≥ 48dp, semantics labels on icon-only buttons.
