# Contributing to shakhoff-claude-marketplace

Гайд по добавлению новых плагинов и обновлению существующих.

## Структура нового плагина

Каждый плагин - отдельная директория в `plugins/`:

```
plugins/<plugin-name>/
├── .claude-plugin/
│   └── plugin.json           # манифест (обязателен)
├── commands/                 # slash-команды (опционально)
│   └── <name>.md
├── skills/                   # skills (опционально)
│   └── <name>/
│       └── SKILL.md
├── agents/                   # subagents (опционально)
│   └── <name>.md
├── hooks/                    # hooks (опционально)
│   └── hooks.json
├── templates/                # шаблоны (опционально)
├── README.md                 # описание плагина (обязательно)
└── INSTALL.md                # инструкция по установке (рекомендуется)
```

## Минимальные требования к плагину

### 1. Манифест `plugin.json`

```json
{
  "name": "<plugin-name>",
  "version": "0.1.0",
  "description": "<one-paragraph description>",
  "author": {
    "name": "Your Name",
    "email": "your@email"
  },
  "license": "MIT",
  "keywords": ["..."],
  "homepage": "..."
}
```

### 2. README.md

Должен покрывать:
- Что делает плагин
- Какие команды/skills/agents предоставляет
- Минимальный пример использования
- Зависимости (если есть)

### 3. Команды и skills

- **Команды** в `commands/` - markdown файлы с frontmatter (`description`, `argument-hint`)
- **Skills** в `skills/<name>/SKILL.md` - markdown с frontmatter (`name`, `description`)
- **Agents** в `agents/<name>.md` - markdown с frontmatter (`name`, `description`, `tools`)

## Шаги добавления плагина

### 1. Создать ветку

```bash
git checkout -b add-<plugin-name>
```

### 2. Создать структуру плагина

```bash
mkdir -p plugins/<plugin-name>/{.claude-plugin,commands,skills,agents,templates}
```

### 3. Написать манифест и README

См. шаблоны в существующих плагинах.

### 4. Зарегистрировать в marketplace.json

В `.claude-plugin/marketplace.json` добавить запись в массив `plugins`:

```json
{
  "name": "<plugin-name>",
  "source": "./plugins/<plugin-name>",
  "description": "<short description>",
  "version": "0.1.0",
  "category": "<category>",
  "tags": ["..."]
}
```

### 5. Локальное тестирование

В тестовом проекте:

```bash
# Подключить локальный marketplace (для разработки)
/plugin marketplace add file:///absolute/path/to/shakhoff-claude-marketplace

# Обновить
/plugin marketplace update shakhoff-claude-marketplace

# Установить новый плагин
/plugin install <plugin-name>@shakhoff-claude-marketplace

# Перезагрузить
/reload-plugins
```

### 6. Запустить self-audit

Если есть `sdlc-audit` плагин, можно сделать self-audit нового плагина:

```bash
cd plugins/<plugin-name>
/audit:full --depth=quick
```

### 7. Создать PR

- Описание PR должно покрывать:
  - Зачем нужен плагин (use case)
  - Какие команды добавлены
  - Какие зависимости (если есть)
  - Tested - где и как

## Соглашения

### Naming

- **Имена плагинов** - kebab-case: `sdlc-audit`, `domain-modeling`, `mcp-bridges`
- **Команды** - префикс по плагину: `/audit:full`, `/codex:review` (избегаем коллизий)
- **Skills** - kebab-case: `architecture-audit`, `findings-classifier`
- **Agents** - kebab-case: `architecture-auditor`

### Versioning

Semver:
- **0.x.y** - pre-1.0, breaking changes допустимы в minor версиях
- **1.0.0+** - stable API, breaking changes только в major

### Документация

- README на русском (внутреннее использование)
- Inline-документация в SKILL.md, commands - на русском с английскими техническими терминами
- Frontmatter всегда на английском (Claude парсит)

### Skills vs Commands vs Agents

- **Command** - точка входа для пользователя (`/foo:bar`)
- **Skill** - документ knowledge с правилами и checklists (читается Claude'ом по триггеру description)
- **Agent (subagent)** - изолированный context window для специализированной задачи, имеет ограниченный набор tools

Правило: command вызывает skill или subagent. Skill не вызывает другой skill напрямую (но может ссылаться на него).

## Self-audit перед merge

Любой добавленный плагин должен пройти проверки:

- [ ] Manifest валиден (можно протестировать через `cat plugin.json | jq .`)
- [ ] Все команды имеют frontmatter с description
- [ ] Все skills имеют frontmatter с name и description
- [ ] Все agents имеют frontmatter с name, description, tools
- [ ] README покрывает использование
- [ ] Ссылки между файлами валидны
- [ ] Нет hardcoded путей (использование относительных или конфигурируемых)
- [ ] Нет hardcoded секретов
- [ ] Tested локально

## Поддержка существующих плагинов

При обновлении существующего плагина:

1. Bump version в `plugin.json`
2. Обновить marketplace.json (sync version)
3. CHANGELOG.md в плагине (если есть)
4. PR с описанием изменений

Breaking changes - всегда major version bump + миграция в README.

## Удаление плагина

Если плагин deprecated:

1. Пометить в README плагина: "**DEPRECATED**: use X instead"
2. В `marketplace.json` добавить флаг `deprecated: true`
3. Через 1 release cycle - удалить из marketplace
