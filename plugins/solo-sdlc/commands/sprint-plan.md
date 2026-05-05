---
description: Plan a sprint from current backlog of user stories. Outputs ordered, dependency-respecting plan.
argument-hint: [feature slug or "all"]
---

# /sprint-plan command

Feature: **$ARGUMENTS**

Apply the `sprint-planning` skill:

1. Read `docs/user-stories/<feature>/stories.md` (or all features if "all")
2. Read related architecture for technical dependencies
3. Build dependency graph
4. Identify foundation slice for first sprint
5. Group stories into 1-2 week sprints
6. Output `docs/sprints/<feature>/plan.md` with:
   - Sprint sequence
   - Demo per sprint
   - Risks per sprint
   - Total estimate with buffer

After plan: ask user "Start Sprint 1, or revise?"
