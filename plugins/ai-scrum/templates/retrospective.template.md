# Retrospective: {{SPRINT_OR_TASK_NAME}}

**Type**: {{RETRO_TYPE}}  <!-- sprint | task-cycle -->
**Date**: {{DATE}}
**Author**: retrospective-author subagent (fresh context for honesty)

## Numbers

| Metric | Value |
|--------|-------|
| Goal | {{GOAL}} |
| Goal achieved | {{ACHIEVEMENT}}  <!-- yes / partial / no --> |
| Estimated time | {{ESTIMATED}} min |
| Actual time | {{ACTUAL}} min |
| Variance | {{VARIANCE}}% |
| Total steps | {{TOTAL_STEPS}} |
| Done | {{DONE_STEPS}} |
| Skipped (justified) | {{SKIPPED_STEPS}} |
| Failed (with fallback) | {{FAILED_STEPS}} |

## Reviews

| Review | Verdict | Issues |
|--------|---------|--------|
| Internal SE | {{SE_VERDICT}} | {{SE_ISSUES_COUNT}} |
| External Codex | {{CODEX_VERDICT}} | {{CODEX_ISSUES_COUNT}} |
| Decomposition (initial) | {{DECOMP_ITERATIONS}} iterations to APPROVED | - |

## What went well

{{WENT_WELL}}
<!--
- Decomposition was accurate - all 12 tasks completed without re-planning
- Test-first hook caught 2 attempts to write code without tests
- Context-investigator correctly identified domain terminology
-->

## What didn't go well

{{DIDNT_GO_WELL}}
<!--
- pydeps Python 3.13 incompatibility cost ~5 minutes
- Sprint 2 was overloaded (5 tasks) - should have been split
- HANDOFF.md update was forgotten initially, blocked by gate
-->

## Lessons for next sprint/task

{{LESSONS}}
<!--
- Detect Python version before tool selection in language-detector
- Cap sprint at 4 tasks unless tasks are very small
- Add HANDOFF.md update reminder earlier in execution
-->

## Action items

{{ACTION_ITEMS}}
<!--
- [ ] Update language-detector to check Python version (next sprint)
- [ ] Add sprint size cap heuristic to sprint-planner (v0.2.0)
- [ ] Move HANDOFF.md update to mid-sprint reminder (config tweak)
-->

## Honesty self-check

Reviewer subagent (fresh context) verified:
- Numbers match execution log: {{NUMBERS_VERIFIED}}
- Issues match SE review findings: {{ISSUES_VERIFIED}}
- Lessons are actionable, not generic platitudes: {{LESSONS_VERIFIED}}

## For HANDOFF.md

Brief summary that gets included in HANDOFF.md update:

{{HANDOFF_SUMMARY}}
<!--
2-3 sentences capturing key takeaways for next session
-->
