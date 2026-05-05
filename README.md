# shakhoff-claude-marketplace

Marketplace плагинов Claude Code для AI-driven разработки.

## Что внутри

| Plugin | Что делает | Версия |
|--------|------------|--------|
| [sdlc-audit](plugins/sdlc-audit/) | Глубокий разовый SDLC-аудит проекта от архитектуры до бизнес-логики. Поддерживает Python, JS/TS, Go. | 0.1.0 |

## Установка

### 1. Подключить marketplace

В Claude Code:

```
/plugin marketplace add shakhovskiya-create/shakhoff-claude-marketplace
```

### 2. Установить нужные плагины

```
/plugin install sdlc-audit@shakhoff-claude-marketplace
```

### 3. Перезагрузить плагины

```
/reload-plugins
```

## Использование плагинов

### sdlc-audit

Полный аудит проекта:

```
/audit:full --depth=standard
```

Точечный аудит:

```
/audit:architecture
/audit:domain
/audit:code
/audit:tests
/audit:security
/audit:docs
/audit:deploy
```

Применение фиксов:

```
/audit:fix next
/audit:fix CRITICAL-001
/audit:fix --severity=BLOCKER
```

Подробная документация в [plugins/sdlc-audit/README.md](plugins/sdlc-audit/README.md).

## Структура репозитория

```
shakhoff-claude-marketplace/
├── .claude-plugin/
│   └── marketplace.json       # манифест маркетплейса
├── plugins/
│   └── sdlc-audit/            # плагин полного SDLC аудита
│       ├── .claude-plugin/plugin.json
│       ├── commands/          # 11 команд
│       ├── skills/            # 14 skills
│       ├── agents/            # 8 subagents
│       ├── templates/         # шаблоны отчётов
│       ├── README.md
│       └── INSTALL.md
├── .claude/                   # audit config для самого репо
├── README.md                  # этот файл
├── CONTRIBUTING.md            # как добавлять новые плагины
├── LICENSE
└── .gitignore
```

## Локальная разработка

Если нужно тестировать плагин до публикации на GitHub:

```bash
git clone https://github.com/shakhovskiya-create/shakhoff-claude-marketplace
cd shakhoff-claude-marketplace

# В Claude Code в любом тестовом проекте
/plugin marketplace add file:///absolute/path/to/shakhoff-claude-marketplace
/plugin install sdlc-audit@shakhoff-claude-marketplace
```

## Добавление нового плагина

См. [CONTRIBUTING.md](CONTRIBUTING.md).

## Философия

Marketplace построен вокруг идеи **плагин = набор инструментов для одной задачи**:

- Plugin содержит commands, skills, agents и templates вместе
- Один плагин = одна задача (audit, design system, deployment, и т.д.)
- Плагины устанавливаются independently - используй только то что нужно конкретному проекту
- Универсальные плагины - не привязаны к конкретному стеку или домену; агент сам определяет специфику проекта через project context

## Лицензия

MIT - см. [LICENSE](LICENSE).

## Поддержка

Issues и feature requests - GitHub Issues этого репо.
# shakhoff-claude-marketplace
# shakhoff-claude-marketplace
