# Modular monolith (system shape)

**Use when** there are several business areas and one deployable is enough. Each module has its own code structure (axis A).
**Avoid when** there is one small domain: modules would only add ceremony.

## Layout

```
{{SRC}}/modules/<module>/
  api          the only part others may import: functions, types, events
  internal/    structure chosen on axis A
{{SRC}}/shared/   technical only: db connection, logging, auth
```

## Best practices

- Split by business capability, not by technical layer or by table.
- Talk through a module's `api` or its events; never import `internal/`.
- Each module owns its tables (schema or prefix). No cross-module joins or writes; ask the owner or keep a read copy.
- No cycles between modules. A cycle means wrong borders or a missing event.
- Keep a transaction within one module. Across modules: events with an outbox (`event-driven.md`).
- No business rules in `shared/`.
- Start with few modules; merging is easier than living with a wrong split.

**Tests:** each module through its `api`; a few flows across modules.
**Import check:** enforced in CI (dependency-cruiser, ArchUnit, import-linter, Go `internal/`), otherwise borders erode.
**Revisit when** one module needs its own deploy rhythm or scaling → extract that one only.

Sources: [Monolith First](https://martinfowler.com/bliki/MonolithFirst.html) · [Modular Monolith: A Primer](https://www.kamilgrzybek.com/blog/posts/modular-monolith-primer)
