# Simple layered (backend)

**Use when** a small service is mostly CRUD on one database.
**Avoid when** services grow into large classes that every feature touches → `vertical-slice.md`; rules become rich → `hexagonal.md`.

## Layout

```
{{SRC}}/<resource>/
  <resource>.routes     HTTP: parse, authorize, status codes
  <resource>.service    operation + transaction
  <resource>.queries    data access, only when queries are reused or complex
{{SRC}}/shared/         db, config, errors, auth
```

Calls go down only: routes → service → data. Use the framework's own names (controller, view, handler).

## Best practices

- Write each operation as a straightforward procedure (transaction script); use the ORM directly for simple CRUD.
- No interface with a single implementation and no pass-through layer. A route may call the ORM for a trivial read.
- Validate input once, at the edge; the service trusts typed input.
- One transaction per operation, opened in the service; no remote calls inside it.
- Authorization is checked on the server for every operation, including ownership of the record.
- Never return ORM entities directly; select the response fields.
- One error-to-response mapper.

**Tests:** mostly integration, through HTTP with a real test database; unit for calculations.
**Import check:** services don't import HTTP types.
**Revisit when** a service file has several unrelated reasons to change.

Source: [Transaction Script](https://martinfowler.com/eaaCatalog/transactionScript.html)
