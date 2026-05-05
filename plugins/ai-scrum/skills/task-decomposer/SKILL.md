---
name: task-decomposer
description: "Decomposes high-level scope into atomic tasks with AC, DoR fields, test approaches, and dependencies. Operates in two modes: greenfield (from scope text) or enrichment (using imported external plan as input). Always applies ai-scrum's decomposition algorithm regardless of source - external plans are knowledge input, not final decomposition."
---

# Task Decomposer

Разбивает high-level scope на атомарные задачи с AC и зависимостями.

## Когда применять

- Phase 2 sprint cycle, после context-investigator
- Запускается sprint-orchestrator'ом

## Two modes

### Mode A: Greenfield decomposition

Когда нет внешнего плана:
- Input: scope description (text от user или caller skill)
- Decompose с нуля используя ai-scrum algorithm

### Mode B: Enrichment mode (NEW в v0.1.1)

Когда есть imported external plan (от plan-importer):
- Input: scope description + imported plan info (`.sprints/active/imported-plan.md`)
- **Apply ai-scrum algorithm** независимо от формата источника
- Используем imported info как **knowledge source**, не как final decomposition
- Результат: ai-scrum-standard tasks, потенциально похожие на mentioned в imported plan но возможно reformulated/split/augmented

## Принцип "always apply our algorithm"

**Важно**: даже если imported plan содержит готовый task list - мы **не** используем его as-is.

Причины:
- ai-scrum имеет утверждённый алгоритм декомпозиции (atomic, vertical slicing, AC, DoR)
- Плагины-плановики (superpowers и др.) могут не следовать этим стандартам
- Single Responsibility: ai-scrum отвечает за качество decomposition

Что мы делаем:
- Читаем mentioned tasks как **kontext** (понимаем что автор хотел)
- Применяем наш алгоритм атомизации
- Может оказаться что наша декомпозиция совпадает (если оригинал был хорош)
- Может оказаться что мы split одну mentioned task на 3 атомарных
- Может оказаться что мы reformulate vague mentioned task в specific
- Может оказаться что мы add tasks которых не было (например testing tasks)

## Inputs

### Mode A inputs

1. Scope description (text)
2. Context snapshot из `.sprints/active/context-snapshot.md`
3. Caller methodology (если caller skill имеет `<!-- methodology -->` секцию)

### Mode B inputs

1. Scope description (text - может быть копией из imported plan goal)
2. **Imported plan info** из `.sprints/active/imported-plan.md` (от plan-importer)
3. Context snapshot из `.sprints/active/context-snapshot.md`
4. Caller methodology (если есть)

## Decomposition principles

### Atomic tasks

Каждая task должна быть:
- **Atomic**: 1-2 day max effort. Если больше - decompose further
- **Specific outcome**: clear deliverable
- **Independently testable**: AC can be verified standalone
- **No "горизонтальные" tasks**: vertical slicing (полная фича) > horizontal (по слоям)

### Examples

**Good decomposition** (vertical slicing):
```
T1: User can register with email
T2: User can verify email
T3: User can login
T4: User can reset password
```

**Bad decomposition** (horizontal):
```
T1: Add database tables
T2: Add API endpoints
T3: Add UI forms
T4: Add validation
```

Why: horizontal makes everything dependent on everything, no incremental value.

### Test-first awareness

Каждая task должна иметь **test approach** в DoR:
- Что тестируется
- Как тестируется (unit / integration / e2e)
- Какие edge cases покрываются

Это требование test-first enforcer hook'а - без test approach hook позже заблокирует код.

## Workflow

### 1. Read inputs

- Scope description
- context-snapshot.md
- Caller methodology section (через methodology-parser)
- **NEW**: imported-plan.md от plan-importer (если existed - Mode B activated)

### 2. Determine mode

```python
if exists(".sprints/active/imported-plan.md"):
    mode = "enrichment"  # Mode B
    imported_info = read_imported_plan()
else:
    mode = "greenfield"  # Mode A
    imported_info = None
```

### 3. Identify deliverable boundaries

Что должно "появиться" на конце? Группировать по vertical slices.

