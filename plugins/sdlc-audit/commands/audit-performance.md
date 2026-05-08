---
description: Performance audit phase. Static heuristics (n+1 patterns, sync IO in hot path, large allocations, busy loops) plus optional dynamic checks if benchmarks/profiles available.
argument-hint: "[--scope=<path>] [--baseline=<file>] [--depth=quick|standard|deep]"
---

# /audit:performance

Запускает agent `performance-auditor` со skill `performance-audit`.

## Phases

1. **Static heuristics**
   - ORM n+1 patterns (Django, SQLAlchemy, ActiveRecord).
   - Sync IO in async/event-loop code.
   - Allocations in hot loops (string concat, slice copy).
   - Repeated work across calls (memoization opportunities).
   - Large recursion / non-tail-call.

2. **Bundle size** (frontend only)
   - Bundle stats for webpack/vite/turbopack if available.
   - Tree-shake misses, duplicate deps, image bloat.

3. **Latency budgets** (if `.perf-budgets.yaml` present)
   - Endpoint p95 vs budget.
   - Cold start time vs budget.

4. **Dynamic profiles** (depth=deep, if profiles available)
   - Parse pprof / clinic.js / py-spy outputs.
   - Top-N hotspots vs prior baseline.

## Output

Standard finding format (`schemas/audit-finding.schema.json`), `phase: "performance"`.

## When skipped

If project has no perf budgets and no profiles, audit emits INFO findings only ("install perf budgets, suggested config attached").
