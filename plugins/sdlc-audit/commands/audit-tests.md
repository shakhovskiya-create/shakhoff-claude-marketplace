---
description: "Audit tests: coverage (statement+branch), mutation score, pyramid distribution, flakiness, AAA structure. Multi-language."
argument-hint: "[--depth=quick|standard|deep] [--scope=path/to/dir]"
---

# /audit:tests - Test Quality Audit

Не просто coverage, а **качество** тестов.

## Что проверяется

1. **Coverage** - statement coverage и branch coverage (важнее)
2. **Mutation score** - реально ли тесты ловят регрессии (только в `deep` mode)
3. **Test pyramid** - распределение unit/integration/e2e
4. **Flakiness** - есть ли тесты которые иногда падают
5. **AAA structure** - Arrange-Act-Assert чёткость
6. **Test naming** - имена тестов описывают поведение
7. **Test isolation** - тесты не зависят друг от друга
8. **Test data** - используются factories или копипаста сетапа?
9. **Slow tests** - тесты которые занимают >1s
10. **Skipped/disabled tests** - сколько и почему

## Шаги выполнения

Используй subagent `test-auditor` который применяет skill `test-audit`.

### 1. Discovery

- Найти test файлы (`test_*.py`, `*.test.ts`, `*_test.go`)
- Определить test runner (pytest, vitest, jest, go test)
- Прочитать конфиг (pytest.ini, vitest.config, и т.д.)

### 2. Run coverage

В `quick` mode - использовать существующий coverage если есть, не запускать заново.
В `standard`/`deep` - запустить coverage tool:

- **Python**: `pytest --cov --cov-branch --cov-report=json:coverage.json`
- **JS/TS**: `vitest --coverage` или `jest --coverage`
- **Go**: `go test -coverprofile=coverage.out ./... && go tool cover -func=coverage.out`

Сохрани в `docs/audit/<TS>/tests/coverage-raw/`.

### 3. Identify coverage gaps

Создай `docs/audit/<TS>/tests/coverage-gaps.md`:

- Файлы с coverage < 50%
- **Критично**: hot files (часто меняются) с низким coverage
- Branch coverage gaps (statement covered, но branches не все)

### 4. Mutation testing (только в deep mode)

Запустить mutation tool:

- **Python**: `mutmut run` (или `cosmic-ray` для сложных кейсов)
- **JS/TS**: `npx stryker run`
- **Go**: `go-mutesting ./...` (note: less mature чем для других языков)

**Внимание**: mutation testing медленный (часы для крупного проекта). В `deep` mode либо запускай только на critical модулях, либо предупреди пользователя о времени и спроси подтверждение.

Сохрани результаты в `docs/audit/<TS>/tests/mutation-survivors.md`.

### 5. Pyramid analysis

Создай `docs/audit/<TS>/tests/pyramid-analysis.md`:

- Подсчитать тесты по типу (unit/integration/e2e) - часто видно по структуре папок или маркерам
- Идеал: ~70% unit, ~20% integration, ~10% e2e
- Anti-pattern: 80% e2e (slow, flaky)

### 6. AAA and naming review

Прочитай 10 случайных test файлов:
- Чёткая ли AAA structure?
- Имена описывают **поведение** или **реализацию**?
- Test isolation - тесты не зависят от порядка?

### 7. Findings generation

Записать в `docs/audit/<TS>/tests/findings.json`.

## Severity rules для test findings

| Severity | Когда применять |
|----------|-----------------|
| CRITICAL | Coverage <30% в core domain. Mutation score <40% (тесты не ловят регрессии). Inverted pyramid (>50% e2e). |
| HIGH | Coverage <60% в core. Flakiness >5% тестов. Test isolation issues (depends on order). |
| MEDIUM | Branch coverage значительно ниже statement coverage. AAA structure отсутствует. |
| LOW | Naming issues. Slow tests без mark'ов. Skipped tests без объяснения. |

## Output

- Сводка в чат: coverage %, mutation score (если запущен), test count, pyramid breakdown
- Путь к деталям: `docs/audit/<TS>/tests/`
