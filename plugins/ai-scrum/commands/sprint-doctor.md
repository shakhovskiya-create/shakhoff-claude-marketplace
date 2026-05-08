---
description: Preflight diagnostics before /sprint:start. Reports hook status, strictness, tracker MCP, Codex/DeepSeek availability, LSP, test runner, and missing tooling. Returns green/yellow/red verdict.
argument-hint: "[--fix]"
---

# /sprint:doctor

Запускает skill `sprint-doctor`. Не модифицирует state.

## Steps

1. Invoke skill `sprint-doctor`.
2. Render verdict (green | yellow | red) с поясняющим списком.
3. Если `--fix` — попытаться применить безопасные починки (chmod +x хуков, создать `.sprints/` каталог, инициализировать config с дефолтами).

## Output

Concise table: `check | status | hint`. Финальная строка: `Verdict: GREEN — ready for /sprint:start.`

Exit-policy: если RED и нет `--fix` — рекомендовать конкретные команды.
