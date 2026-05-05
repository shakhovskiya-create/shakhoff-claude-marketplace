---
description: "Show past sprint cycles from .sprints/archive/. Filter by task name or limit to last N cycles."
argument-hint: "[--task=<name>] [--last=N]"
---

# /sprint:history - Past sprint cycles

Показывает архив пройденных sprint cycles.

## Аргументы

- `--task=<name>` (опциональный): фильтр по task name (substring match)
- `--last=N` (опциональный): показать только последние N cycles (default 10)

## Output format

```
Sprint cycle history (showing 10 most recent):

2026-04-30-1432 - Full SDLC Audit
  Status: ✓ Completed (4 sprints, all PASSED)
  Duration: 58 min (estimated 60)
  Findings: 47 (3 BLOCKER, 8 CRITICAL, 15 HIGH, 16 MEDIUM, 5 LOW)
  Reports: archive/2026-04-30-1432/report.html

2026-04-29-1014 - Feature X implementation  
  Status: ⚠ Partial (3 sprints, 1 with WAIVE)
  Duration: 95 min (estimated 80, +19%)
  Tasks: 12 done, 2 skipped, 0 failed
  Reports: archive/2026-04-29-1014/report.html

2026-04-28-0930 - Refactor user auth
  Status: ✗ Cancelled (1 sprint completed, sprint 2 cancelled)
  Cancellation reason: "Discovered missing JWT library - need ADR first"
  Reports: archive/2026-04-28-0930-refactor-cancelled/report.html

[... more cycles ...]
```

## Workflow

1. List directories в `.sprints/archive/`
2. Read `_state.json` или summary file each
3. Apply filters (task name, last N)
4. Sort by timestamp descending
5. Format output

Read-only operation.

## Filtering examples

```
/sprint:history --task="audit"
# Shows только cycles с "audit" в task name
```

```
/sprint:history --last=5
# Last 5 cycles only
```

```
/sprint:history --task="audit" --last=3
# Last 3 audit-related cycles
```

## Output

Chat output only. No state changes.

## Detailed inspection

For specific cycle - paths shown в output. User может:
- Open HTML report в browser
- Read retrospective in `.md` format
- Examine individual sprint files в archive
