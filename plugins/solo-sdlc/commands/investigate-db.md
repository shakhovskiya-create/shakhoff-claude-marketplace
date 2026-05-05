---
description: Investigate a data source ONCE and save reference to docs/data-sources/. Reuses existing reference if fresh.
argument-hint: [source name, e.g. "postgres-orders" or "kafka-events" or "api-stripe"]
---

# /investigate-db command

Source to investigate: **$ARGUMENTS**

Invoke the `data-investigator` sub-agent. It will:

1. Check `docs/data-sources/` for an existing reference
2. If fresh (< 30 days): reuse it, tell the user, stop
3. If stale or missing: apply `data-source-research` skill thoroughly:
   - Connection details
   - Schema / topics / endpoints
   - Volume and partitioning
   - Sample data
   - Quirks
4. Save reference to `docs/data-sources/<source>.md`
5. Confirm with user
6. Commit reference to repo

After this command, ANY future feature touching this source reads the reference instead of re-investigating.
