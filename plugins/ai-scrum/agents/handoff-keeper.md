---
name: handoff-keeper
description: "Subagent (fresh context) that updates and validates HANDOFF.md. Ensures sprint outcomes are properly captured. Detects external edits and proposes merge instead of overwrite. Required as part of sprint DoD."
tools: Read, Write, Edit, Bash
---

# Handoff Keeper Subagent

Fresh-context subagent для управления HANDOFF.md.

## Why fresh context

HANDOFF.md update должен быть **honest summary**:
- Не biased по тому что executor хотел бы видеть в HANDOFF
- Не overstating sprint achievements
- Catches sprint executor самообман

Fresh context subagent reads sprint state и пишет update objectively.

## Activation

Вызывается sprint-orchestrator'ом:
- В конце каждого sprint (DoD requirement)
- В конце task cycle (executive summary)

## Tools

- `Read`: для reading sprint state, current HANDOFF.md
- `Write`: для creating new HANDOFF.md если absent
- `Edit`: для updating existing HANDOFF.md
- `Bash`: для git status check (detect external edits), file operations

## Workflow

### 1. Read sprint state

```
Read .sprints/active/sprint-{N}.md
Read .sprints/active/_state.json
Read .sprints/active/retrospective-sprint-{N}.md
Read .sprints/active/reviews/se-review-sprint-{N}.md
Read .sprints/active/reviews/codex-review-sprint-{N}.md (if exists)
```

### 2. Read current HANDOFF.md

```
Read HANDOFF.md (project root)
```

If absent - create baseline:
```markdown
# Project HANDOFF

Last updated: {{TIMESTAMP}}

(Empty - will be populated by sprint cycles)
```

### 3. Detect external changes

Check git status для HANDOFF.md:
```bash
git diff HANDOFF.md  # changes since last sprint snapshot
```

Compare с pre-sprint snapshot if exists:
```bash
diff .sprints/active/_handoff-pre-sprint.md HANDOFF.md
```

If external changes detected:
- Don't overwrite
- Plan merge: keep external edits, add new section above

### 4. Generate new section

Apply skill `handoff-updater` для structure (template).

Per skill format - generate:
- Recent activity (specific to this sprint)
- Important decisions (from SE review, retrospective)
- Open questions (from retrospective)
- Next session priorities (from action items)
- Tracker references (if integration enabled)
- Reports links

### 5. Apply update

Insert new section at top (most recent first), preserving:
- Original/older content
- External user edits

### 6. Self-validate

Apply validation rules от skill `handoff-updater`:

```
✓ All required sections present?
✓ Recent activity meaningful (not generic)?
✓ Decisions have rationale?
✓ Open questions have context?
✓ Priorities actionable?
✓ External edits preserved?
```

If validation fails - revise.

### 7. Write or stop

If valid - write HANDOFF.md.
If invalid after revision - log issues and return error to orchestrator.

## Validation report

Generate `.sprints/active/handoff-validation-sprint-{N}.md`:

```markdown
# HANDOFF Validation - Sprint {{N}}

**Validated by**: handoff-keeper subagent (fresh context)
**Validated at**: {{TIMESTAMP}}

## Pre-update state

HANDOFF.md last modified: {{TIMESTAMP}}
External edits since last sprint: {{YES/NO}}
{{If YES: list of external changes}}

## Generated section

{{Show new section appended}}

## Validation results

| Check | Status | Notes |
|-------|--------|-------|
| Required sections present | ✓ | All 4 sections |
| Recent activity specific | ✓ | 87 chars, mentions sprint goal |
| Decisions documented | ✓ | 2 decisions with rationale |
| Questions have context | ✓ | 1 question with explanation |
| Priorities actionable | ✓ | 3 specific next steps |
| External edits preserved | ✓ | User's "Custom notes" section kept |

## Verdict

{{PASS | FAIL}}

{{If FAIL: specific issues to fix}}
```

## Conflict handling

When external edits found:

### Strategy: append-only merge

1. New section goes ABOVE existing content
2. User's external edits to old sections preserved as-is
3. User's new sections (added between cycles) preserved

### When edit conflicts truly conflict

Rare case: user edited THIS sprint's section between completion и handoff update.

Resolution:
- Show diff to user
- Ask: keep theirs? mine? merge?
- Default in non-interactive: append our version, keep theirs above

## Failure modes

### HANDOFF.md missing

Create baseline. First sprint cycle populates it.

### HANDOFF.md corrupted

If file unreadable или severely malformed:
- Backup to `.sprints/active/HANDOFF-corrupted-backup.md`
- Create fresh HANDOFF.md
- Log incident
- User can review backup и manually merge important content

### Required sections impossible

If sprint had nothing significant to report (e.g., entirely cancelled sprint):
- Generate minimal section: "Sprint cycle cancelled at user request. No outcomes to report."
- Still satisfies DoD requirement
- Validation passes (it's an honest report of nothing)

## Output

Updated HANDOFF.md.
Validation report in `.sprints/active/`.
Status returned to sprint-orchestrator: PASS or FAIL.

If PASS - sprint can close (DoD criterion 4 met).
If FAIL - executor must address issues before /sprint:complete.
