---
description: Audit the .claude/ setup for conflicts, stale instructions, drift from current Claude Code spec.
argument-hint: "[--fix]"
---

# /audit-config command

Read and analyze the current `.claude/` setup. Look for:

1. **Conflicts in CLAUDE.md**
   - Rules that contradict each other
   - Rules that contradict skills or agents
   - Rules that may be obsolete based on Claude Code version

2. **Skill issues**
   - Skills with descriptions that don't trigger reliably (vague triggers)
   - Skills that overlap (two skills both claim to handle X)
   - Skills referenced in CLAUDE.md but not present
   - Skills present but never referenced (dead weight)

3. **Agent issues**
   - Agents with overlapping responsibilities
   - Agents with `tools:` lists that miss tools they need
   - Agents with `model:` set inappropriately for their work

4. **Hooks**
   - Hook scripts that don't have execute permission
   - Hooks that reference tools not installed
   - Hooks that fail silently (errors swallowed)

5. **Settings.json**
   - Permissions that are too lax (allow patterns that shouldn't be there)
   - Permissions that are too strict (deny patterns blocking common ops)
   - Stale model name
   - Stale hook references

6. **Spec drift**
   - If Context7 MCP is available: fetch current Claude Code documentation
   - Compare config against current best practices
   - Flag features that the user's setup is missing (e.g., new skill APIs)

7. **Documentation drift**
   - Files in `docs/data-sources/` older than 30 days (likely stale)
   - ADRs marked Accepted but Superseded behavior is in code
   - User stories without corresponding implementation

## Output

Produce `docs/audit/<date>-config-audit.md`:

```markdown
# Config Audit - <date>

## 🔴 Critical (fix now)
- ...

## 🟠 High (fix this week)
- ...

## 🟡 Medium (when convenient)
- ...

## 🟢 Suggestions (consider)
- ...

## Stale references
- <list of files/configs that look outdated>

## Suggested cleanups
- <files that could be deleted>

## Suggested additions
- <missing capabilities>
```

## Frequency

Run this every 2 weeks (set `/loop 2w /audit-config` if your platform supports week-scale loops; otherwise run manually).
