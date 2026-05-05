# Plugin Author Guide - ai-scrum integration

Гайд для авторов плагинов которые хотят integrate с ai-scrum.

## Two integration patterns

### Pattern 1: Your plugin creates plans (planner role)

Если ваш плагин помогает с планированием (как superpowers writing-plans, prd-writer):

**Что делать**:
1. Сохраняйте plan в convention path: `docs/plans/`, `docs/prd/`, или подобный
2. Используйте recognizable structure (sections типа `## Goal`, `## Tasks`, `## Acceptance Criteria`)
3. Включайте references на existing artifacts (PRD links, ADR refs)

**Что произойдёт**:
- User может execute ваш plan через ai-scrum: `/sprint:start "..." --plan=<your-plan-path>`
- ai-scrum's plan-importer detect ваш формат и extract информацию
- task-decomposer в Mode B применит наш decomposition algorithm используя ваш plan как knowledge source

**Поддерживаемые форматы**:

#### A. Superpowers writing-plans format

```markdown
---
plan_type: feature
created_by: superpowers
---

# Feature: <Name>

## Goal
<description>

## Context
<background>

## Tasks
1. Task 1
2. Task 2

## Out of scope
- Item 1
```

#### B. PRD format

```markdown
# <Feature Name> PRD

## Problem Statement
<problem>

## Solution
<solution>

## Success Metrics
- Metric 1
- Metric 2

## Stakeholders
- Stakeholder 1
```

#### C. ADR format

```markdown
# ADR-NNN: <Title>

## Status
Accepted

## Context
<context>

## Decision
<decision>

## Consequences
<consequences>
```

#### D. Generic markdown plan

Любой markdown с recognizable lists или tasks секциями. plan-importer применит heuristics.

### Pattern 2: Your plugin executes during sprint (executor role)

Если ваш плагин может executor роль (writing code, running tasks):

**Что делать**:
1. Detect active sprint: проверить `.sprints/active/_state.json`
2. Если active sprint exists и phase = "execution" - вы должны соблюдать sprint discipline
3. Делать `/sprint:checkin "<step description>"` после significant work units
4. Обращать внимание на hook BLOCKs - они не bypassable, требуют resolution

**Detection code example**:

```python
import os
import json

def is_active_sprint():
    state_file = '.sprints/active/_state.json'
    if not os.path.exists(state_file):
        return False
    
    with open(state_file) as f:
        state = json.load(f)
    
    return state.get('phase') == 'execution' and state.get('active_task')

def get_active_task():
    if not is_active_sprint():
        return None
    
    with open('.sprints/active/_state.json') as f:
        state = json.load(f)
    
    return state.get('active_task')
```

**Checkin pattern**:

```python
import subprocess

def sprint_checkin(description, evidence=None):
    """Make sprint checkin during work."""
    cmd = ['claude', 'sprint:checkin', f'"{description}"']
    if evidence:
        cmd.append(f'--evidence={evidence}')
    subprocess.run(cmd, check=True)
```

**Что hooks делают независимо**:

Даже если ваш плагин не делает checkins:
- `pre-tool-use-checkin`: WARN/BLOCK через 5 минут без checkin
- `pre-tool-use-test-first`: BLOCK production code edits без preceding test changes
- `stop-validation-gate`: BLOCK финальный response если sprint не closed правильно

То есть hooks enforce on tool-level - ваш плагин должен сотрудничать или будет blocked.

### Pattern 3: Your plugin defines methodology

Если ваш плагин имеет structured workflow (как sdlc-audit):

**Что делать**:
1. Add `sprint_required: true` в SKILL.md frontmatter:

```yaml
---
name: my-skill
description: ...
sprint_required: true
sprint_workflow: phase-based
---
```

2. Add methodology section:

```markdown
<!-- methodology:start -->
## Methodology checklist

### Phase 1: Discovery
- name: Read existing artifacts
  mandatory: yes
  can_skip_if: project has no docs/
  success_criteria: at least 1 artifact read or absence confirmed
  effort: XS

### Phase 2: Analysis
- name: Static analysis
  mandatory: yes
  success_criteria: tooling output saved
  effort: M
<!-- methodology:end -->
```

