# HANDOFF.md update template

This template defines what an ai-scrum sprint must add to HANDOFF.md.

## Section structure

Each sprint cycle adds a section like this:

```markdown
## Sprint cycle: {TASK_NAME} ({DATE})

### Recent activity

Brief description of what was done in this sprint cycle.
{{2-4 sentences}}

### Important decisions

Architectural, business, or technical decisions made:
- {{Decision 1}}: {{rationale}}
- {{Decision 2}}: {{rationale}}

If no significant decisions: "No significant decisions in this cycle."

### Open questions

Questions/issues deferred to next cycle:
- {{Question 1}}: {{context}}
- {{Question 2}}: {{context}}

If no open questions: "No open questions."

### Next session priorities

Suggested priorities for next session:
1. {{Priority 1}}
2. {{Priority 2}}
3. {{Priority 3}}

### Tracker references

If tracker integration enabled, tickets:
- {{T-1}}: {{TRACKER_TICKET_LINK}}
- {{T-2}}: {{TRACKER_TICKET_LINK}}

### Reports

- HTML report: [{{ARCHIVE_PATH}}/report.html]({{ARCHIVE_PATH}}/report.html)
- Retrospective: [{{ARCHIVE_PATH}}/retrospective.md]({{ARCHIVE_PATH}}/retrospective.md)
```

## Validation rules (handoff-keeper checks)

1. Each required section present (no skipped sections)
2. "Recent activity" non-empty and specific to this sprint cycle
3. Decisions or "no significant decisions" explicit
4. Open questions noted or explicit "no open questions"
5. Priorities provide actionable next steps
6. If tracker enabled: ticket references included
7. Links to reports valid (if HTML report generated)

## Conflict handling

If HANDOFF.md was modified outside of sprint cycle:
- handoff-keeper detects via comparing pre-sprint and post-sprint git state
- Proposes merge (not overwrite)
- User can review merge before applied

## Insertion point

New sprint cycle sections go at TOP of HANDOFF.md (most recent first).
Old cycles remain below. After 30 cycles, oldest auto-archived to HANDOFF-archive.md.
