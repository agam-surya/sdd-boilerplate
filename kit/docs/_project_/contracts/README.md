# contracts — data shapes between app and backends

The only home for wire shapes. One file per endpoint (or per closely related group): `<backend>-<resource>.md`, with its fixture(s) in `fixtures/`. Fakes and parsers are tested against these fixtures (constitution §7.3).

## Shared envelope and errors

<Success envelope, error envelope, error codes → mapped messages, pagination fields. Fill in once per backend.>

## Endpoint file template

```markdown
# <METHOD> <path>
Backend: <name> · Auth: <none | bearer> · Used by: <PREFIX-Rnnn>
## Request
## Response 200 (fixture: fixtures/<name>.json)
## Errors (code → meaning)
```

Fixtures use fictional data only. Live captures go to `../reference/local/` (gitignored).
