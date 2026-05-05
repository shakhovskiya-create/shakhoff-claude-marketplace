---
description: "Initialize a sprint cycle for a development task. Triggers context investigation, decomposition with review, and sprint execution with full discipline gates. Use this for any methodological work. Optionally accepts --plan=<path> to import an existing plan from external plugin (superpowers, prd-writer, manual markdown)."
argument-hint: "\"<scope description>\" [--plan=<path>] [--size=auto|small|medium|large] [--strict|--lenient]"
---

# /sprint:start - Initialize sprint cycle

Запускает полный sprint cycle для задачи разработки/аудита/исследования.

## Аргументы

- `"<scope description>"` (обязательно): описание что нужно сделать. Чем конкретнее - тем лучше декомпозиция.
- `--plan=<path>` (опционально, NEW в v0.1.1): путь к существующему плану от другого плагина (superpowers `docs/plans/X.md`, prd-writer output, manual markdown). plan-importer извлечёт scope и mentioned tasks как input для нашего decomposition algorithm
- `--size=auto` (default): автоопределение размера задачи
- `--size=small`: lightweight mode для простых задач
- `--size=medium`: standard mode (default size if auto не uncertain)
- `--size=large`: full discipline + extras (large refactors, architectural changes)
- `--strict`: жёсткие hooks, все reviews required (default)
- `--lenient`: hooks warn вместо block (test-first остаётся блокирующим)

## Примеры

### Базовое использование (без external plan)

```
/sprint:start "Implement user authentication with JWT"
```

ai-scrum декомпозирует from scratch используя scope text.

### С планом от superpowers

```
/sprint:start "Implement project lifecycle" --plan=docs/plans/lifecycle-feature.md
```

ai-scrum:
1. Phase 0.5: plan-importer reads file, detects superpowers format
2. Phase 1: context-investigator работает как обычно
3. Phase 2: task-decomposer Mode B - **применяет наш algorithm используя imported plan как knowledge source**
4. Mentioned tasks могут быть split, reformulated, augmented per наши standards
5. decomposition-reviewer ревьюит финальный результат

### С планом от prd-writer

```
/sprint:start "Build feature X" --plan=docs/prd/feature-x-prd.md
```

Аналогично - plan-importer detect prd-writer format, extract scope + success metrics + features.

### Discovery plans first

Не уверен что plan существует? Используй `/sprint:find-plans` first для discovery.

## Шаги выполнения

Используй skill `sprint-orchestrator` для координации полного lifecycle.

### Phase 0: Pre-flight

1. Detect project root (.git, package.json, pyproject.toml, go.mod)
2. Read default config + .sprints/config.yaml overlay (если есть)
3. Parse `--plan=<path>` argument (если указан)
4. Initialize storage: создать `.sprints/active/`
5. Auto-add `.sprints/active/` в `.gitignore` (если auto_gitignore enabled)
6. Generate task UUID
7. Apply strictness from config или CLI flag

### Phase 0.5: Plan import (NEW в v0.1.1, выполняется только если `--plan` указан)

Применить skill `plan-importer`:
- Read plan file at `<path>`
- Detect format heuristically (superpowers, prd-writer, ADR, manual markdown, project brief)
- Extract: scope description, mentioned tasks, ACs если есть, references (PRD/ADR/UX), dependencies hints, out-of-scope
- Save normalized output к `.sprints/active/imported-plan.md`
- Set confidence level (HIGH/MEDIUM/LOW)

If `--plan` не указан - skip Phase 0.5.

### Phase 1: Context investigation

Применить skill `context-investigator`:
- Read HANDOFF.md
- Read project context brief
- Read glossary
- Detect languages, frameworks
- Project structure analysis
- Recent git activity

Output: `.sprints/active/context-snapshot.md`

If domain unclear and strict mode - ask user briefly about domain.

### Phase 2: Task decomposition

Применить skill `task-decomposer`:
- Use scope + context-snapshot
- Parse caller skill methodology section if present (через `methodology-parser`)
- Generate atomic tasks с AC, DoR fields, test approaches
- Initial sprint grouping suggestion

Output: `.sprints/active/plan.md` + `tasks/T-N.md`

### Phase 3: Decomposition review

Запусти subagent `decomposition-reviewer` (fresh context).

Iterations до APPROVED (max 5 per config):
- iteration 1: review initial decomposition
- if REVISE: task-decomposer adjusts
- repeat

После APPROVED - plan locked.

После 5 iterations без APPROVED - **escalate to user** с явным выбором accept/cancel/manual.

### Phase 4: Sprint planning

Применить skill `sprint-planner`:
- Group approved tasks into sprints
- Set goals и increments per sprint

### Phase 5+: Sprint execution loop

Для каждого sprint:
1. Pre-sprint: read HANDOFF.md
2. DoR validation для всех tasks (через `dor-validator`)
3. Task execution loop через `sprint-executor`:
   - Hooks active: pre-tool-use-checkin, pre-tool-use-test-first
   - AC verification после each task
4. DoD validation gate (через `dod-validator`) - HARD BLOCK if fails
5. Internal SE review через subagent `senior-engineer` (fresh context)
6. External Codex review (если codex-plugin-cc установлен)
7. Sprint retrospective через subagent `retrospective-author`
8. HANDOFF.md update validated через `handoff-keeper` subagent
9. Sprint close, move to next

### Phase N+1: Final wrap-up

После всех sprints:
- Final task cycle retrospective
- HTML report generation (skill `html-report-generator`):
  - Detect design system (skill `design-system-detector`)
  - Generate self-contained HTML
  - Save to `.sprints/active/report.html`
- Archive: move `.sprints/active/*` to `.sprints/archive/<TS>-<task-uuid>/`
- Final HANDOFF.md update (executive summary)

### Phase N+2: User notification

Output to user:
- Sprints summary (passed/failed)
- Total time vs estimated
- Findings count (если applicable)
- Path к HTML report
- Suggested next steps

## Размер автоопределение

В size=auto:
- ai-scrum analyzes scope text для complexity signals
- Estimates effort sum from decomposition
- Decision:
  - confidence ≥80% → use detected
  - 60-80% → use detected с note
  - <60% → ask user

## Important principles

1. **Discipline over creativity**: agents follow методологию, не improvise
2. **Hard gates**: hooks физически блокируют violations
3. **Honest reporting**: nothing claimed без evidence
4. **Ask only when truly necessary**: maximum automation
5. **Risk-aware**: явно warn где LLM не reliable

## Что НЕ делает

- Не создаёт PRD (это другой плагин)
- Не создаёт ADR (это другой плагин - но валидирует наличие)
- Не определяет конкретную методологию (это caller skill responsibility)
- Не запускает actual deployments или git commits

## Edge cases

- Если scope vague ("make it better") - returns error, нужно specific scope
- Если domain unclear - asks user briefly
- Если decomposition не достижима после 5 iterations - escalate
- Если Codex unavailable - graceful skip
- Если LSP MCP unavailable - fallback на CLI tools
