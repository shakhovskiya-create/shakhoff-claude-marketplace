---
description: Bridge audit BACKLOG.md to ai-scrum. Selects findings (by id, severity, or 'next'), maps verification_checklist to AC, effort to size, and emits an ai-scrum-ready plan. Optionally hands off to /sprint:start.
argument-hint: "<id|next|--severity=BLOCKER|CRITICAL|HIGH> [--auto-start] [--bundle=true|false]"
---

# /audit:sprint

Превращает audit findings в sprint plan, готовый для `/sprint:start --plan=<path>`.

## Steps

1. Locate latest `docs/audit/<ts>/BACKLOG.md` (or use `--audit=<path>`).
2. Filter findings:
   - `next` — single highest-priority unfixed finding.
   - `<id>` — specific finding ID (e.g. `CRITICAL-001`).
   - `--severity=BLOCKER|CRITICAL|HIGH` — all findings ≥ that level.
3. For each finding, build a sprint task:
   - title: finding.title
   - description: finding.summary + recommendation
   - AC: each `verification_checklist` item → AC with given/when/then template
   - test_approach: derived from finding.phase (security → SAST + integration test, code → unit + lint, etc.)
   - size: from finding.effort (XS..XL)
   - source.kind = "audit", source.ref = `docs/audit/<ts>/findings/<phase>/<id>.json`
   - dependencies: from finding cross-refs (one finding reopens another)
4. With `--bundle=true` (default) → single multi-task sprint cycle.
   With `--bundle=false` → one cycle per finding.
5. Save to `docs/sprints/audit-<ts>/plan.md` + `plan.json`.
6. With `--auto-start` → invoke `/sprint:start --plan=<path>`.

## Output

`Plan: docs/sprints/audit-2026-05-08/plan.md`
`Tasks: 5 (1 BLOCKER, 2 CRITICAL, 2 HIGH)`
`AC: 17 derived from verification_checklist`
`Next: /sprint:start --plan=docs/sprints/audit-2026-05-08/plan.md`

## Schema compliance

Output plan validates против `schemas/plan.schema.json`. `audit-finding.schema.json` consumed read-only.
