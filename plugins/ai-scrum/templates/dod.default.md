# Default Definition of Done

This is the **baked-in default** DoD for ai-scrum sprints. It's loaded automatically without user setup.

Customizations via `/sprint:dod-customize` can ADD criteria but cannot REMOVE mandatory ones.

## Mandatory criteria (cannot be disabled)

### 1. All steps marked
All sprint backlog steps must be marked one of:
- `done` (completed successfully)
- `skipped` (with mandatory justification)
- `failed` (with reason and optional fallback)

No step can be left unmarked.

### 2. Sprint goal addressed
The final checkin of the sprint must explicitly state whether the sprint goal was:
- `achieved` (fully met)
- `partial` (with explanation of what's deferred)
- `not achieved` (with explanation of why)

### 3. Increment artifacts exist
All declared increment artifacts (files mentioned in sprint plan) must:
- Physically exist as files in expected paths
- Be non-empty (not zero-byte placeholder)
- Match described content type (markdown is markdown, code is code)

### 4. HANDOFF.md updated
HANDOFF.md must be updated within this sprint to reflect:
- Recent activity (this sprint's outcomes)
- Open questions (any deferred issues)
- Important decisions (architectural, business, technical)
- Next session priorities

Updates are validated by handoff-keeper subagent (fresh context).

### 5. Test-first compliance
For every production code change in this sprint:
- A corresponding test file change must precede it
- OR `/sprint:test-exempt` was invoked with documented justification

This is enforced by `pre-tool-use-test-first.sh` hook.

### 6. Test increment
- If sprint included production code changes: at least 1 test file added or modified
- If sprint was audit/research/documentation: N/A applies, must be documented in DoD justification

### 7. Internal SE review passed
Senior Engineer reviewer subagent must complete review with one of:
- `PASS` (no blocking issues)
- `WAIVE` (explicit waiver with documented reason)

`FAIL` blocks sprint closure until issues addressed.

## Conditional criteria

These apply when their condition is met for the sprint.

### 8. External Codex review
**When applicable**: codex-plugin-cc plugin is installed
**Requirement**: Codex review completes with PASS or AGREE_WITH_CLAUDE verdict

If Codex unavailable (network, geofence) - graceful skip with logging.

### 9. ADR for architectural decisions
**When applicable**: Sprint introduces significant architectural changes:
- New framework or major library
- Database schema migration with structural changes
- Auth flow modification
- API contract change
- New service/component boundary

**Requirement**: ADR file created or updated to document the decision.

### 10. Rollback plan for risky changes
**When applicable**: Sprint includes:
- Database migrations
- Destructive operations (data deletion, schema removal)
- Breaking API changes
- Config changes affecting production

**Requirement**: Rollback plan documented in task or ADR.

### 11. No regressions
**When applicable**: Sprint included code changes
**Requirement**: All previously passing tests still pass.

### 12. LSP no errors in changed files
**When applicable**: LSP integration is available for project's languages
**Requirement**: LSP shows no type errors or unresolved references in files changed by this sprint.

### 13. Mutation score threshold
**When applicable**: `mutation_testing.enabled = true` in config AND sprint added/modified tests
**Requirement**: Mutation score for changed test files ≥ configured threshold (default 60%).

## Verification

Each DoD criterion is verified before sprint can close:
- Some criteria checked automatically (file existence, test file presence, hook invocations)
- Some criteria checked by subagents (HANDOFF.md update validity, SE review)
- Some criteria checked through evidence (LSP MCP query, mutation tool output)

If any mandatory criterion fails - sprint cannot close.
If applicable conditional criterion fails - sprint cannot close in `strict` mode (can warn-only in `lenient`).
