---
name: verify
description: Verify that implementation actually works by running tests, running the app, and exercising it. Use this skill at the END of every implementation step BEFORE declaring anything done. Triggers when implementation is complete, when user asks "does it work", or before any "ready for review" claim. Boris Cherny: "Give the agent a way to verify the result and it will improve the result." NEVER skip.
---

# Verify Skill

## Why This Skill Exists

"It compiles" is not "it works". "Tests pass" is necessary but not sufficient. Verification means actually running the code in conditions that resemble real use, observing the result, and confirming acceptance criteria are met.

This is Boris Cherny's principle: give the agent a way to verify the result and it will keep improving until it works.

## When to Trigger

ALWAYS at the end of any implementation step. Before declaring anything "done". Before "ready for review". After every TDD cycle for the integration test of the feature.

## Output contract (machine-readable)

Verify MUST emit a verification report compliant with
`schemas/verification-report.schema.json` to
`docs/verification/<task_ref>/<ts>.json` plus a `latest.json` symlink.
See skill `verification-contract` for the producer/consumer contract.
This artefact is consumed by `ai-scrum:dod-validator` so DoD doesn't re-run tests.

## Workflow

### Step 1: Run the full test suite

```bash
# Project-specific commands - the agent should learn these from
# the project's Makefile / package.json scripts / CLAUDE.md.

# Go
go test ./... -race -cover

# Python
pytest --cov=. -x

# TypeScript
npm test

# All languages should also lint:
# Go:
golangci-lint run
# Python:
ruff check .
mypy .
# TypeScript:
npm run lint
tsc --noEmit
```

If anything fails - STOP. Do not proceed. Switch to `systematic-debugging` skill (in superpowers) or apply the debugging pattern below.

### Step 2: Run the app

For services:
```bash
# Start the app in dev mode
go run ./cmd/server      # or
python manage.py runserver  # or
npm run dev
```

For libraries: write/run a quick example program that exercises the new code with realistic inputs.

### Step 3: Exercise the acceptance criteria

For EACH acceptance criterion in the user story or PRD:
1. Set up the precondition (Given)
2. Perform the action (When)
3. Observe the result (Then)
4. Compare to expected

Use the right tool:
- **API:** curl, httpie, or Postman/Bruno
- **CLI:** run with realistic args
- **Web UI:** Playwright MCP for automation OR open browser via Chrome DevTools MCP
- **Database:** psql / mongo shell / clickhouse-client to inspect state changes

#### Example: API endpoint
```bash
# Given a user
curl -X POST localhost:8080/api/users -d '{"email":"a@b.c"}' -H 'Content-Type: application/json'

# When they create an order
curl -X POST localhost:8080/api/orders \
  -H 'Authorization: Bearer ...' \
  -d '{"items":[{"sku":"X","qty":2}]}' \
  -H 'Content-Type: application/json'

# Then we observe... (capture the response, verify the shape)
```

#### Example: Web UI via Playwright MCP
```typescript
// Navigate, fill form, submit, verify
await page.goto('http://localhost:3000/login');
await page.fill('[data-testid="email"]', 'a@b.c');
await page.fill('[data-testid="password"]', 'password');
await page.click('[data-testid="submit"]');
await expect(page).toHaveURL(/\/dashboard/);
await expect(page.locator('[data-testid="welcome"]')).toContainText('Welcome');
```

### Step 4: Check observability

For services: open the metrics/logs and confirm:
- Logs are structured and useful (not "Error" but "Failed to fetch user id=X: connection refused")
- Metrics are emitted (request counter incremented, latency histogram updated)
- Traces are propagated if applicable

If observability is missing - that is a defect. Add it.

### Step 5: Performance smoke test (when relevant)

If the feature has performance NFRs:
```bash
# A simple smoke test
hey -n 1000 -c 50 http://localhost:8080/api/endpoint

# Verify p95 < target from PRD
```

If performance NFR exists but is untested - flag in recommendations.

### Step 6: Edge case verification

Manually exercise:
- Empty input
- Maximum input
- Invalid input (wrong type, wrong shape)
- Concurrent access (if relevant)
- Network failure (if depends on network) - simulate with `tc` or a proxy

### Step 7: Visual verification (for UI work)

If UI was built/changed:
1. Take a screenshot at each main viewport (mobile, tablet, desktop)
2. If a mockup exists, do side-by-side comparison (use `mock-fidelity` skill rules)
3. Check all interactive states (hover, focus, active, disabled, loading, error)
4. Tab through with keyboard - confirm focus order is logical
5. Run an accessibility check (axe via Playwright, or browser devtools)

### Step 8: Write the verification report

Output to the conversation (and optionally to `docs/verification/<feature>-verification.md`):

```markdown
## Verification Report - <Feature>

**Date:** <today>
**Verified by:** Claude

### Test Suite
- Tests: <X passed, Y failed, Z skipped>
- Coverage: <percentage on changed files>
- Lint: <pass/fail>

### Acceptance Criteria
| US/FR | Criterion | Result | Evidence |
|---|---|---|---|
| US-001 | VIP gets free shipping over $100 | ✅ | Manual run + unit test `TestVIPCustomer...` |
| US-001 | Non-VIP gets standard shipping | ✅ | unit test |
| US-002 | ... | ❌ | Returns 500 on null input - bug to fix |

### Observability
- Logs structured: ✅
- Metrics emitted: ✅ (`shipping_calculation_total`, `shipping_calculation_duration_seconds`)
- Alerts defined: ❌ (none yet, follow-up needed)

### Visual (UI)
- Mockup match: ✅ (side-by-side at `screenshots/...`)
- States: hover ✅, focus ✅, disabled ✅, loading ❌ (not implemented)
- A11y: keyboard nav ✅, contrast ✅, labels ✅

### Performance
- p95 under 100 RPS load: 187ms (target was 200ms) ✅

### Bugs Found in Verification
1. Null input crashes the endpoint - fix before proceeding.

### Status
- [ ] Pass (everything ✅)
- [x] Conditional pass (some ❌ items, listed above must be fixed)
- [ ] Fail
```

### Step 9: If anything failed - debug, don't proceed

DO NOT mark the work done with failing checks. Either:
- Fix the failures and re-verify
- OR if blocked, document the blocker and STOP, escalate to user

### Step 10: Hand off

If pass: trigger `code-review` skill.
If conditional pass: fix listed items, then re-verify.

## Anti-patterns

- **"Tests pass" without running the app.** Tests can pass with broken integration.
- **"Looks fine" without specific evidence.** Each criterion needs an evidence line.
- **Verifying with mocked dependencies only.** At least one verification must hit the real(-ish) thing.
- **Skipping observability check.** Code that runs but is unobservable is dangerous.

## Recommendations

Always include after verification:
- What test would have caught the bugs you found
- What additional verification would make you 2x more confident
- What property of the system is still under-verified (e.g., "what happens at 10x load?")
