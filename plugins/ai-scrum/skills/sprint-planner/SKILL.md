---
name: sprint-planner
description: "Groups approved tasks into sprints with goals, increments, DoD. Used by sprint-orchestrator after task-decomposer's plan is approved by decomposition-reviewer."
---

# Sprint Planner

Группирует tasks (после approved decomposition) в спринты.

## Когда применять

- После APPROVED decomposition от decomposition-reviewer
- Tasks уже имеют AC, DoR, dependencies, estimates

## Sprint grouping rules

### Rule 1: Dependencies respected

Если T2 зависит от T1 - T1 должен быть в том же или раннем sprint.
Не может быть: T1 в Sprint 2, T2 в Sprint 1.

### Rule 2: Sprint size manageable

- Min: 1 task per sprint (для очень коротких scope)
- Max: 7 tasks per sprint
- Sweet spot: 3-5 tasks
- Total effort per sprint: <1 day (XS+S+M tasks fit, L пожалуй один)

Если task = XL → разбить на multiple sprints или re-decompose.

### Rule 3: Logical theme

Tasks в одном sprint должны иметь связную тему:
- Same area (auth, billing, reporting)
- Same flow (user registration end-to-end)
- Same phase (discovery, then implementation, then deployment)

Bad: random mix of unrelated tasks.

### Rule 4: Testable increment

После каждого sprint должен быть **shippable increment**:
- Что-то что можно показать
- Что-то что можно тестировать
- Что-то что приносит value

Не должно быть: "работа в процессе, ничего не готово".

## Sprint structure

Each sprint имеет:

```yaml
number: N
name: "Theme description"
tasks: [T-1, T-2, T-3]
goal: "One-sentence what this sprint achieves"
increment:
  - "Specific deliverable 1 (file path or feature)"
  - "Specific deliverable 2"
estimated_duration_min: 60  # sum of task estimates + 20%
dod:
  inherited_from_default: true
  applicable_conditional:
    - "external_review_passed (Codex installed)"
    - "lsp_no_errors"
  custom: []  # if any from user customization
```

## Workflow

### 1. Build dependency graph

Из tasks с их dependencies - build DAG.

### 2. Topological sort

Tasks order respecting dependencies.

### 3. Cluster by theme

Within dependency order - group tasks с similar themes:
- Тематические маркеры: same module, same flow, same feature
- Heuristic: if T1 и T2 both touch auth/, group together
- If T1 touches auth и T2 touches billing - separate sprints

### 4. Apply size constraints

For each cluster:
- If too small (1 task XS) - merge with adjacent cluster
- If too big (>7 tasks) - split

### 5. Define goal per sprint

Goal = single sentence describing what increment provides:
- "User can authenticate via JWT"
- "Audit findings collected for architecture phase"
- "Migration script tested and rollback plan verified"

### 6. Define increment per sprint

Increment = list of specific artifacts that exist after sprint:
- File paths (`apps/auth/jwt.py`)
- Feature descriptions ("JWT authentication endpoint operational")
- Documents (`docs/audit/architecture/findings.json`)

### 7. Estimate sprint duration

Sum of task estimates + 20% overhead:
- Review time
- HANDOFF.md update
- Retrospective writing
- Discussion/feedback iterations

### 8. Save sprint plan

Update `.sprints/active/plan.md` с sprint section.
Create `.sprints/active/sprint-{N}.md` для каждого sprint через `sprint.template.md`.

## Special cases

### Single-sprint plan

If scope small (1-3 tasks total, all related):
- One sprint covers everything
- Goal = scope description
- This is fine - не force multiple sprints

### Many small tasks

If scope has 20+ XS tasks:
- Group aggressively (10 tasks per sprint OK if all XS)
- Or: re-suggest decomposition с larger granularity
- Don't have 20 sprints with 1 task each - too much overhead

### Heavy parallelism opportunity

If many tasks independent (no dependencies):
- Could parallel - but ai-scrum runs sequential
- Note in plan: "Tasks T-3, T-4, T-5 are independent - could be parallelized in future"
- v0.1.0 still does sequential

### Phase-based caller (sdlc-audit etc.)

Если caller methodology is phase-based:
- Each phase = sprint typically
- Architecture phase = Sprint 1, Domain = Sprint 2, etc.
- Goal per sprint = phase outcome

## Validation

Before saving sprint plan:
- [ ] All tasks assigned to a sprint
- [ ] No task in multiple sprints
- [ ] Dependencies respected (no T2 before T1 if T2 needs T1)
- [ ] Each sprint has ≥1 task
- [ ] Each sprint has goal and increment
- [ ] Total estimated time matches sum of tasks +20%

If validation fails - return для revision (rare после approved decomposition).

## Output

Updated plan.md with sprint sections.
Sprint files in `.sprints/active/`.

```markdown
## Sprint 1: Discovery & Architecture
**Tasks**: T-1, T-2
**Goal**: Establish project understanding and identify architectural issues
**Increment**:
  - .sprints/active/context-snapshot.md
  - docs/audit/<TS>/architecture/findings.json
  - docs/audit/<TS>/architecture/c4-inferred.md
**Estimated duration**: 25 min (20 min tasks + 20% overhead)
**DoD**: project default + lsp_no_errors (if LSP available)
```
