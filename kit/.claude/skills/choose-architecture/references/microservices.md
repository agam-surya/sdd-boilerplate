# Microservices (system shape)

**Use when** all hold: several teams need independent deploys, the boundaries have proven stable, and the organisation already has automated deploys, monitoring, and on-call.
**Avoid when** any is missing → `modular-monolith.md`. "It may need to scale" is not enough: a monolith can run many copies.

## Layout

One deployable per business capability, each with its own structure (axis A), data, and pipeline. API and event contracts live in `{{DOCS}}/contracts/`.

## Best practices

- Each service owns its database; others go through its API or events.
- Contracts stay backward compatible: add fields, never repurpose; remove only after consumers have moved.
- Every remote call has a timeout. Retry only idempotent calls, with backoff and jitter; add a circuit breaker where failures would cascade.
- Avoid long synchronous chains; prefer events or a local read copy.
- No distributed transactions: a saga with defined compensations.
- Correlation ID through logs, metrics, and traces from the first service on.
- Authenticate service-to-service calls; don't trust the network.
- Extract from a working monolith one service at a time.

**Tests:** each service alone; consumer-driven contract tests between them; very few end-to-end.
**Warning sign:** services that must be deployed together are a distributed monolith → merge them.
**Revisit when** one team runs more services than it can operate.

Sources: [Microservice Premium](https://martinfowler.com/bliki/MicroservicePremium.html) · [Database per Service](https://microservices.io/patterns/data/database-per-service.html)
