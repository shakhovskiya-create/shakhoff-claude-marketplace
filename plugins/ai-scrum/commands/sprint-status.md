---
description: "Show current state of active sprint cycle: which sprint, which task, progress on DoD criteria, recent checkin history."
argument-hint: ""
---

# /sprint:status - Show active sprint state

Отображает текущее состояние active sprint cycle.

## Что показывает

- Active task cycle (если есть)
- Active sprint в нём
- Active task в sprint
- DoR/DoD checklist progress
- Recent checkin history (last 10)
- Time tracking (started, elapsed, vs estimated)
- Honesty warnings count
- Last review verdict

## Output format

```
Active sprint cycle: Full SDLC Audit
Started: 2026-04-30 14:32:15
Elapsed: 25 min (estimated 60 min - on track)

Sprint 2 of 4: Domain & Code Quality (in progress)
  Goal: Identify domain logic issues и code quality problems
  Started: 2026-04-30 14:50:30
  Tasks:
    ✓ T-3 Domain bounded contexts analysis (done)
    ✓ T-4 Anaemic models check (done)
    ▶ T-5 Code quality SAST tools (in progress)
    □ T-6 Hot files identification (pending)

Active task T-5:
  Started: 2026-04-30 15:08:45
  Elapsed: 6 min
  AC progress: 0/3 verified
  Recent checkins:
    [15:09] Started SAST analysis: ruff, mypy
    [15:11] Wrote test for finding_classifier helper

DoD progress:
  Mandatory:
    ✓ All steps marked (so far)
    ✗ Sprint goal addressed (pending - sprint not complete)
    ✗ Increment artifacts (3 of 3 needed)
    ✗ HANDOFF.md updated (pending)
    ✗ Test-first compliance (in progress)
    ✗ Test increment (1 test added, OK)
    ✗ Internal SE review (pending)
  Conditional:
    □ External Codex review (codex-plugin-cc detected, will run)
    □ ADR for arch decisions (none detected so far)

Honesty warnings: 0

Tools available:
  ✓ Codex (codex-plugin-cc installed)
  ✓ LSP (typescript-language-server-mcp + pyright-mcp)
  ✗ Mutation testing (config disabled)

Next steps for executor:
  - Continue T-5 work
  - Verify AC после complete
  - Move to T-6 once T-5 done
```

## Без active sprint

```
No active sprint cycle.

Recent archived cycles:
  2026-04-30-1432 - Full SDLC Audit (4 sprints, all PASSED)
  2026-04-29-1014 - Feature X implementation (3 sprints, 1 partial)

Use /sprint:start "<scope>" to begin new cycle.
Use /sprint:history for full history.
```

## Шаги выполнения

1. Read `.sprints/active/_state.json`
2. Read current sprint file
3. Read current task file (если active)
4. Calculate elapsed time
5. Format output

Read-only operation - no state changes.

## Output

Только chat output. No files created или modified.
