---
description: "Cancel active sprint cycle with mandatory reason. Generates partial retrospective. Cannot be undone."
argument-hint: "\"<reason>\""
---

# /sprint:cancel - Cancel active sprint cycle

Отменяет active sprint cycle с обязательным reason.

## Аргументы

- `"<reason>"` (обязательно): почему cancelled. Должно быть specific.

## Использование

```
/sprint:cancel "Decomposition fundamentally wrong - need to start over with refined scope"
```

```
/sprint:cancel "Discovered missing dependency - cannot complete без addressing first"
```

## Workflow

### 1. Confirmation

Этот action **destructive** и cannot be undone. Display warning:

```
⚠ This will cancel active sprint cycle "Full SDLC Audit"
  - 2 sprints completed will be preserved
  - Sprint 3 в progress будет marked as cancelled
  - Tasks T-7, T-8, T-9 будут not completed
  - Active state будет moved to archive

Continue? (yes/no)
```

В non-interactive mode - require explicit `--confirm` flag.

### 2. Generate partial retrospective

Запустить `retrospective-author` subagent:
- Document why cancelled
- What was completed before cancellation
- What's deferred
- Lessons learned (especially about decision to cancel)

Save to `.sprints/active/retrospective-cancelled.md`.

### 3. Update HANDOFF.md

Append section:
```markdown
## Sprint cycle cancelled: {{TASK_NAME}} ({{DATE}})

### Status
Cancelled at sprint {{N}}, reason: {{REASON}}

### Completed sprints
- Sprint 1: {{SUMMARY}}
- Sprint 2: {{SUMMARY}}

### Incomplete (deferred)
- Sprint 3 в progress, cancelled
- Sprints 4-N не started

### Lessons
{{LESSONS_FROM_CANCELLATION}}

### Next session priorities
- Decide if задача to be retried или dropped
- If retry - re-plan с insights from this attempt
```

### 4. Archive

Move `.sprints/active/*` → `.sprints/archive/<TS>-<task-uuid>-cancelled/`

Add suffix `-cancelled` чтобы видно в history.

### 5. Generate cancellation report

Simplified HTML report:
- Mark prominently as cancelled
- Show what было completed
- Show retrospective
- Less data than full report но still informative

## Reason quality

В strict mode:
- Reason >= 30 chars
- Specific (не "didn't work")

Examples GOOD:
- "Decomposition fundamentally wrong - testing approach doesn't fit project's pyramid"
- "Found critical pre-existing issue blocking all sprints - need to address first"
- "User priority change - this task no longer needed"

Examples BAD:
- "stop"
- "no"
- "later"

## Output

Cancellation retrospective + HANDOFF.md update + archived state.
Final summary в чат:

```
✓ Sprint cycle cancelled

Completed sprints preserved: Sprint 1, Sprint 2
Cancelled at: Sprint 3 (T-7 in progress)
Archive: .sprints/archive/2026-04-30-1432-full-sdlc-audit-cancelled/
Retrospective: archive/.../retrospective-cancelled.md

HANDOFF.md updated with cancellation context.
```
