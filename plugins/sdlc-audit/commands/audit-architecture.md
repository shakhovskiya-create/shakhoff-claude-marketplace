---
description: "Audit project architecture: C4 inferred from code, ADR coverage, deep modules check, accidental complexity. Standalone command, can run independently of /audit:full."
argument-hint: "[--depth=quick|standard|deep] [--scope=path/to/dir]"
---

# /audit:architecture - Architecture Audit

Глубокий разбор архитектуры проекта.

## Что проверяется

1. **C4 модель inferred from code** - reverse-engineering текущих границ, контекстов, контейнеров и компонентов из реального кода
2. **ADR coverage** - какие архитектурные решения видны в коде, но не задокументированы в ADR
3. **Deep modules vs shallow modules** (Ousterhout) - модули с большим internal сложностью и узким интерфейсом vs наоборот
4. **Accidental complexity** - сложность которая не вызвана задачей
5. **Layering violations** - нарушения слоёв (например presentation layer лезет в БД напрямую)
6. **Cyclic dependencies** между модулями/пакетами
7. **God modules** - модули которые знают слишком много
8. **Inconsistent abstractions** - похожие задачи решаются разными способами в разных местах

## Шаги выполнения

Используй subagent `architecture-auditor` который применяет skill `architecture-audit`.

### 1. Discovery

- Прочитай существующие ADR (если есть) в `docs/architecture/`, `docs/adr/`, или аналогичных папках
- Прочитай существующие диаграммы C4 (если есть)
- Используй `language-detector` чтобы понять структуру проекта

### 2. Static analysis

Для языков проекта:

- **Python**: `pydeps` для dependency graph, `radon` для complexity, ручной анализ `import` statements
- **JS/TS**: `madge` для dependency graph и циклов, `dependency-cruiser` для layering rules
- **Go**: `go list -deps`, ручной анализ через `go/parser` если нужно

В `quick` mode - только структурный анализ через чтение файлов и понимание Claude.
В `standard`/`deep` - использование вышеуказанных tools если они доступны.

### 3. Reverse-engineer C4

Создай `docs/audit/<TS>/architecture/c4-inferred.md`:

- **Context level** - что система делает, кто использует, с чем интегрируется
- **Container level** - какие основные deployment unit'ы (web app, worker, db, queue)
- **Component level** - какие модули внутри каждого контейнера и как они связаны

Используй Mermaid для диаграмм где возможно.

### 4. ADR gap analysis

Создай `docs/audit/<TS>/architecture/adr-gaps.md`:

- Для каждого значимого архитектурного решения видимого в коде - проверь есть ли ADR
- Решения подразумевают: выбор фреймворка, паттерны интеграции, выбор БД, схема auth, организация кода

### 5. Findings generation

Каждый finding должен содержать:
- `severity`: BLOCKER/CRITICAL/HIGH/MEDIUM/LOW
- `phase`: architecture
- `category`: layering|complexity|coupling|cohesion|adr-gap|cycles|...
- `evidence`: конкретные файлы/модули где проблема
- `impact`: что произойдёт если не починить
- `fix_prompt`: готовая инструкция для Claude как починить

Записывай в `docs/audit/<TS>/architecture/findings.json` (для последующего merge в BACKLOG.md).

## Severity rules для архитектурных findings

| Severity | Когда применять |
|----------|-----------------|
| BLOCKER | Cyclic dependencies между core модулями. Layering violations которые делают код непригодным для тестов. |
| CRITICAL | God modules (>1000 строк, >20 dependencies). Бизнес-логика в presentation layer. |
| HIGH | Missing ADR для core decisions (БД, фреймворк, auth). Inconsistent abstractions в hot path. |
| MEDIUM | Accidental complexity где есть простой workaround. Shallow modules с tiny interface |
| LOW | Naming inconsistencies. Stylistic concerns. |

## Output

После завершения:
- Сводка в чат: количество findings по severity + топ-3 наиболее критичных
- Путь к деталям: `docs/audit/<TS>/architecture/`
