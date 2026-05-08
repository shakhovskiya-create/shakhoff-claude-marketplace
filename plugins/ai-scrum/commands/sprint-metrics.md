---
description: Aggregate metrics across sprint cycles in .sprints/archive/. Reports estimate accuracy, cycle time, gate blocks, test exemptions, force closes, review findings, replan rate. Outputs JSON + HTML dashboard.
argument-hint: "[--since=<date>] [--feature=<name>] [--format=md|html|json]"
---

# /sprint:metrics

Запускает skill `sprint-metrics`. Read-only over `.sprints/archive/`.

## Output sections

1. **Throughput** — sprints/week, tasks/sprint average.
2. **Cycle time** — task open→close p50/p95.
3. **Estimate accuracy** — `actual_size / planned_size` distribution.
4. **Gate friction** — block count by hook (test-first, checkin, validation).
5. **Discipline events** — test-exemptions, force closes, fallbacks.
6. **Review impact** — SE/Codex findings count, severity distribution, fix lag.
7. **Plan stability** — replan count, average task churn per cycle.

## Default

`/sprint:metrics` (no args) → markdown to stdout, last 90 days, all features.

## Format

- `--format=html` → self-contained HTML using design-system-detector.
- `--format=json` → matches `sprint-metrics.schema.json` (TODO).
- `--format=md` (default) → table-flavored markdown.

## Invariant

Metric values must be cross-checked against tool-history.log; flag any number that has no provenance.
