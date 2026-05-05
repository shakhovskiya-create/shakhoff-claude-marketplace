---
description: "Mark a step as skipped with mandatory justification. Used for steps not applicable in current context (e.g., depth=quick skips mutation testing)."
argument-hint: "\"<step>\" \"<justification>\""
---

# /sprint:skip - Mark step skipped

Отмечает шаг как skipped с обязательной justification.

## Аргументы

- `"<step>"` (обязательно): какой шаг skipped
- `"<justification>"` (обязательно): почему skipped. Должна быть consistent с methodology rules.

## Использование

```
/sprint:skip "A3 reverse-engineer C4" "depth=standard, C4 reverse-engineering only at depth=deep per architecture-audit methodology"
```

## Когда применять

Step skipped когда **не applicable** в current context:

GOOD reasons (accepted):
- "depth=quick mode, this step requires standard or deep" (matches methodology)
- "Project has no docs/ folder, ADR review N/A" (matches can_skip_if condition)
- "Mutation testing disabled in config, score check N/A" (config-based)
- "audit task without code changes, test increment N/A с justification"

BAD reasons (rejected):
- "Will do later"
- "Don't have time"
- "Not interested"
- empty string

## Validation

В strict mode:
- Justification >= 30 chars
- Reasonable - не just "N/A"
- If methodology has `can_skip_if` condition - justification should match it

## Workflow

1. Step marked as skipped в sprint-{N}.md
2. Justification recorded
3. Continues с next step
4. DoD validator counts skipped в final assessment:
   - Steps with mandatory: yes that были skipped - flag
   - SE review may verify justifications were valid

## Comparison with /sprint:fail

- **fail**: что-то failed unexpectedly (need fallback)
- **skip**: step не applicable (was always going to skip)

Different intent, different downstream handling.

## Output

Updated sprint-{N}.md с skip entry и justification.
