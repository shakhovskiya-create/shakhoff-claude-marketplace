---
description: "Mark current task as test-exempt with mandatory reason. Allows production code changes без preceding test. Use ONLY for legitimate cases (generated code, configs, migrations). Logged for SE review attention."
argument-hint: "\"<reason>\""
---

# /sprint:test-exempt - Mark task test-exempt

Marks current task как test-exempt - allows production code без preceding tests.

## Аргументы

- `"<reason>"` (обязательно): legitimate justification

## Когда применять

**Acceptable cases**:
- Migration scripts (tested через dry-run и staging)
- Generated code (tested via generator's tests)
- Configuration files (tested manually или env-specific)
- Documentation
- Build/deployment scripts
- Pure formatting changes

**NOT acceptable**:
- "Will write tests later"
- "Tests are slow"
- "Already covered" без specifying where
- Empty или vague reason

## Validation

В strict mode:
- Reason >= 30 chars
- Specific (не vague)
- Reason matches one of recognized patterns

Example acceptable reasons:
```
/sprint:test-exempt "Migration script - tested via dry-run on staging environment with full data copy"
```

```
/sprint:test-exempt "Generated code from OpenAPI spec - tested through generator's own test suite"
```

```
/sprint:test-exempt "Pure configuration file (.env.example) - no executable logic"
```

Example REJECTED:
```
/sprint:test-exempt "skip tests"
# Too vague, will be rejected
```

## Workflow

### 1. Read current task

Verify there is active task в active sprint.

If not - error:
```
No active task. Test-exempt только applicable to active task.
```

### 2. Validate reason

Check length, specificity, не in blacklist of empty reasons.

### 3. Mark task as test-exempt

Update `.sprints/active/tasks/T-{N}.md`:
```markdown
## Test-exempt
- Reason: "Migration script - tested via dry-run on staging"
- Marked at: 2026-04-30 14:32:15
- Applies to: this task only
```

### 4. Log

`.sprints/active/test-exemptions.log` (append):
```
2026-04-30 14:32:15 | T-3 | Migration script - tested via dry-run on staging
```

### 5. SE review notification

Mark в task для SE review attention:
- SE reviewer will examine exempt reason
- Determine если justified
- If not - flag в review findings

## Effect

After /sprint:test-exempt:
- pre-tool-use-test-first hook allows production code changes для this task
- Production changes still tracked в tool-history
- DoD validator notes exemption rather than failing test-first compliance check

## Validation by SE reviewer

Senior engineer reviewer subagent has explicit instruction:
- For each test-exempted task - verify reason genuine
- Common red flags:
  - Reason vague ("for now", "later")
  - Reason doesn't match what was changed (claimed "config" но changed business logic)
  - Repeated exemptions for same person (pattern of avoiding tests)

If SE reviewer finds questionable exemption - flag в review findings, may FAIL sprint review.

## Output

Updated task file + exemption log.

```
✓ Task T-3 marked test-exempt
  Reason: "Migration script - tested via dry-run on staging environment with full data copy"
  
This task can have production code changes без preceding tests.
SE reviewer will verify exemption is justified.
```

## Cannot revoke

Once /sprint:test-exempt'ed - task stays exempt for entire sprint cycle. Can't undo (would defeat purpose).

If decided was wrong - task должен be cancelled и re-done без exemption.
