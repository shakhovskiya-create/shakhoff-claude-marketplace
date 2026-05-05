---
name: interview
description: Interview the user before writing any code. Use this skill at the START of every new feature, project, or non-trivial task. ALWAYS use this when the user describes what they want in natural language without complete specs. Triggers on phrases like "I want to build", "let's create", "make me a", "I need a system that", or any vague feature request. Asks 5-10 specific questions the user did not think to answer themselves, including edge cases, scale, integrations, and acceptance criteria.
---

# Interview Skill

## When to Trigger

ALWAYS run this before Phase 1 (Discovery) of any new feature. The user describes intent; you extract spec.

Boris Cherny's pattern: "Instead of writing a detailed spec, ask Claude to ask you questions to understand what you want to build." The questions Claude asks are the ones the user did not think to ask themselves.

## Workflow

### Step 1: Acknowledge and frame

Say briefly that before writing anything, you want to ask questions so the result is what they actually need.

### Step 2: Ask 5-10 specific questions

Do NOT ask generic questions like "what features do you want". Ask questions that surface real decisions:

**Mandatory question categories:**

1. **Users & scale**
   - Who uses this? (one user, team, public)
   - Expected concurrent users at peak?
   - Multi-tenancy needed?

2. **Data**
   - Where does data come from? (existing DB, API, manual entry, files)
   - Where does it go? (output formats, integrations, exports)
   - Data sensitivity: PII? PCI? GDPR-relevant?

3. **Integrations**
   - What systems must this talk to? (existing services, external APIs, legacy DBs)
   - Authentication source (LDAP, Keycloak, custom, OAuth)?

4. **Operational**
   - Where will this run? (laptop, VM, K8s, serverless)
   - Who supports it after release?
   - Logs/metrics destination?

5. **Edge cases & failure modes**
   - What happens on network failure?
   - What if a downstream service is down?
   - What's the worst case if data is corrupted?

6. **Acceptance criteria**
   - How do we know it works? (specific scenarios, not "it works")
   - What's the demo on day 1?

7. **Constraints**
   - Hard deadline?
   - Existing tech stack to match?
   - Things we MUST NOT use (license, security, organizational)?

### Step 3: Show questions in batches of 3-5

Don't dump 10 questions at once. Group them so the user answers in chunks. After each batch, summarize what you've learned.

### Step 4: Output the brief

When questions are answered, write `docs/specs/<feature-slug>/brief.md`:

```markdown
# <Feature Name> - Discovery Brief

## Problem Statement
<one paragraph: what problem does this solve and for whom>

## Users
- Primary: <persona>
- Scale: <numbers>
- Tenancy: <single/multi>

## Inputs
- Data sources: <list with location and format>
- Triggers: <events that start workflows>

## Outputs
- Artifacts: <what is produced>
- Destinations: <where outputs go>

## Integrations
| System | Purpose | Auth |
|---|---|---|
| ... | ... | ... |

## Operational
- Runtime: ...
- Observability: ...
- Support: ...

## Acceptance Criteria
1. <specific scenario 1>
2. <specific scenario 2>
3. ...

## Out of Scope
- <what we explicitly will NOT do in v1>

## Constraints
- ...

## Open Questions
- <anything still unclear>
```

### Step 5: Confirm and hand off

Show the brief to the user. Ask: "This match what you want? Anything wrong or missing?"

When confirmed, the next phase is `prd-writer` skill.

## Recommendations Block

After producing the brief, ALWAYS output a Recommendations section:
- Things you're unsure about (flag for user)
- Risks based on what you heard
- Alternative approaches the user might not have considered
- Scope-cuts that would make v1 cheaper to ship

## Critical: do not skip

Even if the user says "just build it", run this skill. One round of questions saves hours of rework. If the user is impatient, ask the 3 most critical questions only and explicitly mark the rest as "Open Questions" in the brief.
