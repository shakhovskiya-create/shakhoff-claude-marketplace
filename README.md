# shakhoff-claude-marketplace

Marketplace плагинов Claude Code для AI-driven разработки.

## Что внутри

| Plugin | Что делает | Версия |
|--------|------------|--------|
| [solo-sdlc](plugins/solo-sdlc/) | Полный SDLC kit: Discovery → Requirements → Architecture → Implementation → Verification → Ship. TDD, code-review, ADR/PRD writers, DDD, design-system, overnight-loop, Karpathy code discipline. Эмитит machine-readable verification reports. | 1.1.0 |
| [sdlc-audit](plugins/sdlc-audit/) | Глубокий разовый SDLC-аудит (architecture, domain, code, tests, security, docs, deploy + perf, ux/a11y). Multi-language: Python, JS/TS, Go. Trends across snapshots, business-weighted prioritization, sprint-bridge. | 0.3.0 |
| [ai-scrum](plugins/ai-scrum/) | Универсальный sprint orchestrator: context investigation, decomposition с AC/DoR/DoD, hard execution gates (test-first, checkin, validation), internal SE review, Codex+DeepSeek external review, HTML report, LSP bridge, tracker MCP, sprint metrics, replay/fork, /sprint:doctor preflight. | 0.2.0 |

Плагины комплементарны:
- `solo-sdlc` — методология и agents для каждой фазы.
- `ai-scrum` — гейты и discipline state-machine поверх любой методологии.
- `sdlc-audit` — разовый health-check; backlog можно execute через `ai-scrum`.

## Установка

### 1. Подключить marketplace

```
/plugin marketplace add shakhovskiya-create/shakhoff-claude-marketplace
```

### 2. Установить нужные плагины

```
/plugin install solo-sdlc@shakhoff-claude-marketplace
/plugin install sdlc-audit@shakhoff-claude-marketplace
/plugin install ai-scrum@shakhoff-claude-marketplace
```

### 3. Перезагрузить плагины

```
/reload-plugins
```

## Использование

### solo-sdlc

```
/solo-sdlc:new-feature        # запустить полный pipeline
/solo-sdlc:verify-app          # верификация перед ship
/solo-sdlc:commit-push-pr      # commit + push + PR
/solo-sdlc:overnight           # autonomous batch run
```
Подробно — [plugins/solo-sdlc/README.md](plugins/solo-sdlc/README.md).

### sdlc-audit

```
/audit:full --depth=standard
/audit:architecture
/audit:security
/audit:fix next
/audit:codex <what>            # second opinion via Codex
```
Подробно — [plugins/sdlc-audit/README.md](plugins/sdlc-audit/README.md).

### ai-scrum

```
/sprint:doctor                 # preflight: hooks, LSP, Codex, tracker
/sprint:start "<scope>"
/sprint:from-ticket <id|url>   # bootstrap from Jira/Linear/GitHub Issue
/sprint:checkin "<progress>"
/sprint:complete               # DoD gate + reviews + retro
/sprint:status
/sprint:edit-plan <path>       # tighten AC, split tasks before lock
/sprint:loop                   # autonomous cadence-aware execution
/sprint:metrics                # cross-cycle dashboards
/sprint:replay <cycle-id>      # walk an archived cycle
/sprint:fork <cycle-id> "<r>"  # what-if rerun
/sprint:codex-status           # primary vs. fallback review pipeline
```
Подробно — [plugins/ai-scrum/README.md](plugins/ai-scrum/README.md).

### Cross-plugin contracts

См. [docs/CONTRACTS.md](docs/CONTRACTS.md). Schemas — `schemas/*.json`.
Run `./scripts/validate-marketplace.sh` for self-audit. CI: `.github/workflows/validate.yml`.

## Структура репозитория

```
shakhoff-claude-marketplace/
├── .claude-plugin/
│   └── marketplace.json       # манифест маркетплейса
├── .github/workflows/         # validate + health CI
├── docs/
│   └── CONTRACTS.md           # cross-plugin artefact contracts
├── plugins/
│   ├── _shared/               # shared rubrics (TDD, code-review, verification)
│   ├── solo-sdlc/             # SDLC pipeline + skills/agents
│   ├── sdlc-audit/            # глубокий аудит + perf/ux + trends + sprint bridge
│   └── ai-scrum/              # sprint orchestrator + hooks + metrics + replay
├── schemas/                   # JSON-schemas (marketplace, plugin, hooks, plan,
│                              #   sprint-task, prd, audit-finding, verification-report)
├── scripts/
│   ├── validate-marketplace.sh  # self-audit
│   ├── health.sh                # plugin health snapshot
│   └── new-plugin.sh            # scaffold a new plugin
├── .claude/                   # audit config for self-audit
├── README.md                  # этот файл
├── CONTRIBUTING.md            # как добавлять плагины
├── CHANGELOG.md               # release notes
├── LICENSE
└── .gitignore
```

## Локальная разработка

```bash
git clone https://github.com/shakhovskiya-create/shakhoff-claude-marketplace
cd shakhoff-claude-marketplace

# В любом тестовом проекте
/plugin marketplace add file:///absolute/path/to/shakhoff-claude-marketplace
/plugin install solo-sdlc@shakhoff-claude-marketplace
```

## Добавление нового плагина

См. [CONTRIBUTING.md](CONTRIBUTING.md).

## Философия

Один плагин = один контракт. Плагины устанавливаются independently — бери только то, что нужно. Универсальные, не привязаны к стеку. Контекст агент сам собирает из проекта.

## Лицензия

MIT — см. [LICENSE](LICENSE).

## Поддержка

Issues и feature requests — GitHub Issues этого репо.
