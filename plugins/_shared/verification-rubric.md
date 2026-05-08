# Verification Rubric (shared)

Producers (`solo-sdlc:verify`) and consumers (`ai-scrum:dod-validator`,
`solo-sdlc:code-reviewer`) agree on the categories and evidence types
listed here. Output schema: `schemas/verification-report.schema.json`.

## Categories

| Category        | Required evidence                                        |
|-----------------|----------------------------------------------------------|
| `tests`         | exit code + test count + failure summary                 |
| `app_run`       | service boot log + smoke endpoint response               |
| `ac`            | per-AC pass/fail with command/log used                   |
| `observability` | log query showing structured emission OR metric snapshot |
| `performance`   | bench/profile output + budget comparison                 |
| `visual`        | screenshot path (PNG/JPG)                                |
| `security`      | SAST/secret-scan tool output                             |
| `static`        | type-check / lint exit code + summary                    |

## Status values

- `pass` — check passed unambiguously.
- `fail` — check failed; verdict_reason MUST be filled.
- `skip` — check skipped (e.g. visual on a backend task) — must be in
  per-task ignore list.
- `not_applicable` — task category doesn't require this check.

## Evidence types

- `log` — text output captured to file.
- `stdout` — inline tool output (also persisted).
- `screenshot` — image artefact.
- `metric` — numeric value with units.
- `trace` — OpenTelemetry / pprof.
- `exit_code` — process exit status.
- `file_diff` — git-format diff snippet.

## Verdict aggregation

```
verdict =
  fail   if any required-category check is "fail"
  partial if some checks "skip" without not_applicable AND none "fail"
  pass   otherwise (all required checks pass or not_applicable)
```

## Producer obligations

1. Validate output against schema before write.
2. Persist to `docs/verification/<task_ref>/<ts>.json`.
3. Update `docs/verification/<task_ref>/latest.json`.
4. Mirror to human-readable `<ts>.md`.

## Consumer obligations

1. Read `latest.json` only.
2. If file missing or older than task `started_at` → fail loudly.
3. NEVER re-run checks already covered by the report.
4. May add NEW checks (e.g. DoD-specific) — append to a separate report,
   don't overwrite the producer's.
