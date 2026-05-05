---
name: user-stories
description: Generate well-formed user stories with INVEST criteria from a PRD. Use when the PRD is approved and stories need to be created for sprint planning. Triggers on requests for user stories, agile stories, sprint backlog, or story splitting. Outputs stories that satisfy INVEST (Independent, Negotiable, Valuable, Estimable, Small, Testable).
---

# User Stories Skill

## When to Trigger

After PRD is approved, before sprint planning.

## INVEST Criteria

Every story must satisfy:
- **Independent** - can be built without waiting on another story
- **Negotiable** - details can be discussed, story is not a contract
- **Valuable** - delivers value to a real user
- **Estimable** - team can size it
- **Small** - fits in one sprint, ideally 1-3 days
- **Testable** - has clear acceptance criteria

## Workflow

### Step 1: Read PRD

Load `docs/specs/<feature>/prd.md`.

### Step 2: Identify personas

Extract personas from the brief. Each story has ONE clear persona.

### Step 3: Write stories

Output to `docs/user-stories/<feature>/stories.md`:

```markdown
# <Feature> - User Stories

## Persona Glossary
- **<Persona 1>:** <one-sentence description, key motivations>
- **<Persona 2>:** ...

---

## US-001: <Short title>

**As a** <persona>
**I want** <action / capability>
**So that** <benefit / outcome>

**Maps to FR:** FR-001, FR-003

**Acceptance Criteria:**
1. Given <context>, when <user action>, then <observable outcome>.
2. Given <error context>, when <action>, then <error handling>.
3. Given <edge case>, when <action>, then <expected behavior>.

**Out of scope:**
- <explicitly not in this story>

**Estimate:** <S | M | L> (S=<1d, M=1-3d, L=3-5d, anything bigger = split)

**Dependencies:** US-XXX must ship first

**Definition of Done:**
- Code merged to main
- Unit tests pass with X% coverage on changed code
- Integration test for happy path
- Updated user documentation
- Manually verified in staging
- ADR written if architectural decision was made

---

## US-002: ...
```

### Step 4: Story splitting if needed

If a story is L (>5 days), split it. Common splitting patterns:
- **Workflow steps:** "Sign up" → "Sign up form", "Email verification", "Welcome screen"
- **Data variations:** "Manage users" → "Users with single role", "Users with multiple roles"
- **Operations:** "User CRUD" → "Create user", "View user", "Edit user", "Delete user"
- **Acceptance criteria:** if 8+ criteria, split into 2 stories
- **Happy path / edge cases:** ship happy path first, edge cases as follow-up

### Step 5: Validate INVEST

For each story, verify:
- [ ] Independent: can this be built in isolation? If no, restructure.
- [ ] Negotiable: are there implementation details locked in? Remove them.
- [ ] Valuable: who specifically benefits? Name the persona.
- [ ] Estimable: confident in S/M/L? If not, the story is too vague.
- [ ] Small: under 5 days? If not, split.
- [ ] Testable: are acceptance criteria observable behaviors? "Easy to use" is not testable.

### Step 6: Sprint readiness check

Output a sprint-readiness summary:
- Total stories: N
- Total estimated days: X (sum of S=1, M=2, L=4)
- Critical path: <stories that block others>
- First sprint candidate: <list of independent S/M stories totaling 5-7 days>

### Step 7: Hand off

Stories are ready. Next: `sprint-planning` skill or directly to architecture.

## Quality Examples

**Bad:**
> US-001: As a user, I want to use the system, so that I can accomplish my goals.

**Good:**
> US-001: As a sales manager, I want to filter the deals dashboard by region and quarter, so that I can identify underperforming territories before the quarterly review.
>
> Acceptance:
> 1. Given the dashboard with 500+ deals, when I select "Region: West" and "Quarter: Q1 2026", then I see only matching deals within 500ms.
> 2. Given empty results, when filters return zero deals, then I see a "No deals match these filters" message with a "Clear filters" button.
> 3. Given URL access, when the dashboard loads with `?region=West&quarter=Q1-2026`, then those filters are pre-applied.

## Recommendations

After generating stories, output recommendations:
- Stories that look risky to ship in v1 (suggest deferral)
- Splits that might be too aggressive
- Cross-cutting concerns (auth, observability) that need their own stories
- Tech debt stories that should be in the backlog
