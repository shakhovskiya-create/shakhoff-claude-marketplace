---
description: "Mark a step as failed with mandatory reason. Fallback can be specified via /sprint:fallback."
argument-hint: "\"<step>\" \"<reason>\" [--error-log=<file>]"
---

# /sprint:fail - Mark step failed

Отмечает шаг как failed с обязательным reason.

## Аргументы

- `"<step>"` (обязательно): какой шаг failed
- `"<reason>"` (обязательно): почему. Должно быть specific, не vague.
- `--error-log=<file>` (опциональный): путь к error output файлу

## Использование

```
/sprint:fail "A2 dependency analysis - pydeps errored" "Python 3.13 incompatibility, ImportError on ast module" --error-log=/tmp/pydeps-stderr.log
```

## Что происходит

1. Step marked as failed в sprint-{N}.md checkin log
2. Reason recorded
3. Если error-log provided - copy to `.sprints/active/failures/`
4. Suggest /sprint:fallback для alternative approach

## Reason quality

В strict mode reason должна быть >20 chars и specific:

GOOD:
- "Python 3.13 incompatibility, ImportError on ast module"
- "Network timeout connecting to PyPI for dependency check"
- "File access denied: /var/lib/db requires elevated permissions"

BAD (rejected):
- "didn't work"
- "error"
- "failed"
- empty string

## Workflow continuation

After /sprint:fail:

Option 1: Use fallback
```
/sprint:fallback "A2" "Use madge for JS deps, manual import analysis for Python"
```

Option 2: Skip
```
/sprint:skip "A2" "Cannot analyze deps with current tooling - documented as gap"
```

Option 3: Continue (if step не critical)
- Step marked failed
- Move to next step
- DoD validator may flag missing critical step later

## Output

Updated sprint-{N}.md с fail entry.
Optional error log copied to `.sprints/active/failures/`.
