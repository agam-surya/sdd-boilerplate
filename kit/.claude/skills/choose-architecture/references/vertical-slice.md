# Vertical slice (backend)

**Use when** there are many distinct operations of differing complexity that change independently.
**Avoid when** operations share most of their rules → `hexagonal.md`; or there are only a few CRUD resources → `layered.md`.

## Layout

```
{{SRC}}/features/<area>/<operation>     request, validation, handler, response together
{{SRC}}/features/<area>/rules           rules shared inside the area, once they exist
{{SRC}}/shared/                         db, auth, errors, logging
```

Naming: an operation is verb + noun (`ApproveOrder`, `ListOrders`); one file until it is too long.

## Best practices

- Couple inside a slice, not between slices. Slices never call each other's handlers.
- Each slice picks its own means: direct SQL for a report, a domain object for a complex command.
- Commands change state; queries only read and may return exactly the shape needed. This needs no separate read database.
- Tolerate a little duplication. Extract when the same **rule** appears twice, not when code merely looks alike.
- Cross-cutting concerns (auth, logging, transactions) go in middleware, not copied into slices.
- A mediator library is optional; plain functions work.

**Tests:** one integration suite per slice, named by rule ID; unit for extracted rules.
**Import check:** `features/<a>/<x>` doesn't import `features/<a>/<y>`.
**Revisit when** a change regularly touches many slices, or areas need enforced borders → `modular-monolith.md`.

Source: [Vertical Slice Architecture](https://www.jimmybogard.com/vertical-slice-architecture/)
