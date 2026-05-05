# ai-scrum - Установка

## Через marketplace

### 1. Подключить marketplace

```
/plugin marketplace add shakhovskiya-create/shakhoff-claude-marketplace
```

### 2. Установить плагин

```
/plugin install ai-scrum@shakhoff-claude-marketplace
```

### 3. Перезагрузить

```
/reload-plugins
```

### 4. Проверить установку

```
/sprint:status
```

Должен ответить "No active sprint" если установлено корректно.

## Локальная установка (для разработки)

```bash
git clone https://github.com/shakhovskiya-create/shakhoff-claude-marketplace
cd shakhoff-claude-marketplace

# В Claude Code в любом проекте
/plugin marketplace add file:///absolute/path/to/shakhoff-claude-marketplace
/plugin install ai-scrum@shakhoff-claude-marketplace
/reload-plugins
```

## Опциональные зависимости

### codex-plugin-cc (для external review)

```
/plugin marketplace add openai/codex-plugin-cc
/plugin install codex@openai-codex
```

В РФ - возможны ограничения геоблока. Можно использовать fallback на DeepSeek через OpenRouter (см. config).

### LSP MCPs

Установка зависит от проекта. Например:

**TypeScript** (через npm):
```bash
npm install -g @typescript-language-server/mcp
```

**Python** (через pip):
```bash
pip install pyright-mcp
```

**Go**:
```bash
go install github.com/example/gopls-mcp@latest
```

Без LSP MCP - ai-scrum fallback'нет на CLI tools (mypy, tsc, go vet).

### Issue tracker MCPs

Зависит от tracker:
- Jira: `jira-mcp` (community)
- Linear: `linear-mcp`
- GitHub Issues: `github-mcp`

Без MCP - tracker integration disabled, всё локально в `.sprints/`.

### Mutation testing tools (опционально для deep test quality)

```bash
# Python
pip install mutmut

# JS/TS
npm install -g @stryker-mutator/core

# Go
go install github.com/zimmski/go-mutesting/cmd/go-mutesting@latest
```

Без них - mutation testing skipped, SE review heuristics still detect fake tests.

## Первый запуск

В тестовом проекте:

```
/sprint:start "Test ai-scrum installation"
```

Plugin должен:
1. Run context investigation
2. Decompose simple test scope
3. Run decomposition review
4. Lock plan
5. Start Sprint 1

Если работает - успех.

## Configuration

Default config в плагине - **не требует setup**.

Customization:

```bash
# Запустить wizard
/sprint:dod-customize
```

Wizard спрашивает по категориям и обновляет `.sprints/config.yaml`.

## Storage setup

При первом sprint:
- Создаётся `.sprints/active/` (gitignored)
- Создаётся `.sprints/archive/` (committed)
- Auto-добавляется `.sprints/active/` в `.gitignore` если не там

Disable auto-gitignore через config:
```yaml
storage:
  git:
    auto_gitignore: false
```

## Удаление

```
/plugin uninstall ai-scrum
```

`.sprints/` directory остаётся - удалить вручную если не нужно.
HANDOFF.md остаётся - тоже.

## Troubleshooting

### "No active sprint" при /sprint:start

Если sprint не стартует - проверить:
1. Скоп argument provided?
2. Plugin loaded? `/plugin list`
3. Errors в `.sprints/active/_state.json`?

### Hooks не срабатывают

Hooks работают только если установлены executable:
```bash
chmod +x ~/.claude/plugins/ai-scrum/hooks/*.sh
```

(Marketplace install обычно сохраняет permissions.)

### Sprint stuck в execution phase

```
/sprint:cancel "Stuck due to <reason>"
```

Это создаст retrospective и закроет sprint cycle.

### HANDOFF.md update fails

Если handoff-keeper subagent не может validate update:
- Проверить что HANDOFF.md существует
- Проверить permissions (writable)
- Manually добавить sections если absent

### Codex unavailable

Плагин автоматически skip codex review. Sprint workflow continues.

В retrospective будет note "External review skipped".

### LSP not detecting

Проверить наличие MCP:
```
/mcp list
```

Если нет MCP но есть CLI tool (mypy, tsc) - fallback должен работать.

Если ни MCP, ни CLI - LSP checks N/A в DoD.

## Обновление

```
/plugin marketplace update shakhoff-claude-marketplace
/plugin update ai-scrum
/reload-plugins
```

Existing `.sprints/` совместимо с upgrade.
