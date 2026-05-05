---
name: plan-importer
description: "Imports external planning artifacts (superpowers writing-plans, prd-writer outputs, manual markdown) and extracts structured information for ai-scrum's task-decomposer. Detects format heuristically. Does NOT use external plan as final decomposition - instead extracts rich input that task-decomposer applies its own algorithm to."
---

# Plan Importer

Распознаёт планы от внешних плагинов и извлекает информацию для task-decomposer.

## Когда применять

- Phase 0.5 sprint cycle (между pre-flight и context investigation)
- Когда `/sprint:start` вызван с `--plan=<path>` argument
- Когда `/sprint:find-plans` обнаружил artifact и user выбрал использовать

## Принцип работы

**Важно**: plan-importer **не принимает** внешний план как готовую декомпозицию.

ai-scrum имеет свой утверждённый алгоритм декомпозиции (atomic tasks, vertical slicing, AC, DoR validation, dependency graphs). Мы **всегда** применяем этот алгоритм.

Plan-importer извлекает **rich input** из external plan:
- Описание scope
- Mentioned tasks (как knowledge, не как final list)
- AC если они уже sformulated
- References на PRD/ADR/UX/API specs
- Constraints и риски
- Dependencies упомянутые автором

Этот rich input передаётся в task-decomposer который применяет **наш алгоритм** к нему - результат проходит через decomposition-reviewer независимо от source.

## Format detection

Определяет формат через heuristics в этом порядке:

### 1. superpowers writing-plans format

Признаки:
- Файл в `docs/plans/`, `plans/`, или `~/.local/share/claude-superpowers/`
- Содержит секции `## Goal`, `## Tasks`, `## Out of scope` (типичные для superpowers)
- Может содержать YAML frontmatter с superpowers markers

Пример структуры:
```markdown
---
plan_type: feature
created_by: superpowers
---

# Feature: User Authentication

## Goal
{description}

## Tasks
1. Set up auth schema
2. Implement login endpoint
3. ...

## Out of scope
- ...
```

### 2. prd-writer format

Признаки:
- File path mentions PRD: `docs/prd/`, `prd/`, `*-prd.md`, `prd-*.md`
- Standard PRD sections: Problem, Solution, Success Metrics, Stakeholders

### 3. ADR format

Признаки:
- Path: `docs/adr/`, `docs/architecture/adr/`, `architecture/decisions/`
- Filename: `ADR-NNN-*.md`, `NNN-*.md`
- Sections: Status, Context, Decision, Consequences

(ADR это не "план" но иногда используется как input для implementation.)

### 4. Manual markdown plan

Generic - just markdown с какими-то задачами или описанием.

Признаки:
- Не подходит под above patterns
- Любой markdown с recognizable task lists или sections

### 5. Project brief / context

Признаки:
- Path: `docs/_project-context/brief.md`, `docs/specs/brief.md`
- Sections: Background, Stakeholders, Goals

## Extraction workflow

### 1. Read и identify format

```python
def detect_format(file_path, content):
    # Path-based heuristics
    if 'plans/' in file_path or 'writing-plans' in content[:500]:
        return 'superpowers'
    if 'prd' in file_path.lower():
        return 'prd-writer'
    if re.search(r'ADR-\d+', file_path):
        return 'adr'
    if 'brief.md' in file_path or '_project-context' in file_path:
        return 'project-brief'
    
    # Content-based heuristics
    if has_sections(content, ['## Goal', '## Tasks', '## Out of scope']):
        return 'superpowers'
    if has_sections(content, ['## Problem', '## Solution', '## Success Metrics']):
        return 'prd-writer'
    
    # Generic
    return 'manual-markdown'
```

### 2. Extract structured info

Для каждого формата - format-specific parser:

```python
def extract_superpowers(content):
    return {
        'scope_description': extract_section(content, 'Goal'),
        'mentioned_tasks': extract_task_list(content, 'Tasks'),
        'out_of_scope': extract_section(content, 'Out of scope'),
        'context': extract_section(content, 'Context'),
        'constraints': extract_section(content, 'Constraints'),
    }

def extract_prd(content):
    return {
        'scope_description': extract_section(content, 'Problem') + ' ' + extract_section(content, 'Solution'),
        'success_metrics': extract_section(content, 'Success Metrics'),
        'mentioned_features': extract_features(content),
        'stakeholders': extract_section(content, 'Stakeholders'),
    }

def extract_adr(content):
    return {
        'context': extract_section(content, 'Context'),
        'decision': extract_section(content, 'Decision'),
        'consequences': extract_section(content, 'Consequences'),
        'status': extract_section(content, 'Status'),
    }

def extract_manual(content):
    # Try to find ANY useful structure
    return {
        'scope_description': content[:1000],  # first chunk as scope
        'mentioned_tasks': extract_task_list_heuristic(content),  # any numbered/bulleted lists that look like tasks
        'mentioned_acs': extract_acs_heuristic(content),  # "must", "should" sentences
    }
```

### 3. Detect references