**Что произойдёт**:
- Когда user invokes ваш skill - ai-scrum auto-activates
- methodology-parser извлекает phases и steps
- task-decomposer creates sprint backlog using methodology
- Discipline enforced throughout

## Common scenarios

### Scenario A: User worked в superpowers, wants to execute via ai-scrum

```
User: # was in superpowers, completed brainstorming + writing-plans
User: # plan saved at docs/plans/feature-jwt-auth.md

User: /sprint:start "Implement JWT auth" --plan=docs/plans/feature-jwt-auth.md

ai-scrum: 
  Phase 0.5: plan-importer reads file
  Detects: superpowers writing-plans format (HIGH confidence)
  Extracts: goal, 6 mentioned tasks, 2 ADR references
  
  Phase 2: task-decomposer Mode B
  Applies our algorithm using imported info
  Result: 9 atomic tasks (split 2 mentioned tasks into atomic, added test infrastructure task)
  
  Phase 3: decomposition-reviewer
  APPROVED after iteration 2
  
  Phase 4+: standard sprint execution
```

### Scenario B: User has PRD but no implementation plan

```
User: /sprint:start "Implement feature X" --plan=docs/prd/feature-x-prd.md

ai-scrum:
  Phase 0.5: plan-importer detects PRD format
  Extracts: problem statement, solution, success metrics, mentioned features (5)
  
  Phase 2: task-decomposer Mode B
  Применяет наш algorithm на PRD info
  Generates: 12 atomic tasks covering все 5 features + testing + deployment
  
  Phase 3: decomposition-reviewer ревьюит
  
  Sprint execution proceeds
```

### Scenario C: ADR as supporting reference (NOT primary plan)

ADRs typically не "плёны" - это decisions. Если вызвать `--plan=ADR-005-...`:

```
ai-scrum:
  plan-importer detects ADR format
  Extracts: context, decision, consequences
  Confidence: LOW (ADR не плёны)
  Notes в imported-plan.md: "ADR это decisions, not implementation plan. 
                             User should provide implementation scope separately."
  
  task-decomposer Mode B works но heavily reliant на context-snapshot 
  и user-provided scope text
```

Better workflow для ADR scenario:
- ADR is REFERENCE not plan
- User provides implementation scope: `/sprint:start "Implement decision per ADR-005" --plan=path/to/actual-plan.md`
- Or no plan: `/sprint:start "Implement <thing> per ADR-005"` and ADR будет picked up by context-investigator

### Scenario D: No plan, pure greenfield

```
User: /sprint:start "Add user profile editing"

ai-scrum:
  Phase 0.5: skipped (no --plan)
  Phase 1: context-investigator works as usual
  Phase 2: task-decomposer Mode A (greenfield)
  Generates atomic tasks from scope text + context
  ... proceed normally ...
```

## Best practices для plugin authors

### Если вы создаёте plans

1. **Используйте standard paths** - `docs/plans/`, `docs/prd/`
2. **Стабильная структура** - используйте recognizable section headers
3. **Include references** - если plan refers to ADR or PRD, link явно
4. **Mark out of scope** - что НЕ делается в этом плане

### Если вы executor

1. **Detect active sprint** перед началом work
2. **Делайте checkins** на logical boundaries (function complete, test passing, etc.)
3. **Уважайте hook BLOCKs** - не пытайтесь обходить
4. **Используйте /sprint:test-exempt** если genuine reason для skip test-first

### Если вы defining methodology

1. **Используйте `<!-- methodology -->` blocks** - parser распознаёт
2. **Specific success criteria** - так что checkin-validator может verify
3. **Honest can_skip_if** - условия должны быть testable (не "if convenient")
4. **Effort estimates** - помогает sprint-planner accurate sizing

## Limitations

- ai-scrum не контролирует чужие плагины - integration через conventions
- plan-importer best-effort - non-standard формats могут не parse'ить хорошо
- Hooks работают на Tool API level - cannot bypass без disabling всего hooks system

## Future integration improvements

Возможные v0.2.0+ enhancements:
- Plan editing команда `/sprint:edit-plan`
- MCP-based discipline awareness (если plugins expose state via MCP)
- Bidirectional sync с superpowers (start sprint from superpowers UI)

Для запросов - GitHub Issues plugin repository.
