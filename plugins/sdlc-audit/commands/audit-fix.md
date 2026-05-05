---
description: "Apply fixes from the audit backlog. Use 'next' for highest-priority unfixed finding, specific ID, or filter by severity."
argument-hint: "<finding-id|next|all> [--severity=BLOCKER|CRITICAL|HIGH|MEDIUM|LOW]"
---

# /audit:fix - Apply Audit Fix

Берёт finding из последнего отчёта аудита и применяет фикс.

## Аргументы

- `/audit:fix next` - следующий unfixed finding по приоритету
- `/audit:fix CRITICAL-001` - конкретный finding по ID
- `/audit:fix all` - все findings подряд (с подтверждением между severity levels)
- `/audit:fix --severity=CRITICAL` - все CRITICAL findings подряд

## Шаги выполнения

### 1. Найти последний аудит

- Прочитать `docs/audit/` и найти самую свежую папку
- Прочитать `BACKLOG.md` оттуда
- Если нет аудита - сказать пользователю запустить `/audit:full` сначала

### 2. Resolve target finding(s)

В зависимости от аргумента:
- `next`: выбрать первый finding с `status: open` отсортированный по severity и effort
- `<ID>`: найти по точному ID
- `all`: список всех open findings отсортированных
- `--severity=X`: фильтр по severity

### 3. Pre-flight check для каждого finding

- Проверить что `evidence` ссылки валидны (файл существует, строки на месте)
- Если код изменился с момента аудита (предыдущие фиксы поменяли структуру) - предупредить пользователя

### 4. Apply fix

Для каждого finding:

1. **Прочитать `fix_prompt`** из BACKLOG.md
2. **Применить через TDD цикл** (если в проекте подключён skill `tdd` или подобный):
   - Сначала тест который ловит проблему (RED)
   - Реализация фикса (GREEN)
   - Рефакторинг если нужно (REFACTOR)
3. **Если skill `tdd` недоступен** - применить фикс напрямую но обязательно:
   - Запустить тесты до фикса (capture baseline)
   - Применить фикс
   - Запустить тесты после (новые passes, старые не сломались)
4. **Verify через checklist** из finding'а
5. **Update BACKLOG.md** - пометить finding как `status: fixed`, добавить timestamp и commit hash (если был коммит)

### 5. Reporting

После каждого finding в чат:
- ID и краткое описание finding'а
- Что было сделано (файлы изменены, тесты добавлены)
- Verification results (✓/✗ по checklist'у)
- Если verification failed - **остановиться и спросить пользователя** прежде чем продолжать

### 6. Batch protection

Для `all` или `--severity=`:
- Между severity levels (например после всех CRITICAL перед HIGH) - спросить пользователя продолжать ли
- После каждого 5-го finding - короткая summary и подтверждение продолжения
- Если 3 finding'а подряд failed - **остановиться** и предложить `/audit:full` для нового снимка

## Важные принципы

1. **Один finding = один логический фикс**. Не комбинируй несколько finding'ов в один коммит без явного указания пользователя.
2. **Не делай git commit/push автоматически** - пользователь делает это сам после проверки.
3. **Всегда запускай тесты** до и после фикса.
4. **Если finding имеет неполное evidence** или fix_prompt не работает на текущем коде - **не угадывай**, спроси пользователя.
5. **Не помечай finding как fixed без verification** - даже если код изменён.

## Edge cases

- Finding устарел (код изменился, проблема пропала сама): пометить как `status: stale` с пояснением
- Finding не воспроизводится: пометить как `status: cannot-reproduce`, не закрывать как fixed
- Finding требует более глубокого решения чем `fix_prompt` предлагает: пометить как `status: needs-deeper-fix`, добавить заметку, не делать поверхностный фикс

## Output

После завершения работы:
- Сводка: `X fixed, Y skipped, Z deferred`
- Путь к обновлённому BACKLOG.md
- Подсказка следующего шага: либо `/audit:fix next` для продолжения, либо `git commit` для сохранения, либо `/audit:full` для нового снимка
