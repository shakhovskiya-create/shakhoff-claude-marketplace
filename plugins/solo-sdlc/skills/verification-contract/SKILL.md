---
name: verification-contract
description: Emit machine-readable verification report from solo-sdlc:verify. Schema-validated against verification-report.schema.json. Consumed by ai-scrum:dod-validator and code-reviewer to avoid duplicate work.
---

# verification-contract

Цель — заменить prose "verify ran, looks good" на machine-readable отчёт, который другие плагины могут consume без повтора работы.

## Output location

```
docs/verification/<task_ref>/<ts>.json
docs/verification/<task_ref>/<ts>.md   # human-readable mirror
docs/verification/<task_ref>/latest.json -> symlink
```

## Schema

`schemas/verification-report.schema.json`. Required fields:
- `task_ref` (e.g. T-3 or feature slug)
- `timestamp`
- `verdict` (pass|fail|partial)
- `checks[]` (each has name, category, status, evidence_kind, evidence_ref)

## Categories

| Category | What it covers | Evidence example |
|----------|----------------|------------------|
| `tests` | Unit/integration test runs | exit code + summary log |
| `app_run` | App boots, smoke endpoints respond | log + curl output |
| `ac` | Acceptance criteria fulfillment | log + AC ID mapping |
| `observability` | Metrics emitted, logs structured | log query result |
| `performance` | p95 within budget | bench output |
| `visual` | Screenshot diff | image path |
| `security` | SAST clean / advisories | tool output |
| `static` | Type-check, lint clean | tool output |

## Producer contract

`solo-sdlc:verify` skill MUST:
1. After running each check, append `{name, category, status, evidence_ref, ...}` to checks list.
2. Emit `verdict`:
   - `pass` if all required checks `pass` or `not_applicable`.
   - `fail` if any required check `fail`.
   - `partial` if some checks `skip` (note: requires user ack).
3. Validate against schema before write.
4. Update `latest.json` symlink.

## Consumer contract

`ai-scrum:dod-validator` MUST:
1. Look for `docs/verification/<task_ref>/latest.json`.
2. If absent or older than task `started_at` — DoD fails ("verification missing").
3. If `verdict != pass` — DoD fails with verbatim `verdict_reason`.
4. Otherwise — trust and pass; do not re-run tests.

## Example

```json
{
  "task_ref": "T-3",
  "timestamp": "2026-05-08T09:55:12Z",
  "verdict": "pass",
  "checks": [
    {"name":"pytest -q", "category":"tests", "status":"pass",
     "evidence_kind":"log", "evidence_ref":"docs/verification/T-3/2026-05-08T09-55-12Z-pytest.log",
     "duration_ms":4521, "details":"42 passed, 0 failed"},
    {"name":"AC-1 user can login", "category":"ac", "status":"pass",
     "evidence_kind":"log", "evidence_ref":"...", "details":"manual exercise via curl"}
  ],
  "ac_coverage": [
    {"ac_id":"AC-1", "status":"satisfied", "evidence_ref":"..."}
  ],
  "metrics": {"tests_total":42, "tests_failed":0, "coverage_pct":94.2},
  "produced_by": "solo-sdlc:verify@1.0.0"
}
```