In Mode B - используем imported scope description как primary; mentioned tasks как hint о boundaries; out_of_scope для exclusions.

### 4. Apply ai-scrum decomposition algorithm

**Тот же алгоритм для обоих modes**. Mode B просто имеет более rich input.

Each task имеет:

```yaml
id: T{N}
title: "Short imperative description"
description: "What and why"
acceptance_criteria:
  - "Specific, testable AC"
  - "Another AC"
test_approach: |
  Type: unit | integration | e2e | property-based
  What: тестируется function/flow X
  How: assert Y when Z
effort: XS | S | M | L
dependencies:
  - T-X (if blocks)
external_refs:
  prd: link or "not required - reason"
  adr: link or "expected: ADR title"
  design: link or "no UI"
risks:
  - "Risk 1"
imported_from:  # NEW - only in Mode B
  source_mention: "Original mention in imported plan"
  transformation: "as-is | atomized | reformulated | added"
```

### 5. Mode B specific: enrichment logic

Для каждого mentioned task в imported plan:

```python
def process_imported_task(mentioned_task, our_atomic_check):
    if is_already_atomic(mentioned_task):
        # Use as-is, but enrich with AC, DoR, test approach
        result_task = enrich_with_ac_dor(mentioned_task)
        result_task.transformation = "as-is"
        return [result_task]
    
    elif is_too_coarse(mentioned_task):
        # Split into atomic tasks
        atomic_tasks = split_into_atomic(mentioned_task)
        for t in atomic_tasks:
            t.transformation = "atomized"
        return atomic_tasks
    
    elif is_vague(mentioned_task):
        # Reformulate с specific AC
        reformulated = reformulate(mentioned_task)
        reformulated.transformation = "reformulated"
        return [reformulated]
    
    else:
        # Default: enrich with our standards
        return [enrich_with_ac_dor(mentioned_task)]

# Also: add tasks not in imported plan if our algorithm requires them
# Examples:
# - Test increment task if imported plan doesn't include testing
# - Migration rollback task if imported plan adds destructive change
# - Documentation task if imported plan has user-facing changes
```

### 6. Detect inter-task dependencies

- T2 needs T1 done first
- Build dependency graph
- Detect cycles (FAIL if found - require redesign)
- In Mode B: respect dependencies hinted в imported plan, but verify они correct

### 7. Group into sprints

Sprint grouping rules:
- Sprint should have logical theme
- Tasks in same sprint should be testable together at end
- Sprints don't have circular dependencies
- Size: 3-7 tasks per sprint typically

### 8. Estimate per task and per sprint

Effort scale:
- XS: <30 min
- S: 30 min - 2h
- M: 2-8h
- L: 1-3 days
- XL: 1+ week (probably should be re-decomposed)

Sprint estimate = sum of task estimates + 20% overhead для review/handoff.

### 9. Generate plan

Output: `.sprints/active/plan.md` через template `plan.template.md`.

Per task: `.sprints/active/tasks/T{N}.md` через `task.template.md`.

In Mode B - plan.md также включает раздел "Source plan" с reference на imported-plan.md.

## Integration с claude-solo-factory kit (если установлен)

Если в проекте есть kit с уже отработавшими skills (interview, prd-writer, architecture, user-stories, sprint-planning) - в проекте **могут существовать готовые artifacts**:

- `docs/specs/<feature>/brief.md` - brief от interview skill
- `docs/specs/<feature>/prd.md` - PRD от prd-writer
- `docs/architecture/<feature>/design.md` - architecture
- `docs/architecture/adr/*.md` - ADRs
- `docs/user-stories/<feature>/stories.md` - user stories
- `docs/sprints/<feature>/plan.md` - sprint plan от kit's sprint-planning

### Detection при decomposition

