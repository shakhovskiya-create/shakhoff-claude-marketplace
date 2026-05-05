---
description: "Re-do task decomposition. Only allowed before Sprint 1 starts execution. Use when initial decomposition proves wrong."
argument-hint: "\"<reason>\""
---

# /sprint:replan - Re-do decomposition

Перепланирование - возврат на стадию decomposition.

## Аргументы

- `"<reason>"` (обязательно): почему replan needed

## Когда применять

**Only before Sprint 1 execution starts**:
- After initial decomposition + review
- Before /sprint:checkin events для tasks
- When realized что decomposition wrong direction

**Not applicable**:
- Mid-execution (use /sprint:cancel + /sprint:start instead)
- After tasks marked done (don't redo completed work)

## Workflow

### 1. Validation

Check state:
- Active sprint cycle exists?
- Sprint 1 not yet started executing?
- No tasks marked done?

If wrong state - error:
```
Cannot /sprint:replan - Sprint 1 already в progress.
Use /sprint:cancel and /sprint:start instead.
```

### 2. Snapshot current plan

Save current plan to `.sprints/active/plan-attempt-{N}.md` для history.

### 3. Re-trigger decomposition

- Keep context-snapshot.md (still valid)
- Re-run task-decomposer с adjusted hints
- Run decomposition-reviewer iterations
- Generate new plan.md

User может provide guidance:
```
/sprint:replan "Original decomposition focused too much on horizontal layers. 
                 Re-decompose with vertical slicing - each task should provide 
                 user-visible value."
```

This guidance передаётся в task-decomposer для consideration.

### 4. New approval cycle

decomposition-reviewer iterates до APPROVED again.

## Limit

Configurable max replan attempts (default 3 per cycle):
- After 3 - escalate to user, suggest /sprint:cancel and start over fresh

## Output

New plan.md.
History preserved в plan-attempt-N.md files.
Updated _state.json.
