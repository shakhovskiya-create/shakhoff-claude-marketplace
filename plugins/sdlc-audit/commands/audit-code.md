---
description: "Audit code quality: SOLID violations, complexity hotspots, duplication, dead code, code smells. Multi-language: Python, JS/TS, Go."
argument-hint: "[--depth=quick|standard|deep] [--scope=path/to/dir]"
---

# /audit:code - Code Quality Audit

Аудит качества кода с использованием SAST tools и ручного анализа.

## Что проверяется

1. **SOLID violations** - SRP, OCP, LSP, ISP, DIP
2. **Cyclomatic complexity** - функции/методы с CC > 10
3. **Cognitive complexity** - часто более полезный метрик чем cyclomatic
4. **Duplication** - copy-paste blocks
5. **Dead code** - неиспользуемые функции, импорты, переменные
6. **Long methods/classes** - >50 строк методы, >300 строк классы
7. **Deep nesting** - if-в-if-в-if на 4+ уровня
8. **Magic numbers/strings** без объяснения
9. **Naming issues** - неинформативные имена (data, info, manager)
10. **Comments smell** - комментарии описывают **что**, а не **зачем**

## Шаги выполнения

Используй subagent `code-auditor` который применяет skill `code-audit` + соответствующий tooling skill.

### 1. Language detection

Запусти `language-detector` чтобы понять какие языки в проекте.

### 2. Run SAST tools (для standard и deep)

В `quick` mode - только Claude reading code.
В `standard`/`deep` mode - запускай tools соответствующего языка через skill `tooling-<lang>`:

- **Python**: ruff (linting), mypy (типы), radon (complexity), vulture (dead code)
- **JS/TS**: ESLint, knip (dead exports), tsc (типы), complexity-report
- **Go**: golangci-lint, staticcheck, deadcode, gocyclo

Сохрани сырые выходы tools в `docs/audit/<TS>/code/tooling-output/`.

### 3. Aggregate and prioritize

Не все findings от tools одинаково важны. Skill `code-audit` должен:

- Группировать findings по category
- Отбрасывать заведомо noise (style-only где нет business impact)
- Приоритизировать hot paths (часто меняемый код важнее редко меняемого)

Используй git history если возможно: `git log --pretty=format: --name-only | sort | uniq -c | sort -rg | head -20` показывает hot files.

### 4. Manual review через Claude

В `standard` и `deep` mode прочитай **топ-5 hot files** и оцени:
- SOLID adherence
- Качество абстракций
- Naming
- Когезия / связность модуля

### 5. Specific reports

Создай:
- `docs/audit/<TS>/code/complexity-hotspots.md` - топ-10 функций/методов по CC и cognitive complexity
- `docs/audit/<TS>/code/duplication-report.md` - крупные дубли
- `docs/audit/<TS>/code/findings.json` - все findings

## Severity rules для code findings

| Severity | Когда применять |
|----------|-----------------|
| CRITICAL | Cyclomatic complexity > 30 в hot path. Duplication >100 LOC в 3+ местах. |
| HIGH | God classes (>500 LOC). SOLID SRP violations в core domain. Dead code в production paths. |
| MEDIUM | Complexity 15-30. Magic numbers в business logic. Deep nesting >5. |
| LOW | Naming concerns. Style-only issues. Dead code в test utilities. |

## Output

- Сводка в чат: количество findings по severity, топ-5 hot files с проблемами
- Путь к деталям: `docs/audit/<TS>/code/`
