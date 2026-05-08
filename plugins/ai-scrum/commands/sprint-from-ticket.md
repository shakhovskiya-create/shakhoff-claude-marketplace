---
description: Start a sprint from an existing tracker ticket (Jira/Linear/GitHub Issues). Pulls title, body, comments, AC, labels via tracker MCP, then runs decomposition.
argument-hint: "<ticket-id-or-url> [--strict-ac] [--depth=quick|standard|deep]"
---

# /sprint:from-ticket

Wraps `/sprint:start` with tracker-driven scope.

## Steps

1. Detect tracker provider via `ai-scrum:tracker-integration` skill.
2. Fetch ticket: title, description, AC (often listed in body or in linked design doc), labels, comments, attachments.
3. Run `ai-scrum:context-investigator` skill to gather repo context (routes/files mentioned in ticket).
4. Build a synthetic plan:
   - feature = ticket.id slug
   - goal = ticket.title
   - context = ticket.description
   - tasks = decomposed via `ai-scrum:task-decomposer` (mode B with input)
   - source.kind = "ticket", source.ref = "<provider>:<id>"
5. Save as `docs/sprints/<ticket-id>/plan.md` + `plan.json`.
6. Hand-off to `/sprint:start --plan=<path>`.
7. Cross-link tracker_ref в каждом таске.

## With `--strict-ac`

Refuse to proceed if ticket has no parsable AC. Emit instructions for the user to add AC to ticket.

## Companion command

`/sprint:from-query "<jql-or-filter>"` — same flow but for multiple tickets (creates one sprint cycle per ticket OR a multi-task sprint, asks user).
