# Code Review Rubric (shared)

Used by `solo-sdlc:code-review` and `ai-scrum:senior-engineer-reviewer`.
Findings are severity-tagged: Critical / High / Medium / Low.

## Perspectives

### 1. Correctness

- Does the code do what the AC asks?
- Off-by-one, null-deref, missing return paths, wrong operator.
- Race conditions, ordering assumptions.
- Error paths handled (or explicit "ignore by design").

### 2. Security

- Input validation at boundaries (HTTP, env, file, queue).
- Parameterized queries (no string interpolation in SQL).
- Secrets via env/secrets-manager (not in code, not in logs).
- Authn/Authz check on every protected route.
- OWASP top 10 sniff: XSS, SSRF, IDOR, deserialization.

### 3. Performance

- Hot paths obviously sane (no n+1, no sync IO in async, no quadratic loop).
- Memory: no unbounded buffer accumulation.
- DB: indexes match queries.

### 4. Maintainability

- Names meaningful; no `data2`, `tmp`, `manager`.
- Functions ≤ 50 lines; flag if doing >1 thing.
- Duplicate code → extract OR justify in comment.
- Comments only where WHY is non-obvious.

### 5. Tests

- Tests exist for the changed AC.
- Tests would fail if the implementation broke.
- Tests don't lock implementation detail (test behavior, not internals).
- Coverage didn't drop on changed lines.

### 6. Observability

- New code paths emit structured logs at appropriate level.
- Errors include enough context for triage.
- Metrics for new business operations.

## Severity guide

- **Critical** — security hole, data loss risk, broken AC.
- **High** — correctness bug not covered by tests, performance regression.
- **Medium** — maintainability issue likely to bite later, missing observability.
- **Low** — style, naming, optional improvement.

## Output format

Each finding:
```
- [SEVERITY] file:line — short title
  Problem: 1 sentence.
  Suggestion: concrete fix (code if short).
```
