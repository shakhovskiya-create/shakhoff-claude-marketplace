---
description: "Search project for existing planning artifacts (superpowers plans, PRDs, ADRs, manual markdown plans). Suggests using found plans as input to /sprint:start. Use when you suspect a plan exists but unsure of path, or when continuing work from another plugin."
argument-hint: "[--recent=<minutes>] [--type=plan|prd|adr|all]"
---

# /sprint:find-plans - Discover planning artifacts

Найти existing plans в проекте от различных плагинов планировщиков.

## Аргументы

- `--recent=<minutes>` (опционально): искать только модифицированные за последние N минут (default: 1440 = 24 hours)
- `--type=<plan|prd|adr|all>` (опционально, default `all`): тип артефактов для поиска

## Когда использовать

- После работы в superpowers и теперь хочешь execute план через ai-scrum
- Не помнишь точный путь plan файла
- Хочешь см. какие planning artifacts существуют в проекте
- Continue работу от другого agent/session

## Search paths и patterns

Поиск проходит по convention paths:

### Plans (superpowers и другие)

- `docs/plans/*.md`
- `plans/*.md`
- `~/.local/share/claude-superpowers/*.md`
- `**/*.plan.md`
- `**/*-plan.md`
- `**/plan.md`
- `**/feature-*.md`

### PRDs

- `docs/prd/*.md`
- `prd/*.md`
- `**/*-prd.md`
- `**/prd-*.md`
- `docs/specs/*.md`

### ADRs

- `docs/adr/*.md`
- `docs/architecture/adr/*.md`
- `architecture/decisions/*.md`
- `**/ADR-*.md`

### Project briefs / context

- `docs/_project-context/brief.md`
- `docs/specs/_project-context/brief.md`
- `PROJECT.md`
- `BRIEF.md`

## Шаги выполнения

### 1. Search filesystem

```bash
# По типу:
case $TYPE in
    plan|all)
        find . -type f \( -path "*/plans/*.md" -o -name "*.plan.md" -o -name "*-plan.md" -o -name "feature-*.md" \) -not -path '*/node_modules/*' -not -path '*/.venv/*' -not -path '*/.git/*'
        ;;
    prd|all)
        find . -type f \( -path "*/prd/*.md" -o -name "*-prd.md" -o -name "prd-*.md" \) -not -path '*/node_modules/*' -not -path '*/.git/*'
        ;;
    adr|all)
        find . -type f \( -path "*/adr/*.md" -o -name "ADR-*.md" \) -not -path '*/node_modules/*' -not -path '*/.git/*'
        ;;
esac
```

### 2. Filter by recency

Применить `--recent` filter:
- `find ... -mmin -<N>` для recent

### 3. Detect format и extract metadata

Для каждого found file - quick check:
- File size
- Last modified time
- First few lines (для description heuristic)
- Format detection через plan-importer's logic

### 4. Display results

```
Found 4 planning artifacts in this project:

  1. docs/plans/feature-jwt-auth.md
     Format: superpowers writing-plans
     Modified: 2 hours ago
     Size: 4.2 KB
     Preview: "# Feature: JWT Authentication\n\n## Goal\nReplace session-based auth..."

  2. docs/prd/lifecycle-prd.md
     Format: prd-writer
     Modified: 1 day ago
     Size: 8.7 KB
     Preview: "# Project Lifecycle PRD\n\n## Problem Statement..."

  3. docs/architecture/adr/ADR-005-database-choice.md
     Format: ADR
     Modified: 3 days ago
     Size: 1.8 KB
     Preview: "# ADR-005: Database Choice\n\n## Status\nAccepted..."

  4. docs/_project-context/brief.md
     Format: project-brief
     Modified: 1 week ago
     Size: 12.4 KB
     Preview: "# Project Context Brief\n\n## Background..."

Action options:
  - /sprint:start "<scope>" --plan=<path>     Use one of these as plan input
  - /sprint:edit-plan <path>                  Edit a found plan before sprint start (NEW)
  - Manually start without external plan: /sprint:start "<scope>"
```

### 5. Suggest next action

Based on found artifacts:
- If recent superpowers plan exists - suggest using it
- If PRD without plan - suggest creating sprint plan from PRD
- If only ADR - note "ADRs are decisions, not plans - typically used as references in tasks"

## Special: edit before use

Если user хочет edit найденный план до использования:

```
/sprint:edit-plan docs/plans/feature-jwt-auth.md
```

(This calls /sprint:edit-plan command - planned for v0.1.2 separately. For now: edit manually then /sprint:start --plan=<path>)

## Output

Список found plans к user в чат.

Не auto-trigger sprint cycle - user должен явно вызвать `/sprint:start --plan=<path>`.

Это design decision: discovery должен be intentional, не magic auto-pickup.

## Performance

Search ограничен:
- Default depth 5 levels
- Skip node_modules, .venv, .git
- Limited to known convention paths first, fallback to broader search
- Total search должен complete in <5s даже для крупных проектов

## Edge cases

### Found 0 plans

```
No planning artifacts found in this project.

Options:
  1. Use /sprint:start "<scope>" without external plan (ai-scrum decomposes from scope text)
  2. Install plan-creating plugin (superpowers, prd-writer, etc.)
  3. Check different paths: /sprint:find-plans --recent=10080  (1 week)
```

### Found too many

If >20 found - show top 10 most recent, suggest narrowing.

### Foreign language plans

Plans in Russian/other languages работают normally - plan-importer parses them.

Display preview shows first chars regardless of language.

## Integration с другими плагинами

Эта команда специально discovers plans от:
- obra/superpowers (writing-plans skill output)
- любой prd-writer плагин
- adr-writer плагины
- любой плагин который писал markdown в стандартные пути

Если плагин использует non-standard paths - не найдём, но это редкий case.
