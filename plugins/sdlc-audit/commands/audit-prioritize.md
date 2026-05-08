---
description: Re-order audit BACKLOG by business-weighted impact. Considers severity × file-criticality × delta vs prev audit × business tags from .audit-priorities.yaml. Output top-K with rationale.
argument-hint: "[--top=10] [--constraint=time|risk|budget] [--apply]"
---

# /audit:prioritize

## Inputs

- Latest `docs/audit/<ts>/BACKLOG.md` (findings in `audit-finding.schema.json`).
- Optional `.audit-priorities.yaml` at repo root:
  ```yaml
  business_tags:
    payment:    {weight: 3.0}
    auth:       {weight: 2.5}
    public-api: {weight: 2.0}
    admin:      {weight: 0.5}
  file_criticality:
    "src/billing/**":  3.0
    "src/auth/**":     2.5
    "src/migrations/**": 0.3
  ```

## Scoring formula

```
score = severity_weight(severity)
      × file_criticality(evidence[].ref)
      × business_tag_multiplier(business_tags)
      × delta_factor(first_seen, snapshots)
      × constraint_modifier(constraint)
```

`severity_weight`: BLOCKER=40, CRITICAL=20, HIGH=8, MEDIUM=3, LOW=1.

`delta_factor`: lingering for 3+ snapshots → ×1.5; new in latest → ×1.0; reopened → ×1.3.

`constraint_modifier`:
- `time` → effort XL ×0.5, S ×1.5
- `risk` → severity weight ×1.5
- `budget` → effort weight ×0.7

## Output

```
# Audit Prioritized Backlog (constraint=risk)

Top 10:
 1. CRITICAL-002 score=180.0 — Auth bypass in /admin (auth × 2.5)
 2. CRITICAL-005 score=144.0 — SQLi in payment lookup (payment × 3.0)
 ...

Lower priority (cut):
 - LOW-018 score=0.6 — magic number in config
```

With `--apply` — overwrite BACKLOG.md with re-sorted order, original kept as `BACKLOG.original.md`.

## Rationale field

Each top-K entry must include the multiplicative chain so user understands why finding is high-priority.
