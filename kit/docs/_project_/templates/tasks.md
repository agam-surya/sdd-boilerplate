# <Feature> — tasks

Work order. Each task names its rule IDs; only `ready` rules go in.

**Task size:** ≤3 MUST rules; split when close to a blind-review trigger (`templates/verify.md`). ID'd tests are written in the **same** task — never a separate "add tests later" task.

## <PREFIX>-T01 — <title>

- **Rules:** `<PREFIX>-R001`, `<PREFIX>-R002`
- **Main files:** …
- **Tests:** names carry the rule / scenario ID (written in this task)
- **Done when:** Definition of Done in `templates/verify.md`
- **Status:** todo | doing | done

No prompt blocks: type "Kerjakan <PREFIX>-T01" in a new chat; the `sdd-task` skill reads spec, plan, deviations, and contracts itself. A one-off instruction for one task is a **Note** bullet in its block.
