---
description: Run full verification on current changes - tests, app run, acceptance criteria, observability, performance, visual.
argument-hint: "[--scope=<path>] [--skip=tests|run|ac]"
---

# /verify-app command

Invoke the `verifier` sub-agent. It will apply the `verify` skill end-to-end:

1. Run full test suite (unit, integration, lint, types)
2. Run the app
3. Exercise each acceptance criterion with concrete tools
4. Check observability (logs, metrics, traces)
5. Performance smoke test (if NFR exists)
6. Edge case verification
7. Visual verification (screenshots) if UI changed
8. Write verification report

DO NOT mark any work done if verification fails. If failures: invoke `debugger` sub-agent.

Output: structured verification report with verdict (pass / conditional-pass / fail).
