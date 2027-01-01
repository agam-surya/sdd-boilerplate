# DESIGN.md — {{PROJECT}}

The only home for visual tokens and components. Widgets use these tokens through theme code; no literals in feature widgets. Mockups: `design/` (mockup-only chrome is not the app).

## 0. Sources

Every design input and its maturity. `draft` = AI-generated or unreviewed: ideas only, nothing in it is a requirement. `approved` = the user accepted it (`D-nnn`); it is the UI reference, and differences go to `specs/<feature>/deviations.md`. Approve per screen or flow, not per file. A replaced source becomes `superseded`.

Live: <artifact slug> @ <version> <!-- the published prototype, when there is one -->

| Source | Screen / flow | Status | Notes |
|---|---|---|---|
| `design/<file>` | <screen id> | draft \| approved (D-nnn) \| superseded | <what is accepted, what is not> |

Tokens taken from a `draft` source are marked `provisional` in their table until the user approves the look.

## 1. Principles

## 2. Color tokens

| Token | Value | Use |
|---|---|---|

## 3. Typography

| Token | Size / weight / line height | Use |
|---|---|---|

## 4. Spacing, radius, sizes

| Token | Value |
|---|---|

## 5. Components

<One subsection per shared component: variants, states, tokens used.>
