# testing.md — test strategy and rule IDs

## 1. Principles

1. Tests first (red), then implementation (green), in the **same task**.
2. Test names carry the rule or scenario ID: `test('AUTH-R004.S2 rejects an expired code', ...)`. In Python: `def test_AUTH_R004_S2_rejects_an_expired_code()`.
3. Rules `ready` or `done` with priority MUST need an ID'd test (traceability). An ID in a comment or in an unconditionally skipped test (Dart, JS/TS, Python) doesn't count.
4. `blocked(Q-nnn)` / `proposed` / `removed` rules need no test.
5. No separate "add tests after implementation" task — those produce tautological tests.

## 2. Test kinds

| Kind | When | Note |
|---|---|---|
| Domain unit | validation, grouping, filtering, calculations | no UI framework |
| Widget / component | screen interaction, UI state | |
| Layout smoke | new/changed screen | 3 phone sizes + text scale 1.3; golden only per constitution §7.4 |
| Contract | parser / fake vs fixture | `contracts/fixtures/*.json` |

Test doubles: fake repositories / stub **interfaces**, not subclasses of concrete clients.

## 3. ID format

| Kind | Format | Example |
|---|---|---|
| Rule | `<PREFIX>-R<nnn>` | `AUTH-R004` |
| Scenario | `<PREFIX>-R<nnn>.S<n>` | `AUTH-R004.S2` |
| Task | `<PREFIX>-T<nn>` | `AUTH-T03` |
| Screen | `<PREFIX>-UI<nn>` | `AUTH-UI01` |

## 4. Traceability and gate scripts

```bash
bash scripts/sdd/traceability.sh [--strict]   # MUST ready/done rules without a live ID'd test
bash scripts/sdd/forbidden_terms.sh           # constitution §9
bash scripts/sdd/docs_privacy_scan.sh         # secrets / live data in docs + tests
bash scripts/sdd/context_budget.sh            # always-loaded agent context size
```

Every gate script fails hard (exit 2) when a dependency such as `rg` is missing — a gate that prints OK because it could not run is worse than no gate.

## 5. Definition of Done (feature)

ID'd tests for MUST `ready` rules green · touched scenarios covered · traceability green for the feature · analyze clean · spec/roadmap/deviations updated · feature gate before human review (`templates/verify.md`).
