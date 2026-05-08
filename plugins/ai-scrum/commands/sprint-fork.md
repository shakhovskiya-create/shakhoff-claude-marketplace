---
description: Fork an archived sprint cycle into a new active cycle, preserving original scope/PRD/plan but resetting state. Useful for what-if reruns.
argument-hint: "<cycle-id> \"<reason>\" [--reset=plan|decomposition]"
---

# /sprint:fork

## Steps

1. Refuse if there's an unfinished active cycle.
2. Copy `cycle-<id>/scope.md`, `prd.md` (if linked), `plan.md` (if linked) into new active cycle dir.
3. Reset state.json to fresh execution start.
4. With `--reset=decomposition` — re-run task-decomposer instead of reusing plan.
5. Append fork-record into `cycle-<id>/forks.log` (ascendant link).
6. Annotate forked cycle's retrospective with `forked_from: <cycle-id>` field.

## Use cases

- Try alternative decomposition strategy.
- Re-execute задачу with new external constraints.
- A/B different DoD strictness on same scope.

## Constraints

- Original cycle remains immutable.
- Fork inherits HANDOFF.md baseline; updates are diffed at completion.
