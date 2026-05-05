---
description: "Show status of the latest audit: findings count by severity, fixed/open ratio, top critical issues."
argument-hint: "[--audit=<timestamp>] [--phase=<phase-name>]"
---

# /audit:status - Audit Status

Показывает текущее состояние последнего аудита.

## Аргументы

- `--audit=<timestamp>` (опциональный) - конкретный аудит вместо последнего
- `--phase=<phase-name>` (опциональный) - только findings из конкретной фазы

## Шаги выполнения

### 1. Find latest audit

- Прочитать `docs/audit/` и найти самую свежую папку (или указанную в `--audit`)
- Если нет аудитов - сказать "Нет аудитов. Запустите `/audit:full` для создания первого."

### 2. Read BACKLOG.md

Прочитать backlog из этой папки. Парсить findings по severity и status.

### 3. Display summary

В чат:

```
SDLC Audit Status: 2026-04-29-1430

Total findings: 47
By severity:
  BLOCKER:  2 (1 fixed, 1 open)
  CRITICAL: 8 (3 fixed, 5 open)
  HIGH:    15 (8 fixed, 7 open)
  MEDIUM:  16 (5 fixed, 11 open)
  LOW:      6 (0 fixed, 6 open)

By phase:
  architecture: 6
  domain:       8
  code:        11
  tests:        9
  security:     7
  docs:         3
  deploy:       3

Top 3 open BLOCKER/CRITICAL findings:
  [BLOCKER-002] Hardcoded production secret in CI workflow
    docs/audit/2026-04-29-1430/security/findings.md#BLOCKER-002
  [CRITICAL-003] God class apps/sales/views.py (1247 LOC, 23 dependencies)
    docs/audit/2026-04-29-1430/code/findings.md#CRITICAL-003
  [CRITICAL-005] Bounded context bleeding: pricing logic in shipping module
    docs/audit/2026-04-29-1430/domain/findings.md#CRITICAL-005

Next steps:
  /audit:fix next       — fix highest priority finding
  /audit:fix BLOCKER-002 — fix specific finding
  /audit:full           — create fresh audit snapshot
```

### 4. Diff mode (если есть предыдущий аудит)

Если в `docs/audit/` есть несколько аудитов - показать diff с предыдущим:

```
Compared to previous audit (2026-04-15-0930):
  Findings: 47 (was 52, -5)
  BLOCKER:  2 (was 3, -1)
  CRITICAL: 8 (was 10, -2)
  ...

Trend: improving in security and code, stable in architecture, regressing in tests (+2 new findings).
```

### 5. Phase filter

Если `--phase=` указан - показать только findings этой фазы с большим количеством деталей.

## Output

Только чат-output, новые файлы не создаются.
