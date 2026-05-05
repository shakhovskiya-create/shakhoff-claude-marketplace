---
name: test-audit
description: "Audit test quality: coverage (statement+branch), mutation score, test pyramid, flakiness, AAA structure, naming. Multi-language. Uses tooling-* skills for coverage and mutation runners."
---

# Test Audit

Аудит **качества** тестов, не только количества.

## Принципы

1. **Coverage не равно качеству** - 100% coverage не значит ничего если assert'ы пустые
2. **Mutation score - the real metric** - тесты должны убивать мутантов
3. **Pyramid not pancake** - много unit, меньше integration, мало e2e
4. **AI-generated tests have signature pattern** - часто passes coverage не ловят регрессии (Toni Antunovic, MSR'26)

## Workflow

### T1. Test discovery

Найти test files:

```bash
# Python
find . -name "test_*.py" -o -name "*_test.py" 2>/dev/null | grep -v node_modules

# JS/TS
find . -name "*.test.ts" -o -name "*.test.tsx" -o -name "*.spec.ts" -o -name "*.spec.tsx" 2>/dev/null | grep -v node_modules

# Go
find . -name "*_test.go" 2>/dev/null
```

Подсчитать total tests (parsing test definitions).

### T2. Coverage

В quick mode - использовать существующий coverage report если есть.
В standard/deep - запустить:

- **Python**: `pytest --cov=src --cov-branch --cov-report=json:coverage.json`
- **JS/TS**: `vitest --coverage --coverage.reporter=json-summary` или `jest --coverage --coverageReporters=json-summary`
- **Go**: `go test -coverprofile=coverage.out -covermode=atomic ./...`

Парсить:
- Overall statement coverage %
- Overall branch coverage %
- Per-file breakdown
- Files with coverage < threshold (default 50%)

Создай `docs/audit/<TS>/tests/coverage-gaps.md`:

```
## Files with coverage < 50%
- apps/sales/views.py: 23% (HOT FILE)
- apps/billing/calculator.py: 18%
- apps/auth/middleware.py: 41% (security-sensitive)

## Branch coverage gaps
Files where statement coverage > branch coverage by >20%:
- apps/orders/processor.py: stmt 89%, branch 62% - sign of untested edge cases
```

### T3. Mutation Testing (deep mode only)

**Внимание**: mutation testing медленный (часы). В deep mode либо:
- Запускать только на critical модулях (определить из architecture-audit)
- Spinup только на 50-100 файлов с лучшим coverage (где mutation testing имеет смысл)
- Спросить пользователя подтверждение перед запуском

Tools:
- Python: `mutmut run --paths-to-mutate=src/sales/` (узкий scope)
- JS/TS: `npx stryker run`
- Go: `go-mutesting ./pkg/critical/...`

Mutation score interpretation:
- > 80% - excellent
- 60-80% - good
- 40-60% - mediocre (тесты ловят базовые баги)
- < 40% - poor (тесты в основном structural, не behavioral)

Создай `docs/audit/<TS>/tests/mutation-survivors.md`:

```
## Surviving mutants in apps/sales/calculator.py

Mutation: `total = price * quantity` → `total = price * 1`
  Survived in test_calculator_total_basic
  Reason: тест проверяет только что total > 0, не точное значение

Suggested test:
  def test_calculator_total_with_quantity():
      result = calculate_total(price=100, quantity=3)
      assert result == 300
```

### T4. Test Pyramid Analysis

Классифицировать тесты по типу. Often visible by:
- Folder structure (`tests/unit/`, `tests/integration/`, `tests/e2e/`)
- Markers (`@pytest.mark.integration`, `@vitest('integration')`)
- File naming conventions
- Imports (test imports DB → integration; imports browser driver → e2e)

Если структура не offers подсказки - manual classification по 30 random tests.

Создай `docs/audit/<TS>/tests/pyramid-analysis.md`:

```
## Test distribution

Unit:        134 (45%)
Integration:  98 (33%)
E2E:          67 (22%)

## Anti-patterns

✗ Inverted pyramid - too many e2e (22% should be ~10%)
✗ Tests using real DB classified as unit (apps/sales/test_models.py)
```

Ideal: 70/20/10 unit/integration/e2e.

### T5. Test Quality Review

Прочитать 10 random test files и оценить:

**AAA Structure**:
```python
def test_order_total_with_discount():
    # Arrange
    order = Order(items=[Item(price=100), Item(price=50)])
    discount = Discount(percent=10)
    
    # Act
    total = order.calculate_total(discount)
    
    # Assert
    assert total == 135
```

vs anti-pattern:
```python
def test_order():
    assert Order([Item(100)]).total() == 100
    o = Order([Item(50)])
    o.apply_discount(10)
    assert o.total() == 45
```

**Naming**:
- `test_calculate_total_with_discount_returns_discounted_price` ✓ (describes behavior)
- `test_order_total` ✗ (describes implementation)
- `test_1`, `test_basic` ✗ (uninformative)

**Test Isolation**:
- Тесты зависят от порядка? (state mutations between tests)
- Использует ли test database transactions/rollback?
- Параллельный запуск возможен?

### T6. Flakiness Detection

Если есть CI history (`.github/workflows/`, история runs):
- Тесты которые иногда failed но retry'ются
- Тесты с `@pytest.mark.flaky` или подобными

Local detection:
```bash
# Run tests multiple times, see what flakes
for i in {1..10}; do pytest --tb=no -q | tail -1; done
```

В deep mode опционально, в quick/standard - skip.

### T7. Skipped/Disabled Tests

Найти:
- `@pytest.mark.skip`, `@pytest.mark.xfail`
- `it.skip()`, `xit()` в JS/TS
- `t.Skip()` в Go
- `// @ts-expect-error` в тестах
- Закомментированные тесты

Каждый skipped test - либо deferred TODO либо actually broken. Это findings.

### T8. Slow Tests

Если есть test timing data (pytest --durations, vitest reporter):
- Тесты > 1s
- Топ-20 slowest

В standard/deep - запустить с durations и собрать.

## Severity Application

См. severity rules в `audit-tests.md` команды.

## Output

Findings в `docs/audit/<TS>/tests/findings.json`.

Supporting артефакты:
- `coverage-gaps.md`
- `mutation-survivors.md` (deep only)
- `pyramid-analysis.md`
- `coverage-raw/` (raw coverage reports)

## Manual review checklist

- [ ] Top 5 hot files имеют >70% branch coverage
- [ ] Critical bug fixes имеют regression tests
- [ ] Domain logic тестируется напрямую (не только через HTTP)
- [ ] Property-based tests существуют для invariants (Hypothesis, fast-check)
- [ ] Test data через factories, не копипаста
- [ ] Mocks/stubs не over-used (если 80% теста - mock setup, тест бесполезен)
