# Event-driven (add-on for specific flows)

**Use when** work can happen after the response, must survive failure, or several parts react to one fact.
**Avoid when** the caller needs the result now, or strong consistency is required → a direct call. Live UI updates alone need WebSocket/SSE, not an event architecture.

## Structure

```
<module>/events       published events: name + version + schema
<module>/consumers    one handler per reaction
```

Naming: events are past-tense facts (`OrderApproved`); commands are imperative (`SendInvoice`).

## Best practices

- Start with a database-backed job queue; add a broker when throughput or fan-out needs it.
- Transactional outbox: save state and event in one transaction, publish afterwards.
- Assume at-least-once delivery: consumers are idempotent (store processed event IDs or use natural keys).
- Don't rely on global order; order per key only where a rule needs it.
- Limited retries with backoff, then a dead-letter queue with an alert and a way to replay.
- Events carry ID, time, version, and correlation ID; the minimum of personal data.
- Schemas only grow; a breaking change is a new version.
- The UI shows pending state honestly.
- Event sourcing and CQRS with separate stores are separate decisions; an audit log usually suffices.

**Tests:** handler unit; the same event twice → one effect; failure → retry → dead letter; schema contract tests.
**Revisit when** nobody can tell what happens after an event → document the flow or return to direct calls.

Sources: [What do you mean by "Event-Driven"?](https://martinfowler.com/articles/201701-event-driven.html) · [Transactional outbox](https://microservices.io/patterns/data/transactional-outbox.html) · [Idempotent consumer](https://microservices.io/patterns/communication-style/idempotent-consumer.html)