Любой формат проверяется на наличие references:
- PRD links: `docs/prd/*`, `prd/*`, или explicit "PRD: link"
- ADR links: `ADR-NNN`, `docs/adr/*`
- Design links: Figma URLs, `design/*`
- API specs: `openapi.yaml`, `api/*.md`

```python
def extract_references(content):
    return {
        'prd_links': re.findall(r'(?:PRD|prd):\s*(\S+)', content),
        'adr_links': re.findall(r'ADR-\d+', content),
        'design_links': re.findall(r'(?:figma\.com|design/[^\s]+)', content),
        'api_links': re.findall(r'(?:openapi|api/[^\s]+\.md)', content),
    }
```

### 4. Extract dependencies между mentioned tasks

Если plan mentions tasks - попытаться найти dependencies:
- "after T1", "depends on", "blocked by", "requires"
- Order in list (sometimes implicit dep)

### 5. Save normalized output

`.sprints/active/imported-plan.md`:

```markdown
# Imported Plan

**Source**: {{ORIGINAL_PATH}}
**Format detected**: {{FORMAT}}
**Imported at**: {{TIMESTAMP}}
**Confidence**: {{HIGH | MEDIUM | LOW}}

## Original scope description

{{SCOPE_FROM_ORIGINAL}}

## Mentioned tasks (as knowledge, not final decomposition)

The following tasks were mentioned in the original plan. They serve as input information for ai-scrum's task-decomposer, which will apply its own decomposition algorithm:

1. {{Task 1 from original}}
2. {{Task 2 from original}}
...

## Mentioned acceptance criteria

{{ACS_FROM_ORIGINAL_OR_NONE}}

## References extracted

- PRD: {{links or "none mentioned"}}
- ADRs: {{links or "none mentioned"}}
- Design: {{links or "none mentioned"}}
- API specs: {{links or "none mentioned"}}

## Dependencies hinted

{{DEPS_OR_NONE}}

## Out of scope (from original)

{{OUT_OF_SCOPE_OR_NONE}}

## Constraints / risks (from original)

{{CONSTRAINTS_OR_NONE}}

## Notes for task-decomposer

This is INPUT INFORMATION, not final decomposition.

task-decomposer should:
1. Use this rich context as knowledge source
2. Apply ai-scrum's atomic task algorithm
3. May result in same tasks, more tasks (atomization), or different grouping
4. Each task gets ai-scrum-standard AC, DoR, test approach independent of source
5. decomposition-reviewer validates final result against ai-scrum quality standards

Original tasks may be:
- Used as-is if already atomic with clear AC
- Split if too coarse (e.g. "implement auth" → 5 atomic tasks)
- Reformulated if vague
- Augmented with missing AC/test approach
- Sequenced for proper dependency order
```

## Confidence assessment

```python
def assess_confidence(extracted_info, format):
    high_signals = 0
    
    if extracted_info.get('scope_description') and len(extracted_info['scope_description']) > 100:
        high_signals += 1
    
    if extracted_info.get('mentioned_tasks') and len(extracted_info['mentioned_tasks']) >= 3:
        high_signals += 1
    
    if extracted_info.get('references', {}).get('prd_links'):
        high_signals += 1
    
    if format != 'manual-markdown':
        high_signals += 1
    
    if high_signals >= 3:
        return 'HIGH'
    elif high_signals >= 1:
        return 'MEDIUM'
    else:
        return 'LOW'
```

LOW confidence:
- Could not extract clear scope
- No mentioned tasks или very few
- Plan looks malformed or empty
- task-decomposer работает преимущественно на context-snapshot, не на imported plan

## Failure modes

### Plan file does not exist

Return error to caller. Suggest valid paths:
- Check if path typo
- Run /sprint:find-plans для discovery

### Plan file empty или corrupted

Return error. Don't fabricate content.

### Format completely unknown

Fall back to 'manual-markdown' parser:
- Take first 1000 chars as scope
- Look for any list-like structures
- Confidence = LOW
- Note в imported-plan.md что format unrecognized

### Plan in foreign language (если важно)

For Russian plans (likely user case):
- Parser работает с Russian text
- Section heading detection учитывает Russian: "## Цель" вместо "## Goal", "## Задачи" вместо "## Tasks"
- Extracted info preserves original language

## Output

`.sprints/active/imported-plan.md` saved.
Returned to sprint-orchestrator который passes к task-decomposer.

## Integration с task-decomposer

task-decomposer reads `imported-plan.md` (если existed) along с context-snapshot. Применяет свой алгоритм используя imported info как enrichment, **не как replacement** for его decomposition logic.

Result: ai-scrum's quality decomposition standards applied universally, regardless of input source.

## Limitations

- Format detection heuristic - может ошибаться в edge cases
- Russian/English mixed plans парсятся, но нюансы могут теряться
- Highly structured plans (custom YAML schemas) могут требовать manual config
- Plans с executable code blocks - extracted as text, not executed

For unsupported formats - generic fallback gives reasonable result.
