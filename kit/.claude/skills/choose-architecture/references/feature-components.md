# Feature-based components (web frontend)

**Use when** building a web UI with a component framework.
**Avoid when** it is a handful of pages: the framework's default folders are enough.

## Layout

```
{{SRC}}/
  app/                     routes, providers, page composition
  features/<feature>/      components/ api/ hooks/ types/ — only the ones needed
  components/ hooks/ lib/  shared, knows no feature
```

Imports go one way: shared → features → app. Features don't import each other; `app/` composes them. With file-based routing (Next, Nuxt, SvelteKit), route files stay thin and call into `features/`.

Naming: components `PascalCase`, hooks `use*`, request functions by action (`getOrders`).

## Best practices

- Server data lives in the query/cache library or the framework's loader, never copied into a global store.
- State sits as close as possible to its use: component → feature → global (session, theme). Filters and paging go in the URL.
- Calculations are plain functions outside components.
- One API client; validate responses at the boundary.
- Move code to shared on its second real use, not in advance.
- With server components: server by default, client only for interaction; secrets never reach client code.
- Import files directly instead of through barrel files when the bundler suffers from them.

**Tests:** unit for plain functions; component tests through what the user sees, with the network mocked; a few end-to-end for critical flows.
**Import check:** ESLint `import/no-restricted-paths` for cross-feature and upward imports.
**Revisit when** features constantly need each other (wrong boundaries), or client rules become heavy → a pure rule module in that feature.

Source: [bulletproof-react, project structure](https://github.com/alan2207/bulletproof-react/blob/master/docs/project-structure.md)
