# Task {{ID}}: {{TITLE}}

**Status**: {{STATUS}}  <!-- planned | dor-validated | in-progress | review | done | failed | cancelled -->
**Sprint**: {{SPRINT_NUMBER}}
**Effort estimate**: {{EFFORT}}  <!-- XS | S | M | L -->
**Created**: {{CREATED}}

## Description

{{DESCRIPTION}}

## Why

{{WHY}}

## Acceptance Criteria

{{AC_LIST}}
<!-- 
- [ ] User can do X with input Y resulting in Z
- [ ] System rejects invalid input with clear error message
- [ ] Performance: operation completes in <500ms for typical input
-->

## Definition of Ready

{{DOR_CHECKLIST}}
<!--
Mandatory:
- [x] Title clear
- [x] Description present
- [x] AC defined and testable
- [x] Test approach defined
- [x] Dependencies known: T-1, T-3

Conditional (only relevant):
- [x] PRD link: docs/specs/feature.md
- [ ] Design link: not required (no UI changes)
- [x] Expected ADR: ADR-042 (database choice)
-->

## Test approach

{{TEST_APPROACH}}
<!--
- Unit tests for {function/class}
- Integration test for {flow}
- Property-based test for invariants
- E2E test if user-facing
-->

## Dependencies

{{DEPENDENCIES}}
<!--
- T-1: depends on context-investigator output
- T-3: blocked by, must complete first
-->

## External references

- PRD: {{PRD_LINK}}
- Design: {{DESIGN_LINK}}
- ADR: {{ADR_LINK}}
- API spec: {{API_SPEC_LINK}}

## Risks

{{RISKS}}

## Tracker integration

- Ticket: {{TRACKER_TICKET_OR_LOCAL_ONLY}}

## Lifecycle

- DoR validated: {{DOR_TIMESTAMP}}
- Started: {{STARTED}}
- Test-exempt: {{TEST_EXEMPT_OR_NO}}  <!-- if YES with reason -->
- Completed: {{COMPLETED}}

## Verification

After completion, verify each AC:
{{AC_VERIFICATION}}
<!--
- [x] User can do X (verified by test_x)
- [x] System rejects invalid (verified by test_invalid_input)
- [x] Performance OK (verified by perf_test_x)
-->
