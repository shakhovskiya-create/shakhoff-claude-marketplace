# sdlc-audit - Инструкция по установке

## Через marketplace (рекомендуется)

### 1. Подключить marketplace

В Claude Code:

```
/plugin marketplace add shakhovskiya-create/shakhoff-claude-marketplace
```

### 2. Установить плагин

```
/plugin install sdlc-audit@shakhoff-claude-marketplace
```

### 3. Перезагрузить плагины

```
/reload-plugins
```

### 4. Проверить установку

```
/audit:full --help
```

## Локальная установка (для разработки)

Если нужно тестировать плагин до публикации на GitHub:

### 1. Клонировать репозиторий

```bash
git clone <marketplace-repo-url>
cd shakhoff-claude-marketplace
```

### 2. Подключить как локальный marketplace

В Claude Code в любом тестовом проекте:

```
/plugin marketplace add file:///absolute/path/to/shakhoff-claude-marketplace
```

### 3. Установить

```
/plugin install sdlc-audit@shakhoff-claude-marketplace
/reload-plugins
```

## Дополнительные зависимости

Плагин использует SAST/quality tools если они установлены. Без них работает в degraded mode.

### Python tooling

```bash
pip install ruff mypy bandit pip-audit radon vulture detect-secrets

# Опционально для deep mode
pip install mutmut

# Универсальный для всех языков
# gitleaks - https://github.com/gitleaks/gitleaks/releases
```

### JavaScript/TypeScript tooling

Большинство устанавливается через npx без необходимости установки:

```bash
# Глобально (опционально)
npm install -g eslint typescript knip madge

# В проекте (для запуска через npm scripts)
npm install --save-dev @stryker-mutator/core
```

### Go tooling

```bash
go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
go install github.com/securego/gosec/v2/cmd/gosec@latest
go install golang.org/x/vuln/cmd/govulncheck@latest
go install honnef.co/go/tools/cmd/staticcheck@latest
go install github.com/fzipp/gocyclo/cmd/gocyclo@latest
go install golang.org/x/tools/cmd/deadcode@latest

# Опционально для deep mode
go install github.com/zimmski/go-mutesting/cmd/go-mutesting@latest
```

### Codex (опционально, для /audit:codex)

```
/plugin marketplace add openai/codex-plugin-cc
/plugin install codex@openai-codex
```

Из РФ - могут быть ограничения по геоблокировке OpenAI API. Используй VPN/proxy либо fallback на DeepSeek через `OPENROUTER_API_KEY` (auto-detect codex-bridge agent).

## Конфигурация

Опционально создай `audit.config.yaml` в корне твоего проекта (не в плагине):

```bash
# В корне твоего проекта (не плагина):
cp <plugin-path>/templates/audit-config.template.yaml audit.config.yaml
# Отредактируй под свой проект
```

Базовый minimum config:

```yaml
scope:
  exclude:
    - "vendor/"
    - "**/migrations/*.py"

thresholds:
  coverage:
    statement_min: 60
```

## Первый запуск

После установки, в проекте который хочешь аудировать:

```
/audit:full --depth=quick
```

`--depth=quick` для первого раза - быстрый обзорный аудит чтобы убедиться что всё работает. Дальше можно `standard` или `deep`.

Результат будет в `docs/audit/<timestamp>/INDEX.md`.

## Проверка работоспособности

После первого аудита:

1. **Проверь что отчёт создан**: `ls docs/audit/`
2. **Открой INDEX.md** - должен быть валидный markdown
3. **Запусти `/audit:status`** - должен показать summary
4. **Открой BACKLOG.md** - findings должны иметь evidence

Если что-то не работает - сообщи через GitHub issues.

## Удаление

```
/plugin uninstall sdlc-audit
```

Отчёты в `docs/audit/` остаются - удалить вручную если не нужны.

## Обновление

```
/plugin marketplace update shakhoff-claude-marketplace
/plugin update sdlc-audit
/reload-plugins
```

## Troubleshooting

### "Tool not available"

Audit продолжит без этого tool, в отчёте будет секция "Missing tools" с инструкциями по установке.

### "/audit:codex says Codex unavailable"

В РФ - геоблок. Setup VPN/proxy или используй fallback на DeepSeek (автоматический если настроен `OPENROUTER_API_KEY`).

### Audit слишком долгий

Используй `--depth=quick` или скоупируй: `/audit:full --scope=apps/sales/`.

### False positives от tools

В `audit.config.yaml` можно downgrade severity конкретных rules. См. шаблон config.
