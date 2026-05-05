# ai-scrum

Universal sprint orchestrator для AI-агентов в Claude Code.

Применяет Scrum-like дисциплину к работе любого агента над любой задачей разработки.

## Что делает

- **Декомпозирует** входящий scope в atomic tasks с AC, DoR, DoD
- **Жёстко принуждает** к execution discipline через hooks
- **Проводит reviews** (internal SE + опциональный external Codex)
- **Обновляет HANDOFF.md** с результатами sprints
- **Генерирует HTML отчёты** с design system integration
- **Интегрируется с issue trackers** (Jira, Linear, GitHub Issues) через MCP
- **LSP integration** для type checking и references analysis

## Single Responsibility

ai-scrum **отвечает за**:
- Sprint orchestration (декомпозиция, execution, reviews, отчёты)

ai-scrum **не отвечает за**:
- Создание PRD (это другие плагины)
- Создание ADR (это adr-writer skill)
- Конкретную методологию аудита/разработки (это caller's domain)
- Issue tracker functionality (это MCPs трекеров)

## Когда использовать

### Явный вызов

```
/sprint:start "Implement project lifecycle with AI analysis"
```

ai-scrum автоматически декомпозирует, спланирует sprints, проведёт через все gates.

### Auto-activation через trigger

Любой skill может объявить:

```yaml
---
name: my-skill
sprint_required: true
sprint_workflow: phase-based
---
```

И при использовании этого skill - ai-scrum активируется автоматически.

### Backward compatibility

Skills без `sprint_required` работают normally - ai-scrum не активируется.

## Установка

См. [INSTALL.md](INSTALL.md).

## Команды

| Команда | Назначение |
|---------|------------|
| `/sprint:start` | Initialize sprint cycle |
| `/sprint:checkin` | Mark step done with description |
| `/sprint:fail` | Mark step failed with reason |
| `/sprint:skip` | Skip step with justification |
| `/sprint:fallback` | Replace step with alternative |
| `/sprint:complete` | Try to close sprint (DoD gate) |
| `/sprint:status` | Current state of active sprint |
| `/sprint:cancel` | Cancel task with retrospective |
| `/sprint:replan` | Re-do decomposition |
| `/sprint:history` | Past sprint cycles |
| `/sprint:html` | Regenerate HTML report |
| `/sprint:dod-customize` | Interactive DoD customization wizard |
| `/sprint:test-exempt` | Mark task test-exempt with reason |

## Default DoD (из коробки)

Не требует setup. Из коробки enforced:

**Mandatory** (cannot be removed):
- All sprint backlog steps marked
- Sprint goal explicitly addressed
- Increment artifacts physically exist
- HANDOFF.md updated
- Test-first compliance (production code preceded by tests)
- Test increment (≥1 test file if code changed)
- Internal SE review passed

**Conditional** (when applicable):
- External Codex review (if codex-plugin-cc installed)
- ADR for architectural decisions
- Rollback plan for risky changes
- No regressions
- LSP no errors (if LSP MCP available)
- Mutation score threshold (if mutation_testing.enabled)

## Customization

```
/sprint:dod-customize
```

Interactive wizard, не редактирование yaml. Можно **добавить** criteria, нельзя **убрать** mandatory.

## Strictness levels

В `.sprints/config.yaml`:

```yaml
strictness: strict  # default
```

- **strict** (default): hooks BLOCK, all reviews REQUIRED
- **lenient**: hooks WARN (test-first still BLOCK), internal review REQUIRED, external OPTIONAL
- **permissive**: hooks silent, reviews OPTIONAL (use only for quick experiments)

## Storage

```
.sprints/
├── config.yaml             # auto-generated, customizable
├── active/                  # current sprint cycle (gitignored)
└── archive/                 # completed cycles (committed to git)
    └── YYYY-MM-DD-HHmm-task-name/
        ├── plan.md
        ├── sprint-1.md ... sprint-N.md
        ├── retrospective.md
        ├── handoff-update.md
        └── report.html
```

Default: active gitignored, archive committed (team visibility).

## Hooks

3 hooks обеспечивают hard discipline:

- **pre-tool-use-checkin**: BLOCK/WARN if no recent checkin (5min grace)
- **pre-tool-use-test-first**: BLOCK production code without preceding test changes (non-negotiable in strict/lenient)
- **stop-validation-gate**: BLOCK final response if sprint state inconsistent

## Integration с другими плагинами и kit'ами

### claude-solo-factory kit (рекомендуется как companion)

Если в проекте уже скопирован kit (manually copied `.claude/` directory) - ai-scrum **дополняет** kit, не дублирует.

**Что kit делает (методология)**:
- TDD methodology с Red-Green-Refactor cycles
- Code review с stack-specific rules (Python/Go/Django/React)
- Verification methodology (deep "it actually works")
- 6-phase SDLC (Discovery → PRD → Architecture → Implementation → Verify → Ship)
- Karpathy code discipline rules
- ADR/PRD writing skills
- Knowledge layer architecture (specs/architecture/data-sources/wiki)

**Что ai-scrum добавляет (enforcement + state)**:
- Hard hooks (test-first BLOCK, checkin discipline, stop validation gate)
- Sprint state machine (recoverable между sessions)
- DoD validation gates с structural completeness check
- HTML reports
- Tracker integration (Jira/Linear/GitHub Issues)
- Multi-plugin orchestration

**Combined value**:
- Kit teaches HOW to do quality work
- ai-scrum ENFORCES that it actually happens
- Result: methodology + discipline = consistent quality output

### Detection

ai-scrum auto-detects kit presence:
```bash
test -d .claude/skills && echo "Kit detected"
```

### What ai-scrum does с kit detected

В каждом ai-scrum skill есть delegation pattern:

- `senior-engineer-reviewer` использует kit's `code-review` для main review + ai-scrum's extended test review
- `sprint-executor` использует kit's `tdd` skill для TDD methodology
- `dod-validator` (criterion 11 "no regressions") invokes kit's `verify` skill
- `task-decomposer` checks для kit artifacts (PRD, sprint plan от kit's sprint-planning)
- `dor-validator` suggests kit's `prd-writer` / `adr-writer` skills когда missing
- `handoff-updater` recommends knowledge routing к kit's layers

### Without kit

ai-scrum работает standalone - inline instructions, generic patterns, less rich но functional.

Recommendation в reports: "Install claude-solo-factory kit for richer methodology."

### sdlc-audit (рекомендуется)

sdlc-audit v0.2.0+ автоматически использует ai-scrum:
```
/audit:full --depth=standard
```
триггерит sprint cycle через ai-scrum.

### codex-plugin-cc (опционально)

Если установлен - используется для external Codex review каждого sprint:
```
/plugin install codex@openai-codex
```

Без него - external review skip с logging.

### LSP MCPs (опционально)

Поддерживаются:
- typescript-language-server-mcp
- pyright-mcp
- gopls-mcp
- rust-analyzer-mcp

Если ничего не установлено - fallback на CLI tools (mypy, tsc, go vet).

### Issue tracker MCPs (опционально)

Поддерживаются: jira-mcp, linear-mcp, github-issues-mcp, shortcut-mcp.

Первый запуск спрашивает opt-in. Затем автосинхронизация tasks как tickets.

## Структура

```
ai-scrum/
├── .claude-plugin/plugin.json
├── commands/                # 13 slash-команд
├── skills/                  # 19 skills
├── agents/                  # 5 subagents (fresh context)
├── hooks/                   # 4 hooks (3 enforcement + 1 tracker)
├── templates/               # 11 templates
├── config/                  # default config + strictness levels
├── README.md
└── INSTALL.md
```

## Лицензия

MIT.
