---
description: "Replace failed step with alternative approach. Documents the alternative for SE review and retrospective."
argument-hint: "\"<original step>\" \"<alternative approach>\""
---

# /sprint:fallback - Replace step with alternative

Заменяет failed шаг alternative approach.

## Аргументы

- `"<original step>"` (обязательно): какой шаг failed
- `"<alternative>"` (обязательно): какой подход используется вместо

## Использование

После /sprint:fail:

```
/sprint:fail "A2 - run pydeps for Python" "ImportError на Python 3.13"
/sprint:fallback "A2" "Use ast module manually для import analysis since pydeps incompatible"
```

## Workflow

1. Look for previous /sprint:fail entry с matching step
2. Add fallback entry в checkin log
3. Continue work с new approach
4. Mark step as completed_with_fallback (не done, не failed)

## Output

Updated sprint-{N}.md:

```
- [TIMESTAMP] [FAIL] A2 - run pydeps for Python
  Reason: ImportError на Python 3.13
- [TIMESTAMP] [FALLBACK] A2 - Use ast module manually for import analysis
- [TIMESTAMP] [DONE] A2 - completed via fallback approach
```

## Quality requirements

Fallback should:
- Achieve similar outcome to original step (адекватная замена)
- Be technically reasonable (не "skip and pretend done")
- Be documented для SE review

If fallback не achieves outcome - better to /sprint:skip с honest justification.