```python
def detect_kit_artifacts(scope_keywords):
    artifacts = {}
    
    # Try to identify feature slug from scope
    feature_slug = extract_feature_slug(scope_keywords)
    
    if exists(f'docs/specs/{feature_slug}/brief.md'):
        artifacts['brief'] = f'docs/specs/{feature_slug}/brief.md'
    
    if exists(f'docs/specs/{feature_slug}/prd.md'):
        artifacts['prd'] = f'docs/specs/{feature_slug}/prd.md'
    
    if exists(f'docs/sprints/{feature_slug}/plan.md'):
        artifacts['sprint_plan'] = f'docs/sprints/{feature_slug}/plan.md'
    
    if exists(f'docs/user-stories/{feature_slug}/stories.md'):
        artifacts['stories'] = f'docs/user-stories/{feature_slug}/stories.md'
    
    return artifacts
```

### Использование kit artifacts

#### Если sprint plan от kit's sprint-planning existed

Это **best case** - plan уже существует. **Apply Mode B (enrichment)**:
1. Read kit's sprint plan
2. Treat как imported plan (как через --plan argument)
3. Apply наш decomposition algorithm на mentioned stories
4. Each story из kit gets ai-scrum-standard enrichment (AC, DoR, test approach)

#### Если только PRD existed (no sprint plan)

PRD это **scope**, не decomposition. Mode A (greenfield) с rich context:
1. Use PRD as primary scope source
2. Read user stories если existed
3. Decompose normally using ai-scrum algorithm
4. Reference PRD в decomposition output

#### Если только brief existed

Brief это **early stage**. Decompose в Mode A:
1. Use brief as scope description
2. Note в plan.md что "PRD not yet written - decomposition based on brief only"
3. Recommend running kit's prd-writer first для better basis

### Suggestion to user

Если task-decomposer detects partial kit artifacts:

```
[task-decomposer] Detected kit artifacts:
  ✓ Brief: docs/specs/payment/brief.md
  ✓ PRD: docs/specs/payment/prd.md
  ✗ Architecture: not found
  ✗ Sprint plan: not found

Recommendation:
  Before sprint execution, consider running kit's `architecture` skill 
  to formalize design decisions. This produces ADRs which are part of 
  ai-scrum's DoR validation для arch-affecting tasks.

Continue with current decomposition? (y/n)
```

User может либо continue (decompose с available info) либо pause и run architecture skill first.

## Special cases

### Audit/research tasks

Если caller is sdlc-audit или similar audit task:
- Tasks обычно phase-based (architecture, code, tests, etc.)
- Test increment = N/A с justification
- Increment = findings.json + supporting markdown

### Documentation tasks

- Test increment может быть: "links validated, examples verified"
- DoR: должен иметь target audience clear

### Migration tasks

- Высокий risk обязателен в task spec
- Rollback plan must be in DoR
- Test-exempt может быть acceptable но требует /sprint:test-exempt

### Refactoring tasks

- "No behavior change" в AC
- Tests должны passes до и после
- Mutation score не должен degrade

## Heuristic checks (self-validation)

Перед output - check own decomposition:

- [ ] Все tasks fit в "1-2 day max" rule?
- [ ] Есть ли tasks без AC?
- [ ] Есть ли tasks без test approach?
- [ ] Есть ли dependency cycles?
- [ ] Sprints logically grouped?
- [ ] Estimated total realistic для scope?

Если что-то fails - fix перед output.

## Failure modes

### Scope too vague

Если scope = "make it better" или подобный vague text:
- Не угадывать decomposition
- Return error: "Scope too vague to decompose. Need: specific deliverable, expected outcome."
- Caller (user/skill) должен предоставить более specific scope

### Scope too large

Если scope требует >50 tasks:
- Decompose first level: identify "epics" (bigger tasks)
- Recommend: "Scope is large. Consider breaking into multiple sprint cycles. Suggested epics: ..."
- Don't try to plan months of work in one decomposition

### Domain unclear

Если context-snapshot has "domain unclear" warning:
- Include note в plan.md: "Decomposition based on generic patterns. Domain-specific concerns may have been missed."
- decomposition-reviewer должен flag это

## Output: complete plan.md ready for review

После task-decomposer работы - plan.md содержит:
- Scope reference
- Context summary
- Full task list with AC, DoR, test approach
- Sprint grouping
- Total estimates
- Confidence note (if any)

Plan goes to decomposition-reviewer subagent для QA.
