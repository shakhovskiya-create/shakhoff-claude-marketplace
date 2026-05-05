# How to make your skill ai-scrum compatible

If your skill represents a methodological task (multiple steps with verification), you can integrate with ai-scrum to get sprint discipline, reviews, and HTML reports for free.

## Step 1: Add `sprint_required` to frontmatter

```yaml
---
name: your-skill-name
description: ...
sprint_required: true
sprint_workflow: phase-based  # or task-based
---
```

When user invokes any command using your skill, ai-scrum activates automatically.

## Step 2: Add methodology section to your skill

Inside your `SKILL.md`, add a methodology section:

```markdown
<!-- methodology:start -->
## Methodology checklist

This section is parsed by ai-scrum to generate sprint backlog.

### Phase 1: Discovery
- name: Read existing artifacts
  mandatory: yes
  can_skip_if: project has no docs/
  success_criteria: at least 1 artifact read or absence confirmed
  effort: XS

- name: Detect language stack
  mandatory: yes
  can_skip_if: never
  success_criteria: language-detection.json saved
  effort: XS

### Phase 2: Analysis
- name: Static analysis
  mandatory: yes
  can_skip_if: depth=quick
  success_criteria: tooling-output saved or fallback documented
  effort: M

- name: Hot path identification
  mandatory: yes
  can_skip_if: never
  success_criteria: top-20 files identified via git log
  effort: S

### Phase 3: Findings
- name: Generate findings
  mandatory: yes
  can_skip_if: never
  success_criteria: findings.json valid against schema
  effort: M
<!-- methodology:end -->
```

## Step 3: ai-scrum will

When user invokes your command:
1. Read your skill's methodology section
2. Use it to decompose work into sprint backlog
3. Validate AC, DoR, DoD per task
4. Apply discipline through hooks
5. Run reviews
6. Generate HTML report
7. Update HANDOFF.md

## Field reference

### name (required)
Short description of the step.

### mandatory (required)
- `yes`: must complete or have justified skip/fail
- `no`: optional step

### can_skip_if (optional)
Condition under which skipping is allowed.
Examples:
- `depth=quick`
- `project has no test infrastructure`
- `never` (never skippable)

### success_criteria (required)
What constitutes success for this step.
Used by checkin-validator to verify honesty.

### effort (optional)
Effort estimate: XS | S | M | L

## Example: minimal integration

If your skill is simple, methodology can be one phase:

```markdown
<!-- methodology:start -->
## Methodology

- name: Read project structure
  mandatory: yes
  success_criteria: project map saved
  effort: XS

- name: Apply analysis  
  mandatory: yes
  success_criteria: findings produced
  effort: M

- name: Generate output
  mandatory: yes
  success_criteria: output file created
  effort: S
<!-- methodology:end -->
```

ai-scrum will create one sprint with these 3 tasks.

## What if your skill is too simple for ai-scrum?

If the work is single-step (e.g., "fix typo in README"), don't use sprint_required.
ai-scrum is for multi-step methodological work, not trivial tasks.

## Backward compatibility

Skills without methodology section work normally - ai-scrum simply isn't activated.
Skills with methodology section work even when ai-scrum is NOT installed - the section is just ignored.
