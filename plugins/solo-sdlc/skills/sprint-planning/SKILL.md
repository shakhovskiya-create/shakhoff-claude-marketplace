---
name: sprint-planning
description: Plan a sprint from a backlog of user stories. Use when stories exist and the user wants to organize them into a sprint, batch of work, or implementation plan. Triggers on requests for sprint plan, milestone plan, what to build first, or backlog organization. Outputs an ordered, dependency-respecting plan with risk assessment.
---

# Sprint Planning Skill

## When to Trigger

After user stories exist and before implementation starts. Or whenever the user wants to organize work into batches.

## Workflow

### Step 1: Read inputs

- `docs/user-stories/<feature>/stories.md`
- `docs/architecture/<feature>/design.md` (for technical dependencies)
- `docs/specs/<feature>/prd.md` (for priorities)

### Step 2: Build the dependency graph

For each story, identify:
- **Hard dependencies:** must ship before this can start (e.g., "User auth" before "Profile page")
- **Soft dependencies:** can be developed in parallel but harder if other ships first
- **Risk:** High / Medium / Low based on technical complexity, novelty, integration points

### Step 3: Identify the foundation slice

The first sprint should establish the foundation:
- Critical infrastructure (DB schema, auth, deploy pipeline, observability hooks)
- The simplest end-to-end vertical slice (one full user journey, even if naive)
- Health check endpoint, basic logging, basic metrics

### Step 4: Build the sprint sequence

Group stories into sprints. Each sprint should:
- Be 1-2 weeks of work for a solo developer (or 5-10 working days)
- Deliver demonstrable value (something the user can show)
- Respect hard dependencies
- Front-load risky work
- Mix high and low risk to avoid total blockers

### Step 5: Output the plan

Write to `docs/sprints/<feature>/plan.md`:

```markdown
# <Feature> - Sprint Plan

## Strategy

<one paragraph: how this plan is organized and why>

## Sprint 1 (foundation): Days 1-5

**Goal:** Establish vertical slice and infrastructure.

**Stories:**
- US-001 (S, 1d) - Project skeleton + CI pipeline
- US-002 (S, 1d) - Database schema v0 + migrations setup
- US-003 (M, 2d) - Authentication (login, JWT)
- US-004 (M, 2d) - Health check + structured logging + basic metrics
- US-005 (S, 1d) - First end-to-end smoke test (login + view profile)

**Demo:** User can register, log in, see their profile page.

**Risks:**
- Auth library choice may need revisiting (low risk, can swap)

## Sprint 2: Days 6-10

**Goal:** Core domain happy path.

**Stories:**
- US-006 (L, 4d) - Order creation flow
- US-007 (M, 2d) - Order listing + filtering
- US-008 (S, 1d) - Order detail page
- US-009 (M, 2d) - Order cancellation

**Demo:** User can create, list, view, and cancel orders.

**Risks:**
- Pricing rules complexity is unknown - if discovered to be 2x estimate, defer cancellation to Sprint 3

## Sprint 3: ...

## Sprint N (release prep): Days X-Y

**Goal:** Performance, polish, docs.

**Stories:**
- US-NNN - Load test all critical paths
- US-NNN - Update README and runbooks
- US-NNN - Final security review
- US-NNN - Production deploy dry-run

## Total

- Sprints: N
- Total days estimate: X
- Buffer (recommend 20%): X * 1.2

## Velocity Assumptions

- Solo developer with Claude Code as primary tool
- Phase 1-3 (Discovery → Architecture) consumed Y days before Sprint 1 starts
- 6 productive hours per day assumed (1 hour for review, 1 hour for unplanned interruptions)

## Risk Register

| Risk | Probability | Impact | Mitigation |
|---|---|---|---|
| ... | ... | ... | ... |
```

### Step 6: Validate the plan

Sanity checks:
- [ ] No sprint pulls from a story whose hard dependency is in the same sprint
- [ ] No sprint exceeds budget (1-2 weeks)
- [ ] Sprint 1 delivers demonstrable value (foundation + 1 vertical slice)
- [ ] Last sprint includes integration, perf, docs
- [ ] Risks are noted per sprint, not just globally

### Step 7: Hand off

Tell the user the plan is ready. Ask: "Should we start Sprint 1, or want to revise?"

When approved, the implementation phase starts. Per sprint, run TDD on each story. After each sprint, demo + retrospective.

## Anti-patterns

- **Big bang sprint:** packing 80% of stories into the last sprint. Distribute risk.
- **No demo at end:** if the sprint can't be demoed, it's not done.
- **Solo developer with 10 days of "20-day work":** planning fallacy. Add 30% buffer for solo work.
- **Foundation skipped:** "we'll add observability later". You won't.

## Recommendations

After plan output, include:
- Stories that look mis-sized (often L is really XL)
- Stories that are likely to grow when implementation starts (call out "expect 50% bigger")
- Cross-cutting work that's invisible in stories (errors, observability, deploy) - is it covered?
- Stories that should be split before starting
