# INSTALL — review-panel

## Установка из маркетплейса
После того как плагин попал в репо `shakhoff-claude-marketplace` (см. ADD-TO-MARKETPLACE.md в архиве):
```
/plugin marketplace add shakhovskiya-create/shakhoff-claude-marketplace
/plugin marketplace update shakhoff-claude-marketplace
/plugin install review-panel@shakhoff-claude-marketplace
/reload-plugins
```
Локальная разработка (без push):
```
/plugin marketplace add file:///absolute/path/to/shakhoff-claude-marketplace
/plugin install review-panel@shakhoff-claude-marketplace
```

## Предпосылки
- `uv` (или `pip install -r requirements.txt` + правка `.mcp.json` на `python3`)
- `OPENROUTER_API_KEY`: либо `export OPENROUTER_API_KEY=sk-or-...` в `~/.zshrc` / `~/.bashrc`,
  либо строкой `OPENROUTER_API_KEY=sk-or-...` в `.env` корня ревьюимого репо (добавь `.env` в `.gitignore`).
- В ревьюимом репо лежит `AGENTS.md`

## Проверка
- `/plugin marketplace list` - маркетплейс на месте
- `/plugin` - в списке есть review-panel
- `/review-panel:review` доступна, MCP-сервер `review-panel` поднялся
  (если маркетплейс внутри ревьюимого репо - подтверди per-server approval, как для project .mcp.json)

## Смоук-тест (контракт работает -> без evidence FAIL)
Из корня ревьюимого репо, путь к плагину подставь свой:
```
cd /path/to/your/repo
OPENROUTER_API_KEY=$OPENROUTER_API_KEY \
PYTHONPATH=/path/to/shakhoff-claude-marketplace/plugins/review-panel/server \
uv run --with httpx - <<'PY'
import asyncio, panel_core
r = asyncio.run(panel_core.run_panel(
    diff="--- a/x.go\n+++ b/x.go\n@@\n- return a+b\n+ return a-b\n",
    code_paths=[], evidence="", task_ref="smoke"))
print("VERDICT:", r["verdict"], "policy:", r["policy"], "not_passed:", r["not_passed"])
print("report:", r["report_path"])
PY
```
Ожидаемо `VERDICT: FAIL`. Если модель тут ставит PASS - она игнорит AGENTS.md, выкинь из `MODELS`.

## Жесткий гейт (опционально, git pre-push)
Заверни в uv, чтобы у хука был httpx. Путь к плагину подставь свой:
```
cat > .git/hooks/pre-push <<'SH'
#!/usr/bin/env bash
exec uv run --with httpx /path/to/shakhoff-claude-marketplace/plugins/review-panel/scripts/review_gate.py
SH
chmod +x .git/hooks/pre-push
```
Хук наследует `OPENROUTER_API_KEY` из шелла. Evidence читает из `<repo>/.review/evidence.txt`.
На FAIL push отклоняется. Пишет тот же verification-report.
