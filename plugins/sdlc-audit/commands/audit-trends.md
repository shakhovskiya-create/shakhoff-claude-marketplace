---
description: Aggregate snapshots from docs/audit/* into a trend report. Tracks health score, new/fixed/reopened findings, phase regressions, MTTR, recurring categories. Output: AUDIT_TRENDS.md/json + optional HTML.
argument-hint: "[--since=<date>] [--format=md|html|json]"
---

# /audit:trends

Read-only over `docs/audit/*/`. Compares chronologically.

## Steps

1. Discover all snapshots: `docs/audit/<ts>/INDEX.md`.
2. Parse each snapshot's findings (`schemas/audit-finding.schema.json` source of truth).
3. Compute deltas:
   - **New** — present in latest, absent in previous.
   - **Fixed** — `status: fixed` in latest, was `open` previously.
   - **Reopened** — was `fixed`, now `open` again.
   - **Lingering** — `open` for ≥3 snapshots.
4. Compute aggregates:
   - **Health score** = 100 - weighted sum of open findings (BLOCKER×40, CRITICAL×20, HIGH×8, MEDIUM×3, LOW×1).
   - **MTTR per severity** — median time-to-fix.
   - **Phase regressions** — phase whose finding count grew vs. prior snapshot.
   - **Recurring categories** — same rule fires across N snapshots.
5. Render:
   - `docs/audit/AUDIT_TRENDS.md` (default).
   - `docs/audit/AUDIT_TRENDS.json` (with `--format=json`).
   - `docs/audit/AUDIT_TRENDS.html` (with `--format=html`).

## Output skeleton (md)

```
# Audit Trends — last N snapshots

Health score: 78 → 84 (+6)

| Snapshot | New | Fixed | Reopened | Open total |
|----------|----:|------:|---------:|-----------:|
| 2026-05-08 |   3 |     7 |        1 |         12 |
| 2026-04-15 |   8 |     2 |        0 |         16 |

Top 3 lingering findings:
- CRITICAL-001 — open 4 snapshots — Auth bypass
- ...

Phase regressions:
- security: 3 → 5 (+2)
```

## When to run

- After every `/audit:full`.
- Weekly via cron in CI.
- Manually for retro.
