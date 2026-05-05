# Sprint {{N}}: {{NAME}}

**Status**: {{STATUS}}  <!-- planning | active | review | complete | failed | cancelled -->
**Started**: {{STARTED}}
**Completed**: {{COMPLETED_OR_BLANK}}
**Duration**: {{ACTUAL_DURATION}} (estimated: {{ESTIMATED_DURATION}})

## Goal

{{GOAL}}
<!-- Clear, single-sentence statement of what this sprint achieves -->

## Tasks

{{TASKS_LIST}}
<!--
- T-1: Title (status)
- T-2: Title (status)
-->

## Increment

What will exist after this sprint:

{{INCREMENT_LIST}}

## Definition of Done

### Mandatory (from default DoD)

- [ ] All sprint backlog steps marked (done/skipped/failed)
- [ ] Sprint goal explicitly addressed
- [ ] All increment artifacts physically exist
- [ ] HANDOFF.md updated with sprint outcomes
- [ ] Test-first compliance: no production code without preceding test
- [ ] Test increment: ≥1 test file added/modified (or N/A justified)
- [ ] Internal SE review passed (or documented waive)

### Conditional (applicable based on sprint content)

{{CONDITIONAL_DOD}}
<!--
- [ ] External Codex review (if codex-plugin-cc installed)
- [ ] ADR for architectural decisions (if any)
- [ ] Rollback plan (if migrations)
- [ ] No regressions (if code changed)
- [ ] LSP no errors (if LSP integration available)
-->

### Custom (project-specific from /sprint:dod-customize)

{{CUSTOM_DOD}}

## Execution log

### Checkin history

{{CHECKIN_LOG}}
<!--
- [2026-04-30 14:32:15] [DONE] Step: "Read existing ADRs" - found 12 ADRs in docs/architecture/adr/
- [2026-04-30 14:35:42] [SKIP] Step: "Mutation testing" - depth=quick, justified per skill
- [2026-04-30 14:40:18] [FAIL] Step: "Run pydeps" - error: ENOENT, fallback used: madge for JS
- [2026-04-30 14:45:00] [DONE] Step: "HANDOFF.md updated"
-->

### Tool history reference

See `tool-history.log` for complete record.

## Blockers / failures

{{BLOCKERS}}
<!--
- A2 dependency analysis failed (pydeps incompatible with Python 3.13)
  - Fallback: used madge for JS, manual import analysis for Python
-->

## Reviews

### Internal SE review

- Status: {{SE_REVIEW_STATUS}}  <!-- not started | in progress | passed | failed | waived -->
- Conducted at: {{SE_REVIEW_TIMESTAMP}}
- Findings: {{SE_FINDINGS_COUNT}}
- Full report: [reviews/se-review-sprint-{{N}}.md](reviews/se-review-sprint-{{N}}.md)

### External Codex review

- Status: {{CODEX_REVIEW_STATUS}}  <!-- not started | in progress | passed | failed | unavailable -->
- Verdict: {{CODEX_VERDICT}}  <!-- AGREE | DISAGREE | FOUND_NEW_ISSUES -->
- Full transcript: [reviews/codex-review-sprint-{{N}}.md](reviews/codex-review-sprint-{{N}}.md)

## Goal achievement

{{GOAL_ACHIEVEMENT}}
<!--
- Achieved: yes | partial | no
- Explanation: ...
- If partial - what's deferred to next sprint
-->

## Validation gate

Final DoD validation result:

{{DOD_VALIDATION_RESULT}}
<!--
✓ All mandatory criteria met
✓ All applicable conditional criteria met
✓ Custom criteria met
→ SPRINT CAN CLOSE

OR:

✗ HANDOFF.md not updated → BLOCKED
✗ Test increment missing → BLOCKED
→ SPRINT CANNOT CLOSE - resolve blocking criteria
-->
