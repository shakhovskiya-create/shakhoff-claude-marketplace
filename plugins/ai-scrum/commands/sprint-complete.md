---
description: "Attempt to close current sprint. Triggers DoD validation gate, internal SE review, external Codex review (if available), retrospective. HARD GATE - blocks if DoD fails."
argument-hint: "[--force \"<retrospective explanation>\"]"
---

# /sprint:complete - Close current sprint

Попытка закрыть active sprint - запускает full DoD validation chain.

## Аргументы

- (no args) - normal completion through gates
- `--force "<reason>"` - force close с overriding DoD failures (rare, requires retrospective explanation)

## Workflow

### 1. Pre-check

- Active sprint exists?
- All tasks в sprint имеют terminal status (done/failed/skipped/cancelled)?

If no - error message с list of incomplete tasks.

### 2. DoD validation gate

Apply skill `dod-validator`:

Check all mandatory criteria:
1. All steps marked
2. Sprint goal explicitly addressed
3. Increment artifacts physically exist
4. HANDOFF.md updated within sprint window
5. Test-first compliance
6. Test increment satisfied (or N/A documented)
7. Internal SE review passed (will run if not yet)

Plus applicable conditional:
8. External Codex review (if codex-plugin-cc installed)
9. ADR for architectural decisions (if any)
10. Rollback plan для risky changes
11. No regressions
12. LSP no errors (if LSP available)
13. Mutation score (if enabled)

### 3. If gate FAILS

Display blocking criteria:

```
DoD validation FAILED. Sprint cannot close.

Blocking criteria:
  ✗ HANDOFF.md not updated in this sprint
  ✗ Test increment missing - production code changes без test changes

Resolution required:
  1. Update HANDOFF.md with sprint outcomes
     /sprint:checkin "HANDOFF.md updated" --evidence=HANDOFF.md
  
  2. Add tests for changes (или explicit /sprint:test-exempt с reason)

After resolving - retry /sprint:complete.
```

### 4. If gate PASSES

#### 4.1 Internal SE review

Запустить subagent `senior-engineer` (fresh context):
- Apply provided SE prompt
- Extended test review для fake test detection
- Verdict: PASS / FAIL / WAIVE

If FAIL - block sprint close, return findings.
If WAIVE - record justification, continue.

#### 4.2 External Codex review (если codex-plugin-cc установлен)

Запустить через `codex-bridge` subagent.
Verdict: AGREE / DISAGREE / FOUND_NEW_ISSUES.

If FOUND_NEW_ISSUES with BLOCKER/CRITICAL - block, return findings.
If lower severity - log в retrospective, continue.

#### 4.3 Retrospective

Запустить subagent `retrospective-author` (fresh context):
- Generate `.sprints/active/retrospective-sprint-{N}.md`

#### 4.4 HANDOFF.md update validation

Запустить `handoff-keeper` subagent:
- Validate HANDOFF.md update is meaningful
- All required sections present
- Content reflects sprint outcomes

If validation fails - request executor to revise HANDOFF.md update.

#### 4.5 Sprint marked complete

Update `.sprints/active/_state.json`:
- Sprint N status: complete
- Move to Sprint N+1 (if exists)
- Or trigger task cycle finalization (if last sprint)

### 5. If --force specified

Skip blocking checks:
- Document override reason in retrospective (extensive logging)
- Mark sprint as completed_with_force
- Add waivers to retrospective как technical debt
- HANDOFF.md mentions force close

Force close should be RARE - use only когда criteria genuinely impossible.

## Final task cycle wrap-up (if last sprint)

When last sprint closes:
- Final task cycle retrospective (cross-sprint trends)
- HTML report generation (skill `html-report-generator`)
- Archive `.sprints/active/*` to `.sprints/archive/<TS>/`
- Final HANDOFF.md update (executive summary)
- User notification with final summary

## Output

If success:
```
✓ Sprint {{N}} closed successfully

Sprint summary:
  Goal: {{achieved | partial | not achieved}}
  Tasks: {{X done, Y skipped, Z failed}}
  Time: {{actual}} min (estimated {{est}} min, {{±%}})
  
Reviews:
  Internal SE: {{verdict}}, {{N}} findings
  External Codex: {{verdict or N/A}}
  
Next: {{Sprint N+1 starting | All sprints complete - generating final report}}
```

If blocked:
```
✗ Sprint {{N}} cannot close - DoD validation failed

[Blocking criteria with resolution instructions]
```

## Edge cases

### Sprint closed with WAIVE

Если SE review verdict WAIVE с reason:
- Sprint closes
- WAIVE recorded в retrospective
- Findings logged как technical debt
- HANDOFF.md mentions accepted debt

### All sprints complete via partial

Если series of partial completions:
- Final report still generated
- Overall verdict: partial
- HANDOFF.md emphasizes deferred items
- User clearly informed что не all goals достигнуты
