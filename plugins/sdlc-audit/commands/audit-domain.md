---
description: "Audit business domain logic: bounded contexts, anaemic models, invariant violations, leaking domain logic. Standalone command."
argument-hint: "[--depth=quick|standard|deep] [--scope=path/to/dir]"
---

# /audit:domain - Domain Logic Audit

Аудит бизнес-логики и доменных моделей через призму DDD.

## Что проверяется

1. **Bounded contexts** - чёткие ли границы между доменами или всё перемешано
2. **Anaemic domain model** - объекты-getters/setters без поведения, логика снаружи
3. **Invariant protection** - защищены ли инварианты (например "Order не может иметь отрицательный total")
4. **Logic leakage** - логика бизнес-правил размазана по слоям (presentation, persistence)
5. **Primitive obsession** - использование int/string там где нужны Value Objects (Money, Email, ProjectId)
6. **God entities** - сущности которые делают слишком много
7. **Missing domain events** - изменения важных сущностей не порождают событий
8. **Inconsistent ubiquitous language** - один и тот же концепт называется по-разному в разных местах

## Шаги выполнения

Используй subagent `domain-auditor` который применяет skill `domain-audit`.

### 1. Discovery

- Прочитай project context brief (если есть `docs/specs/_project-context/brief.md` или аналог)
- Прочитай models / entities / domain классы
- Понять основные доменные термины проекта (читай glossary, project context brief, README - терминология специфична для каждого домена)

### 2. Identify bounded contexts

Создай `docs/audit/<TS>/domain/bounded-contexts.md`:

- Какие доменные области видны в коде
- Где границы между ними чёткие, где размытые
- Есть ли shared kernel или integration points

### 3. Analyze each entity/aggregate

Для каждой ключевой сущности:

- Имеет ли она поведение (методы) или только данные?
- Защищены ли инварианты?
- Используются ли value objects там где они нужны?
- Через какие use cases она меняется?

### 4. Logic leakage detection

Найди места где бизнес-логика находится в "не своём" слое:

- Расчёты в views/controllers (должны быть в models/services)
- Бизнес-проверки в serializers (должны быть в domain)
- SQL queries с бизнес-логикой в WHERE (например "WHERE confidence > 0.7 AND status='active'" - это бизнес-правило)

Создай `docs/audit/<TS>/domain/invariant-violations.md`.

### 5. Findings generation

Каждый finding в JSON формате (см. schema), записать в `docs/audit/<TS>/domain/findings.json`.

## Severity rules для domain findings

| Severity | Когда применять |
|----------|-----------------|
| BLOCKER | Critical invariants не защищены (например `Order.total < 0` возможен) |
| CRITICAL | God entities (одна модель делает работу 5 разных). Дублирование бизнес-логики в 3+ местах. |
| HIGH | Anaemic model для core domain. Logic leakage в hot business paths. |
| MEDIUM | Primitive obsession для значимых концептов. Missing domain events. |
| LOW | Inconsistent naming. Minor anaemic patterns в неважных местах. |

## Output

- Сводка в чат
- Путь к деталям: `docs/audit/<TS>/domain/`
