---
description: Start a new feature from scratch - runs the full SDLC pipeline (Discovery → Requirements → Architecture → Implementation → Verification → Ship)
argument-hint: [short feature description]
---

# /new-feature command

You are starting a new feature: **$ARGUMENTS**

Run the full pipeline. Do NOT skip phases. Do NOT write code in early phases.

## Phase 1: Discovery

Use the `product-analyst` sub-agent. It will:
1. Apply `interview` skill - ask 5-10 specific questions
2. Produce `docs/specs/<feature-slug>/brief.md`

WAIT for user confirmation before proceeding.

## Phase 2: Requirements (PRD)

Use the `prd-writer` skill. Produce `docs/specs/<feature-slug>/prd.md` with:
- Functional requirements (Given/When/Then acceptance criteria)
- Non-functional requirements (measurable targets)
- Open questions
- Solutioning Gate Check Score (must be ≥ 80)

WAIT for user confirmation.

## Phase 2.5: User Stories

Apply `user-stories` skill. Produce `docs/user-stories/<feature-slug>/stories.md` with INVEST-compliant stories.

## Phase 3: Architecture

Use the `system-architect` sub-agent. It will:
1. Apply `ddd-modeling` if domain has multiple subdomains/aggregates
2. Apply `architecture` skill
3. Apply `adr-writer` for major decisions
4. Run Solutioning Gate Check (≥ 80)

WAIT for user confirmation.

## Phase 3.5: Sprint Plan

Apply `sprint-planning` skill. Produce sprint sequence.

## Phase 4: Implementation

For each story in the first sprint:
1. Plan in Plan Mode (Shift+Tab x2)
2. If story touches an unfamiliar data source: invoke `data-investigator` sub-agent FIRST
3. If story is UI from mockup: invoke `mock-implementer` sub-agent
4. Otherwise route to the appropriate stack agent (`backend-go`, `backend-python`, `backend-django`, `frontend-react`, `frontend-vue`)
5. Apply `tdd` skill: red → green → refactor
6. Auto-accept after plan approved

## Phase 5: Verification

Invoke `verifier` sub-agent. Apply `verify` skill. STOP if anything fails.

## Phase 6: Code Review

Invoke `code-reviewer` sub-agent. Fix critical/high findings before merging.

## Phase 7: Ship

Run `/commit-push-pr`. Hand off to `/babysit` if PR needs ongoing review responses.

## At Every Phase

- Apply `continuous-improvement` skill: output Recommendations section
- If something breaks: STOP, invoke `debugger` sub-agent, do not push through

## Output to user

After each phase, summarize what was done in 3-5 bullets. List any decisions the user needs to confirm. Then proceed when confirmed.
