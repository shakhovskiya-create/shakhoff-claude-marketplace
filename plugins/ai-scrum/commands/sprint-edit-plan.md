---
description: Review and patch an imported plan before /sprint:start locks it. Surfaces vague AC, oversized tasks, missing test approach, weak DoR. Saves cleaned plan.
argument-hint: "<path-to-plan> [--strict] [--auto-split]"
---

# /sprint:edit-plan

Loads plan, runs validation skill, prompts user через interactive review.

## Steps

1. Load plan через `ai-scrum:plan-importer` skill.
2. Validate против `schemas/plan.schema.json` + `sprint-task.schema.json`.
3. Run skill `sprint-edit-plan` to surface issues.
4. Present numbered findings to user. Each finding: location, problem, suggested fix.
5. Apply fixes interactively (or all с `--strict`).
6. If `--auto-split` — split tasks size>L into smaller M-pieces using ac-validator heuristics.
7. Save back to plan path with backup `<path>.bak`.

## Reject categories

- **AC vague**: missing Given/When/Then OR Then unverifiable.
- **Task too large**: estimated >1 day без breakdown.
- **Test approach absent**: empty `test_approach.unit` and `.integration`.
- **DoR incomplete**: `ac_verifiable: false` OR `dependencies_listed: false`.
- **No PRD link**: when `source.kind == "prd"` but `prd_ref` empty.

## Output

`Plan: docs/sprints/auth-rewrite/plan.md`
`Findings: 3 vague AC, 1 oversized task, 0 missing test approach`
`Saved: docs/sprints/auth-rewrite/plan.md (backup → plan.md.bak)`
`ai_scrum_ready: true`
