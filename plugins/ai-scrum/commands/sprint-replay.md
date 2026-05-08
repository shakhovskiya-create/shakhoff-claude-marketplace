---
description: Replay an archived sprint cycle. Walks through decisions, gate events, and reviews chronologically. Read-only.
argument-hint: "<cycle-id> [--from=<sprint>] [--diff-with=<other-cycle-id>]"
---

# /sprint:replay

Read-only navigator over `.sprints/archive/cycle-<id>/`.

## Steps

1. Locate `cycle-<id>` in archive.
2. Reconstruct timeline from `tool-history.log`, `state.json` snapshots, sprint records.
3. For each sprint:
   - Decisions taken (decomposition output, replans).
   - Gate events (blocks, exemptions, fallbacks).
   - Review findings (SE/Codex).
4. Render as scrollable markdown timeline.

## With `--diff-with`

Compare two cycles на одной задаче. Output: diff of decisions, gate friction, time-to-complete, review findings.

## With `--from=<sprint>`

Start replay from specific sprint number, not cycle start.

## Companion: /sprint:fork

`/sprint:fork <cycle-id> "<reason>"` — creates new cycle with same scope; useful for what-if rerun ("what if we'd used different decomposition").
