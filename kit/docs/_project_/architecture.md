# architecture.md — code conventions of {{PROJECT}}

Structure rules and naming: `engineering.md`. This file holds the **map**: where things live and how session/errors flow.

## 1. Feature structure

<Layout of the chosen architecture (`DECISIONS.md` "Application architecture"), filled in by `choose-architecture`.> Layers and naming: `engineering.md` §1.

## 2. Design system and i18n

Tokens: `DESIGN.md` → theme code. Strings: i18n files.

## 3. Shell and routing

<App shell, router, deep links.>

## 4. Session and credentials

<Where the session lives, which interceptor attaches credentials, what 401/403 do.>

## 5. Cross-screen state

## 6. Loading, error, empty

## 7. Network

<Backends, base URLs per flavor (no secrets), timeouts.>

## 8. Feature map (prefix → folder)

Used by `sdd-task` to find a feature from a task/rule ID.

| Prefix | Folder | Spec |
|---|---|---|
| `AUTH` | `{{FEATURE_ROOT}}/auth/` | `specs/auth/` |
