# <Feature> — plan

Spec: `spec.md` · Conventions: `architecture.md`, `engineering.md`, `constitution.md` (don't repeat them here).

Use the parts of the chosen architecture (`engineering.md` §1); drop a section that it or this feature doesn't have.

## 1. Data models

| Name | Attributes | Source |
|---|---|---|

## 2. Data access and integrations

| Interface / client | Real implementation | Fake (fixture) |
|---|---|---|

## 3. Operations and business rules

| Operation (use case, handler, view-model command, step) | Rules satisfied | Note |
|---|---|---|

Business rules are pure code with no I/O or framework dependency.

## 4. State and presentation

State holders, states, screens, shared widgets reused.

## 5. Dependencies

Other features, new packages (ask before adding), platform permissions.

## 6. Risks and technical questions

Only ones specific to this feature. Product questions → `DECISIONS.md`.

## 7. Test strategy

| Kind | Coverage | Rule IDs |
|---|---|---|
| Rule unit | | |
| Widget / component | | |
| Layout smoke | | |
| Contract (fixture) | | |
