---
description: "Run full SDLC audit on the project. Covers architecture, domain logic, code, tests, security, docs, deployment. Use --depth=quick|standard|deep to control thoroughness."
argument-hint: "[--depth=quick|standard|deep] [--scope=path/to/dir]"
---

# /audit:full - Full SDLC Audit

Запускает полный аудит проекта по всем фазам SDLC.

## Аргументы

- `--depth=quick` (~5-10 минут): только high-signal findings, без mutation testing, без SAST tools
- `--depth=standard` (~30-60 минут, default): все фазы со всеми tools, без deep dive в подсистемы
- `--depth=deep` (~2-4 часа): standard + детальный анализ подсистем + property-based test suggestions

- `--scope=path/to/dir` (опциональный): ограничить аудит конкретной частью кодбазы

## Шаги выполнения

Используй skill `audit-orchestrator` для координации всего процесса. Орчестратор должен:

### 1. Pre-flight check

- Определить корень проекта (где находится `.git`, `package.json`, `pyproject.toml`, `go.mod`)
- Вызвать skill `language-detector` для определения языков и фреймворков
- Создать папку для отчёта: `docs/audit/<YYYY-MM-DD-HHmm>/` (timestamp гарантирует уникальность)
- Если minute precision недостаточна (несколько прогонов в одну минуту) - добавить -<seconds> суффикс
- Прочитать `audit.config.yaml` если есть в корне проекта - применить exclusions и thresholds

### 2. Phase orchestration

Запусти **последовательно** (не параллельно - subagent quota):

| # | Phase | Subagent | Skill | Skip in quick? |
|---|-------|----------|-------|----------------|
| 1 | Architecture | `architecture-auditor` | `architecture-audit` | No |
| 2 | Domain logic | `domain-auditor` | `domain-audit` | No |
| 3 | Code quality | `code-auditor` | `code-audit` + tooling-* skills | No |
| 4 | Tests | `test-auditor` | `test-audit` + tooling-* skills | mutation testing yes |
| 5 | Security | `security-auditor` | `security-audit` + tooling-* skills | SAST tools yes |
| 6 | Documentation | `docs-auditor` | `docs-audit` | No |
| 7 | Deployment | `deploy-auditor` | `deploy-audit` | No |

Для каждой фазы:
- Subagent читает свой skill
- Применяет к проекту (с учётом scope)
- Возвращает массив findings в JSON формате (см. `templates/finding.schema.json`)
- Findings записываются в `docs/audit/<TS>/<phase>/findings.json` + supporting файлы

### 3. Findings post-processing

После всех фаз:

1. Вызови skill `findings-classifier` для:
   - Дедупликации findings которые повторяются между фазами
   - Назначения severity по правилам (BLOCKER/CRITICAL/HIGH/MEDIUM/LOW/INFO)
   - Назначения effort estimate (XS/S/M/L/XL)
   - Risk-if-ignored оценки

2. Вызови skill `backlog-generator` для:
   - Сортировки по severity × impact / effort
   - Генерации `BACKLOG.md` с готовыми fix prompts
   - Каждый finding получает уникальный ID формата `<SEVERITY>-NNN`

### 4. Top-level artifacts

Создай:

- `docs/audit/<TS>/INDEX.md` - точка входа с навигацией
- `docs/audit/<TS>/EXECUTIVE_SUMMARY.md` - 1 страница для не-разработчика
- `docs/audit/<TS>/BACKLOG.md` - actionable findings
- `docs/audit/<TS>/METRICS.md` - numerical health (coverage %, mutation %, complexity и т.д.)

Используй `templates/audit-report.template.md` как основу для INDEX.md.

### 5. Final summary

Покажи пользователю:

- Путь к отчёту: `docs/audit/<TS>/INDEX.md`
- Сводку по severity: `X BLOCKER, Y CRITICAL, Z HIGH, ...`
- Топ-3 наиболее критичных findings с ID
- Подсказку: `/audit:fix <ID>` или `/audit:fix next` для починки

## Важные принципы

1. **Findings без evidence не публикуются** - каждое находочное должно ссылаться на конкретный файл:строку
2. **Severity обосновывается риском, не вкусом** - правила в `findings-classifier`
3. **Backlog actionable** - каждый finding имеет готовый fix prompt и verification checklist
4. **Не правь код во время аудита** - только обнаружение и описание
5. **Если phase fails** - продолжай остальные phases, помечай неудавшуюся как `INCOMPLETE` с причиной

## Что НЕ делать

- Не запускать тесты которые модифицируют состояние БД (только read-only)
- Не делать `git commit` или `git push`
- Не писать секреты или PII в отчёт
- Не запускать `/audit:codex` автоматически - это отдельная команда
