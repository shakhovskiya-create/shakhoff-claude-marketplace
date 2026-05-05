---
name: prd-writer
description: Write a Product Requirements Document (PRD) with functional and non-functional requirements. Use this skill in Phase 2 of every feature, AFTER the discovery brief is complete and BEFORE architecture. Triggers when the user has approved a brief and asks for the PRD, technical spec, ТЗ, requirements doc, or "what to build". Outputs structured FR + NFR with acceptance criteria.
---

# PRD Writer Skill

## When to Trigger

After `docs/specs/<feature>/brief.md` exists and is confirmed. Before any architecture or code.

## Workflow

### Step 1: Read inputs

- Read `docs/specs/<feature>/brief.md`
- Read `docs/specs/<feature>/glossary.md` if it exists (DDD ubiquitous language)
- Check `docs/architecture/` for related ADRs

### Step 2: Generate the PRD

Write `docs/specs/<feature>/prd.md` with this structure:

```markdown
# <Feature Name> - PRD

**Status:** Draft v1
**Owner:** <user>
**Last updated:** <date>

## 1. Background
Reference the brief. One paragraph context.

## 2. Goals
- Primary goal: <measurable outcome>
- Secondary goals: <list>

## 3. Non-goals
- Explicitly excluded scope.

## 4. Functional Requirements

### FR-001: <Short name>
**Priority:** P0 | P1 | P2
**Description:** <one sentence>
**Acceptance criteria:**
- [ ] Given <context>, when <action>, then <result>
- [ ] ...
**Notes:** <edge cases, dependencies>

### FR-002: ...

(target: 12-30 FR for non-trivial systems)

## 5. Non-Functional Requirements

### NFR-Performance
- API p95 latency: <target>
- Throughput: <target>
- Concurrent users: <target>

### NFR-Reliability
- Uptime SLO: <target>
- Recovery time objective: <target>
- Recovery point objective: <target>

### NFR-Security
- Authentication: <method>
- Authorization: <RBAC/ABAC details>
- PII handling: <encryption, retention, audit>
- Threat model: <link or summary>

### NFR-Observability
- Metrics: <what to track>
- Logs: <structured format, retention>
- Traces: <if applicable>
- Alerts: <on what>

### NFR-Compliance
- <relevant regulations>

### NFR-Operational
- Deployment cadence: <target>
- On-call ownership: <if relevant>
- Backup strategy: ...

## 6. User Stories

(Generate via `user-stories` skill, link here)
- US-001: As a <persona>, I want <outcome>, so that <benefit>. (Maps to: FR-001, FR-005)

## 7. Data Model (high level)

Identify the main aggregates (DDD). Detailed schema goes in architecture phase.
- Aggregate: <name>
  - Key invariants: ...
  - Bounded context: ...

## 8. External Dependencies

| System | Why | Risk if unavailable |
|---|---|---|
| ... | ... | ... |

## 9. Acceptance & Demo

### Demo scenarios for v1 sign-off
1. <end-to-end story>
2. ...

### Test categories required
- Unit: target coverage <X>%
- Integration: <key paths>
- E2E: <critical user journeys>
- Performance: <load test scenarios>
- Security: <SAST + dependency scan minimum>

## 10. Open Questions

- ...

## 11. Recommendations

(MANDATORY SECTION - never skip)

- Technical risks identified
- Architectural choices that should be made deliberately
- Things that could be simplified for v1
- Things to revisit in v2
- Patterns from prior projects that apply
```

### Step 3: Validate FR count and quality

Sanity check:
- Every FR has acceptance criteria in Given/When/Then form
- P0 items are <50% of total (otherwise priority is meaningless)
- Each NFR has a measurable target (not "fast", but "p95 < 200ms")
- No FR depends on a system not listed in External Dependencies

### Step 4: Solutioning gate readiness

Output a Gate Check Score (0-100):
- 25 points: All FR have testable acceptance criteria
- 25 points: All NFR have measurable targets
- 25 points: Open questions are <5
- 25 points: Recommendations section is concrete (not generic)

Below 80 = needs another iteration with the user before proceeding to architecture.

### Step 5: Hand off

Tell user the PRD is ready. Next step: run `user-stories` skill for detailed stories, then `architecture` skill.

## Quality Bar

Bad PRD: "The system should be fast and easy to use."

Good PRD: "FR-005: Search results return in p95 < 300ms for queries up to 100 chars. Acceptance: under 100 concurrent users with 1M records loaded, locust test reports p95 ≤ 300ms across 10k requests."

## Recommendations Imperative

Section 11 is non-optional. The user explicitly values critical analysis. Always populate with at least 3 substantive items.
