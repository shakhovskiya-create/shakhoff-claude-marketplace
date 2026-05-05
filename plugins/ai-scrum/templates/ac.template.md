# Acceptance Criteria for Task {{TASK_ID}}

**Task**: {{TASK_TITLE}}

## Quality criteria for AC

Each AC must be:
- **Specific**: testable, measurable
- **User-focused**: described from user/system perspective, not implementation
- **Independent**: testable in isolation
- **Negotiable**: can be discussed before implementation
- **Verifiable**: clear pass/fail without subjective interpretation

## Acceptance Criteria

{{AC_LIST}}
<!--
Examples of GOOD AC:

1. Given a user with valid credentials, when they submit login form, 
   then they are redirected to /dashboard within 2 seconds.

2. When a file larger than 10MB is uploaded, system displays error 
   message "File size exceeds 10MB limit" and rejects the upload.

3. Conversion calculation uses the formula: 
   conversion = sum(deliveries) / (estimate_total * (1 - avg_discount)) * 100

Examples of BAD AC (avoid):

- "System should be fast" (not specific)
- "Code should be clean" (not testable)
- "Use Redux for state" (implementation detail, not AC)
- "It works" (vague)
-->

## Verification approach

How each AC will be tested:

{{AC_VERIFICATION_PLAN}}
<!--
AC 1: 
  - Unit test for credential validation
  - Integration test for redirect flow
  - E2E test for full login

AC 2:
  - Unit test for size validation
  - Integration test for upload endpoint with oversized file

AC 3:
  - Unit test with property-based testing for various scenarios
  - Specific test cases for boundary values
-->

## Validation

- AC quality check: {{AC_QUALITY_CHECK_RESULT}}
- Test approach completeness: {{TEST_APPROACH_CHECK_RESULT}}
- Validated at: {{TIMESTAMP}}
