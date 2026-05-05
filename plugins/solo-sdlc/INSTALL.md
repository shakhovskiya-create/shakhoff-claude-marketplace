# solo-sdlc - Установка

## Через marketplace

### 1. Подключить marketplace

```
/plugin marketplace add shakhovskiya-create/shakhoff-claude-marketplace
```

### 2. Установить плагин

```
/plugin install solo-sdlc@shakhoff-claude-marketplace
```

### 3. Перезагрузить

```
/reload-plugins
```

### 4. Скопировать MASTER_CONFIG в проект

Plugin содержит `docs/MASTER_CONFIG.md` - **философию** kit'а с hard rules. После установки:

```bash
# В корне проекта
cp ~/.claude/plugins/solo-sdlc/docs/MASTER_CONFIG.md .claude/CLAUDE.md
```

Или **merge** с существующим `.claude/CLAUDE.md` если он есть.

### 5. Проверить установку

```
/audit-config
```

Должен проанализировать `.claude/` setup и сказать что в порядке.

## Опциональные зависимости

### ai-scrum plugin (highly рекомендуется)

solo-sdlc + ai-scrum = best combination:

```
/plugin install ai-scrum@shakhoff-claude-marketplace
```

ai-scrum auto-detects solo-sdlc и delegates методологию.

Без ai-scrum - solo-sdlc работает standalone, но без hard discipline hooks.

### LSP servers (рекомендуется)

После install - run kit's lsp-setup skill:

В Claude Code:
```
Apply skill `lsp-setup`
```

Skill автоматически configure LSP for project's languages.

### MCP servers

Plugin не требует specific MCPs, но рекомендует:

- **wiki-skills** (kfchou/wiki-skills) - long-term knowledge wiki
- **Context7** - fresh docs для libraries
- **Playwright** - для visual verification (verify skill)

Установка:
```
/plugin marketplace add kfchou/wiki-skills
/plugin install wiki-skills@kfchou/wiki-skills
```

## Migration from manual kit copy

Если проект уже имеет `.claude/` от ручной копии kit'а:

### Вариант A: Postupенный (рекомендуется)

1. Установить plugin (skills/commands/agents из plugin override локальные copies)
2. Запустить `/audit-config` для проверки конфликтов
3. Постепенно убирать local copies из `.claude/skills/`, `.claude/agents/` etc.
4. Сохранить `.claude/CLAUDE.md` (это project-specific config)
5. Добавить новые `.claude/CLAUDE.md` правила специфичные для проекта

### Вариант B: Clean slate

```bash
# Backup existing
mv .claude .claude.backup

# Init fresh
mkdir .claude
# Copy MASTER_CONFIG
cp ~/.claude/plugins/solo-sdlc/docs/MASTER_CONFIG.md .claude/CLAUDE.md

# Plugin handles остальное
```

### Вариант C: Hybrid (если нужна совместимость)

Если в проекте есть team members кто не используют plugin marketplace - keep kit copies. Plugin будет дополнять, не replacing.

См. companion zip ниже.

## Companion zip для existing projects

Для projects где kit copied manually и хочется добавить **только** новый plugin функционал (новые skills которые добавили в plugin) - можно скачать companion zip:

```
github.com/shakhovskiya-create/shakhoff-claude-marketplace/releases/latest
shakhoff-companion.zip
```

Содержит:
- `MASTER_CONFIG-update.md` - изменения для CLAUDE.md
- `additional-skills/` - skills which были added since original kit
- `apply-companion.sh` - script для apply изменений

## Troubleshooting

### Skills не применяются

Проверить что plugin loaded:
```
/plugin list
```

Должен показать `solo-sdlc v1.0.0`.

### Conflicts с manually copied kit

Run `/audit-config` - покажет conflicts. Decide:
- Keep plugin (recommended) - remove local copies
- Keep local - might miss plugin updates
- Hybrid - manual conflict resolution

### Hooks не срабатывают

Plugin hooks executable. Если возникли issues - проверить permissions:
```bash
chmod +x ~/.claude/plugins/solo-sdlc/hooks/*.sh
```

(Marketplace install обычно сохраняет permissions автоматически.)

### Project-specific configurations

После plugin install:
- `.claude/CLAUDE.md` - project rules (override plugin defaults)
- `.claude/settings.json` - project hook settings
- `docs/specs/<feature>/` - per-feature artifacts

Plugin не trogает project files - только provides skills/agents/commands.

## Обновление

```
/plugin marketplace update shakhoff-claude-marketplace
/plugin update solo-sdlc
/reload-plugins
```

Existing project artifacts (docs/specs/, etc.) совместимы с upgrades.

## Удаление

```
/plugin uninstall solo-sdlc
```

Project's `.claude/` directory остаётся - удалить вручную если не нужно.

Project's `docs/` directory не trotogается plugin.
