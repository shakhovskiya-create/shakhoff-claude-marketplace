---
name: performance-audit
description: Static + dynamic performance audit. Detects n+1 patterns, sync IO in hot paths, allocation hot spots, missing memoization. Reads .perf-budgets.yaml when present. Optional pprof/clinic.js parsing.
---

# performance-audit

## Static rules

| Rule | Languages | Detection |
|------|-----------|-----------|
| `perf.orm.n_plus_one` | Python, Ruby | Loop over queryset accessing related field |
| `perf.async.sync_io` | Python (asyncio), Node | `time.sleep`, `requests.get`, `fs.readFileSync` inside `async def`/`async () =>` |
| `perf.alloc.hot_loop` | All | String concat in `for`, list growth via `+=` |
| `perf.algo.quadratic` | All | Nested iteration over same large collection |
| `perf.cache.missing` | All | Pure function repeatedly called with same args (heuristic) |
| `perf.bundle.large_dep` | JS/TS | Single dep > 100KB minified |
| `perf.bundle.duplicate` | JS/TS | Multiple versions of same package |
| `perf.image.unoptimized` | Web | Image > 500KB without next-gen format |

## Dynamic (optional)

- Parse `*.pprof` (Go), `*.cpuprofile` (Node), `*.prof` (Py-Spy).
- Top-10 hotspots → finding format.

## Latency budgets

`.perf-budgets.yaml`:
```yaml
endpoints:
  GET /api/orders: { p95_ms: 200 }
  POST /api/checkout: { p95_ms: 500 }
```
Compare to last benchmark run if `.perf-baseline.json` present. Findings on regression.

## Severity mapping

- Hot-loop allocation in request handler: HIGH.
- N+1 in admin endpoint: MEDIUM.
- Bundle bloat without budget: LOW.
- Latency budget breach: severity from breach magnitude (≥2× budget = CRITICAL).

## Tools used

`ai-scrum:lsp-bridge` for AST queries. Falls back to grep with heuristics if LSP unavailable.

## Output

Findings emit к `audit-finding.schema.json`. Each includes `recommendation` с concrete code snippet OR profile interpretation.
