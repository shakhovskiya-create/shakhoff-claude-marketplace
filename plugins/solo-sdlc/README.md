# solo-sdlc

Complete SDLC kit для solo developers использующих Claude Code.

Был раньше распространён как kit (manual copy в `.claude/`). Теперь first-class plugin в marketplace.

## Что делает

Полный software development lifecycle для solo developer работающего с Claude Code:

```
1. Discovery     (interview)        ← What does user want?
2. Requirements  (prd-writer)        ← Detailed PRD with acceptance criteria
3. Architecture  (architecture +    ← System design with C4 diagrams + ADRs
                  ddd-modeling +
                  adr-writer)
4. Implementation (tdd +            ← TDD with Red-Green-Refactor
                   code-discipline)   + Karpathy code rules
5. Verification  (verify +           ← Deep verify ("does it really work?")
                  code-review)        + Multi-perspective review
6. Ship          (commit-push-pr +   ← Conventional commits, PR, /babysit
                  babysit)
```

## Философия

**Hard rules** (non-negotiable):
- Plan first - any 3+ step task starts with plan
- Stop on failure - never push through broken state
- One task = one sub-agent
- Verification mandatory - no "should work" allowed
- TDD red-green - watch tests fail, then pass
- DDD vocabulary - use ubiquitous language from glossary
- Source data first - investigate once, save findings

**Karpathy code discipline**:
1. Minimum code that solves the problem
2. Surgical changes (touch only what's needed)
3. Surface assumptions (ask, don't invent)
4. Goal-driven execution (define verification before starting)

**Recommendation imperative**:
- After every phase, every implementation, every review - output critical analysis
- Critical feedback over validation

## Skills (19)

### Phase 1-3 (планирование)
- **interview** - extract spec from natural language description
- **prd-writer** - structured PRD with FR + NFR + acceptance criteria
- **user-stories** - INVEST stories from PRD
- **sprint-planning** - ordered, dependency-respecting plan
- **architecture** - C4 diagrams + design decisions
- **ddd-modeling** - bounded contexts, aggregates, ubiquitous language
- **adr-writer** - architectural decision records (NNNN-decision-slug)
- **design-md** - design system token contract (DESIGN.md)

### Phase 4-5 (исполнение и проверка)
- **tdd** - strict Red-Green-Refactor cycles
- **code-discipline** - Karpathy rules per edit
- **mock-fidelity** - pixel-equivalent UI from mockups
- **verify** - deep "does it actually work?" methodology
- **code-review** - multi-perspective с stack rules
- **continuous-improvement** - critical analysis after every phase

### Поддерживающие skills
- **lsp-setup** - configure Language Server Protocol
- **wiki-workflow** - knowledge layer architecture
- **data-source-research** - investigate DB/API once, save reference
- **documentation** - README/API docs/runbooks
- **overnight-loop** - autonomous multi-hour runs

## Agents (13)

Specialized sub-agents для разных задач:

- **system-architect** - architecture decisions
- **product-analyst** - business requirements
- **database-architect** - schema design
- **backend-django, backend-go, backend-python** - language-specific
- **frontend-react, frontend-vue** - UI implementation
- **mock-implementer** - implement from mockups
- **data-investigator** - explore data sources
- **debugger** - systematic debugging
- **verifier** - run verify methodology
- **code-reviewer** - multi-lens review

## Commands (9)

| Команда | Назначение |
|---------|------------|
| `/new-feature <description>` | Start new feature - runs full SDLC pipeline |
| `/sprint-plan <feature>` | Plan sprint from current backlog |
| `/implement-mock <mockup>` | Pixel-equivalent UI from mockup |
| `/verify-app` | Run full verification (tests, app run, AC) |
| `/investigate-db <source>` | Investigate data source ONCE, save reference |
| `/commit-push-pr [title]` | Commit + push + open PR |
| `/babysit` | Watch PRs, respond to reviews, keep rebased |
| `/overnight <scope>` | Autonomous overnight run with guardrails |
| `/audit-config` | Audit `.claude/` setup для drift и conflicts |

## Hooks (3)

- **pre-tool-use** - blocks dangerous bash (rm -rf /, DROP TABLE, force push)
- **post-tool-use** - auto-format files (prettier, ruff, gofmt, rustfmt)
- **session-start** - inject context about features-in-progress

## Master configuration

Plugin includes `docs/MASTER_CONFIG.md` (was `.claude/CLAUDE.md` в kit). Это **manifest** философии и hard rules. После установки plugin'а - copy его содержимое в проект's `.claude/CLAUDE.md`:

```bash
cp ~/.claude/plugins/solo-sdlc/docs/MASTER_CONFIG.md .claude/CLAUDE.md
```

Или включи в существующий CLAUDE.md проекта.

## Используется с ai-scrum (рекомендуется)

solo-sdlc + ai-scrum = **best of both**:

- solo-sdlc teaches HOW to do quality work (методология)
- ai-scrum ENFORCES that it actually happens (hard hooks, sprint state)

Combined value:
- TDD methodology (solo-sdlc) + test-first hard hook (ai-scrum) = можно учить TDD и физически блокировать violations
- code-review skill (solo-sdlc) + extended test review (ai-scrum) = full code review с fake test detection
- verify skill (solo-sdlc) + DoD validator (ai-scrum) = deep verification + structural completeness check

ai-scrum plugin auto-detects solo-sdlc presence and delegates методологию к нему.

См. ai-scrum README для details on integration.

## Structure

```
solo-sdlc/
├── .claude-plugin/plugin.json
├── README.md
├── INSTALL.md
├── skills/                  # 19 skills
├── agents/                  # 13 sub-agents
├── commands/                # 9 slash-commands
├── hooks/                   # 3 hooks (safety, formatter, session-start)
├── docs/
│   └── MASTER_CONFIG.md    # CLAUDE.md template (philosophy + hard rules)
└── examples/                # design-system example
```

## Migration from kit

Если у тебя проект с manually copied kit в `.claude/`:

1. Install plugin: `/plugin install solo-sdlc@shakhoff-claude-marketplace`
2. **Не удаляй** `.claude/` - plugin работает параллельно
3. Plugin overrides будут priority над kit copies
4. Можешь постепенно убирать kit copies (skills, agents, commands, hooks)

См. `docs/MIGRATION.md` для подробных инструкций.

## Лицензия

MIT.
