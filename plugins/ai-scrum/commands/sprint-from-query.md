---
description: Start sprint(s) from a tracker query (JQL / Linear filter / GitHub search). Bulk variant of /sprint:from-ticket.
argument-hint: "<query-string> [--mode=one-sprint-per-ticket|one-sprint-bundle] [--limit=<n>]"
---

# /sprint:from-query

Запускает skill `tracker-integration` для query → list of tickets.

## Steps

1. Resolve provider; run query.
2. Show preview list (id, title, size estimate).
3. Ask user: bundle into single sprint OR one cycle per ticket.
4. For each ticket → invoke `/sprint:from-ticket` flow inline.
5. Build plan with cross-ticket dependencies if bundled.

Falls back gracefully если provider MCP отсутствует.
