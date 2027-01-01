# Hexagonal (ports and adapters)

**Use when** a rich rule core must run without its database, UI, or vendors, or has several or swappable integrations.
**Avoid when** the core is CRUD: ports would only mirror tables → `layered.md`.

## Layout

```
{{SRC}}/<area>/
  core/           rules, operations, and the ports they need
  adapters/in/    HTTP, CLI, queue consumer
  adapters/out/   database, payment, mail
{{SRC}}/main      wiring
```

Dependencies point inward: adapters know the core, the core knows no adapter.

Naming: ports by purpose in domain words (`PaymentGateway`, `OrderStore`); adapters by technology (`StripePaymentGateway`).

## Best practices

- The core owns its ports, shaped by what it needs, not by what the vendor offers.
- Add a port only for real I/O or a real variation: database, vendor, clock, random. Not for pure code.
- Translate vendor types and errors in the adapter; they never reach the core.
- Objects guard their own invariants; an invalid state can't be constructed.
- Transactions are controlled by the operation, implemented by an adapter.
- Timeouts, retries, and circuit breaking live in outbound adapters.

**Tests:** core through its operations with in-memory adapters; each outbound adapter against the real thing or a container; the same contract tests for the fake and the real adapter.
**Import check:** `core/` imports nothing from `adapters/`, the framework, or the ORM.
**Revisit when** most ports have one trivial adapter and no tests gain from them.

Source: [Hexagonal Architecture](https://alistair.cockburn.us/hexagonal-architecture/)
