# review-panel

Кросс-модельное код-ревью для Claude Code. Четыре модели через OpenRouter независимо судят
изменения по контракту из `AGENTS.md` твоего репозитория, за один вызов, и агрегируются в один
вердикт PASS/FAIL. Контекст (code path, evidence тестов, SHA) собирает агент и инжектит в промт -
модели сами файлы не читают и тесты не гоняют. Это убирает diff-only ревью и мусорный контекст,
из-за которого болят агентные CLI вроде Gemini CLI.

Плагин комплементарен остальным в маркетплейсе: `ai-scrum` делает легкое внешнее ревью (Codex),
`review-panel` - тяжелую панель из 4 разных семейств. Эмитит `verification-report` по схеме
маркетплейса, который `ai-scrum` может взять в DoD.

## Что предоставляет
- команда `/review-panel:review` - собирает diff, code path (GitNexus), тесты, evidence и зовет панель
- MCP-сервер `review-panel` с тулом `review_panel`
- `scripts/review_gate.py` - опциональный git pre-push гейт (нельзя запушить без PASS)
- `verification-report` в `<repo>/.review/review-panel-report.json` (schemas/verification-report.schema.json)

## Модели (проверены по live API OpenRouter)
| Слаг | effort | контекст | цена in/out за Mtok |
|---|---|---|---|
| google/gemini-3.5-flash | high | 1.05M | $1.5 / $9 |
| openai/gpt-5.5 | high | 1.05M | $5 / $30 |
| z-ai/glm-5.1 | high | 203k | $0.98 / $3.08 |
| qwen/qwen3.7-max | high | 1M | $1.25 / $3.75 |

Менять в `MODELS` в `server/panel_core.py`. temperature не шлется (gpt-5.5 ее не принимает).
`seed` снижает разброс финального sampling, но для reasoning-моделей полного детерминизма не дает
(цепочка рассуждений стохастична). Вердикт тащится строгой JSON-схемой (structured outputs у всех 4),
не регуляркой. Упавший по сети/лимиту ревьюер дает FAIL, не молча PASS.

`effort=high` у всех: OpenRouter резервирует бюджет reasoning как процент от `max_tokens`
(high=80%), остаток идет на ответ. При `xhigh` (95%) на JSON-ответ почти не остается места и
review_md обрезается. `MAX_TOKENS=32000` (env `REVIEW_MAX_TOKENS`) дает ~6400 токенов под ответ.

## Минимальный пример
Через команду все автоматически:
```
/review-panel:review FR-12
```
Вручную тул:
```
review_panel(
  diff="<git diff>",
  code_paths=["go-api/internal/billing/charge.go", "go-api/internal/billing/charge_test.go"],
  evidence="go test ./... -> ok, 142 passed, 0 failed; SHA <40 chars>; CI: green",
  task_ref="FR-12"
)
```

## Зависимости
- `uv` (рекомендуется: deps берутся из инлайн-блока в `server/review_panel.py`).
  Без uv: `pip install -r requirements.txt` и в `.mcp.json` поменяй `command` на `python3`.
- `OPENROUTER_API_KEY`. Два способа, даже если плагин стоит глобально:
  - окружение: `export OPENROUTER_API_KEY=sk-or-...`
  - файл `.env` в корне ревьюимого репо: `OPENROUTER_API_KEY=sk-or-...` (плюс при желании
    `REVIEW_POLICY`, `REVIEW_MAX_TOKENS`). Реальное окружение приоритетнее `.env`.
    ВАЖНО: добавь `.env` в `.gitignore`, иначе ключ уедет в репозиторий.
- В ревьюимом репо нужен `AGENTS.md` (и желательно `CLAUDE.md`, `WORKPLAN.md`, `HANDOFF.md`).

Установка плагина - см. INSTALL.md. Настройки: env `REVIEW_POLICY` = `unanimous` (по умолчанию)
или `majority`; env `REVIEW_MAX_TOKENS` (по умолчанию 32000); модели - в `MODELS` в `server/panel_core.py`.
`WAIVE` от модели считается нейтральным (снятый блокер), не валит панель.

## verification-report
После прогона панель пишет отчет в формате `schemas/verification-report.schema.json`:
`verdict` (pass/fail), `checks[]` (по одному на модель, category `static`), `produced_by: review-panel`,
`task_ref`. `ai-scrum:dod-validator` может его потреблять как любой другой verification-report.

## Два предупреждения
1. ДАННЫЕ. diff и код уходят в OpenRouter и дальше к провайдерам. Перед боем включи ZDR и
   отключи сбор данных в дашборде OpenRouter.
2. ЦЕНА. Один прогон = 4 frontier-модели, gpt-5.5 самый дорогой ($30/Mtok out). Гейт - это pre-push
   или ручной `/review-panel:review`, не pre-commit. Крупный PR может упереться в контекст
   glm-5.1 (203k), у остальных ~1M.
