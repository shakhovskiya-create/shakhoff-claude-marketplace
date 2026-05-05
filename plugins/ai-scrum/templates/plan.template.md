# Plan: {{TASK_NAME}}

**Created**: {{TIMESTAMP}}
**Caller**: {{CALLER}}  <!-- USER or skill name -->
**Size**: {{SIZE}}  <!-- small | medium | large -->
**Strictness**: {{STRICTNESS}}

## Scope

{{SCOPE_DESCRIPTION}}

## Context Investigation Summary

See [context-snapshot.md](context-snapshot.md) for full details.

**Domain**: {{DETECTED_DOMAIN}}
**Languages**: {{DETECTED_LANGUAGES}}
**Frameworks**: {{DETECTED_FRAMEWORKS}}
**Project type**: {{PROJECT_TYPE}}
**HANDOFF.md state**: {{HANDOFF_STATE}}

## Decomposition

{{TASK_LIST}}
<!-- 
Each task formatted:
### T{N}: {Title}
- Description: ...
- AC: ...
- Test approach: ...
- Effort: XS|S|M|L
- Dependencies: T-X, T-Y or "None"
-->

## Sprints

{{SPRINTS}}
<!--
Each sprint:
### Sprint {N}: {Name}
**Tasks**: T1, T2
**Goal**: ...
**Increment**: ...
**Estimated duration**: N min
**DoD**: project default + custom additions
-->

## Total estimated

- Tasks: {{TOTAL_TASKS}}
- Sprints: {{TOTAL_SPRINTS}}
- Estimated duration: {{TOTAL_DURATION}}

## Decomposition review

- Iterations: {{REVIEW_ITERATIONS}}
- Final verdict: {{REVIEW_VERDICT}}
- Approved at: {{APPROVAL_TIMESTAMP}}

## Status

- Plan locked: {{LOCK_TIMESTAMP}}
- Active sprint: {{ACTIVE_SPRINT_OR_NONE}}
