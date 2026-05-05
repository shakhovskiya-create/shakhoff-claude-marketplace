---
description: Set up an overnight autonomous run with safety guardrails. User defines scope, this orchestrates the loop with rollbacks, per-task commits, status reports.
argument-hint: [scope description]
---

# /overnight command

Scope: **$ARGUMENTS**

Apply the `overnight-loop` skill end-to-end:

## Pre-flight (interactive with user)

1. Confirm the scope is finite and clearly defined. Push back if vague.
2. Build the task queue at `.claude/overnight/queue.md`
3. Get user sign-off on the queue
4. Set up the safety net:
   - Create dedicated branch: `git checkout -b overnight/<date>-<slug>`
   - Save rollback SHA: `git rev-parse HEAD > .claude/overnight/rollback-sha.txt`
   - Set token budget: ask user (default 10M)
   - Set max failures before stop: 3
   - Set max hours: 8

## Execution loop

For EACH task:

1. **Plan** in Plan Mode. Save to `.claude/overnight/plans/task-<N>.md`
2. **Execute** following the plan, using appropriate sub-agents
3. **Verify** - run tests, lint, run app for affected paths
4. **If pass:**
   - Commit: `git commit -m "task <N>: <description>"`
   - Mark task done in queue
5. **If fail:**
   - Revert: `git checkout -- .`
   - Mark task failed with reason
   - Log to `.claude/overnight/logs/task-<N>-failure.md`
6. **Status update** every 10 tasks: write `.claude/overnight/status.md`
7. **Stop conditions:**
   - Queue empty
   - Failure cluster (>20% failure rate over recent 10 tasks)
   - Token budget hit
   - Max hours hit

## Post-flight

1. Generate final report: `.claude/overnight/report-<date>.md`
2. List successful commits, failed tasks, recommendations
3. NEVER push to main, NEVER deploy
4. Output to user the branch name they should review:
   ```
   git log --oneline overnight/<date>-<slug> ^main
   git diff main..overnight/<date>-<slug>
   ```

## Critical Rules

- NEVER push to main
- NEVER deploy
- NEVER modify infrastructure outside scope
- NEVER run destructive operations (DROP, TRUNCATE, file deletes outside workspace)
- ALWAYS commit per task
- ALWAYS revert on failure
- ALWAYS log enough to debug in the morning
