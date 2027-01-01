# Pipeline (CLI, jobs, ETL, data)

**Use when** input goes in, steps run, output comes out.
**Avoid when** it is a one-off script: one file is fine. Long-running interactive services → a backend option.

## Layout

```
{{SRC}}/
  main       arguments, config, exit code
  steps/     pure transforms, one per concern
  io/        readers, writers, API clients
```

Read → validate → transform → write. I/O at the ends, pure functions in the middle.

## Best practices

- A re-run is safe: upsert or replace a partition by key, never blind append.
- Write to a temporary target, then swap; a crash leaves no half result.
- Validate the input schema first. Quarantine bad records with a reason and a count; never drop them silently.
- Save progress for long runs; process in batches or streams, not everything in memory.
- Pass the run date as a parameter instead of reading the clock inside a step.
- CLI: results to stdout, messages to stderr, non-zero exit on failure, `--help`, and `--dry-run` for destructive commands.
- Log counts in, out, and rejected.

**Tests:** unit for each step with small samples; one end-to-end run on a fixture; a test that running twice gives the same result.
**Import check:** `steps/` doesn't import `io/`.
**Revisit when** steps need separate schedules, retries, or owners → an orchestrator.

Source for the CLI part: [Command Line Interface Guidelines](https://clig.dev/)
