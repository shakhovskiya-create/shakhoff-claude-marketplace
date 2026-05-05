# Definition of Ready check for Task {{TASK_ID}}

**Validated at**: {{TIMESTAMP}}
**Result**: {{PASS_OR_FAIL}}

## Mandatory criteria

| Criterion | Status | Notes |
|-----------|--------|-------|
| Title clear | {{TITLE_STATUS}} | {{TITLE_NOTES}} |
| Description present | {{DESC_STATUS}} | {{DESC_NOTES}} |
| AC defined and testable | {{AC_STATUS}} | {{AC_NOTES}} |
| Test approach defined | {{TEST_STATUS}} | {{TEST_NOTES}} |
| Dependencies known | {{DEPS_STATUS}} | {{DEPS_NOTES}} |

## Conditional criteria (applicable to this task)

{{CONDITIONAL_CHECKS}}
<!--
| PRD link required (user-facing change) | ✗ | Missing - HIGH |
| Design link required (UI changes) | ✓ | docs/design/feature.fig |
| Expected ADR (arch decisions) | N/A | No arch decisions in scope |
-->

## Issues blocking task start

{{BLOCKING_ISSUES}}
<!--
- Missing PRD link for user-facing functionality (HIGH)
- AC #2 is vague: "performance is good" - needs specific threshold
-->

## Verdict

{{VERDICT}}
<!--
PASS - Task can proceed to sprint execution
or
FAIL - Resolve blocking issues:
  1. Add PRD link or explicit "no PRD needed" statement
  2. Reformulate AC #2 with specific threshold
-->

## Next steps

{{NEXT_STEPS}}
<!--
If FAIL: caller must update task and re-validate
If PASS: task can be added to active sprint
-->
