---
description: Sprint-aware autonomous loop. Wraps /loop with cadence sensitive to gate state. Auto-pulls next task, sleeps during DoR/DoD validation, exits on cycle complete.
argument-hint: "[--max-tasks=<n>] [--max-duration=<minutes>] [--strictness=strict|lenient]"
---

# /sprint:loop

Continuous execution helper for autonomous sessions (overnight, batch).

## Behavior

State machine over `.sprints/active/_state.json`:
- `idle` → pull next task, transition to `executing`
- `executing` → run task; periodic /sprint:checkin
- `gate_blocked` → wait for human OR auto-resolve allowed gates (test-first via codex-rescue)
- `task_done` → run /sprint:complete on task; transition to `idle`
- `cycle_done` → emit retrospective; exit

## Safety knobs

- `--max-tasks` — stop after N tasks regardless of cycle progress.
- `--max-duration` — wall clock limit; stop gracefully.
- `--strictness=lenient` — allow auto-skip on non-blocker gates.
- `--dry-run` — report what would happen, don't execute.

## Integration

Uses Claude Code `/loop` under the hood. Stop conditions handled via Stop hook (already wired по ai-scrum hooks).

PushNotification (if API available) on:
- gate_blocked > 5 min
- cycle_done
- max-duration reached

## Companion skill

`sprint-loop-controller` — encodes the state machine and decides whether next iteration should fire.
