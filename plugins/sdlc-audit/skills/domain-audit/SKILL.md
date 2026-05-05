---
name: domain-audit
description: "Audit business domain logic via DDD lens: bounded contexts, anaemic models, invariant protection, logic leakage, primitive obsession, ubiquitous language consistency. Use during /audit:domain or /audit:full domain phase."
---

# Domain Audit

Аудит бизнес-логики и доменных моделей.

## Принципы

1. **Domain-Driven Design** как фреймворк анализа
2. **Code должен говорить на языке предметной области** - если код использует "user" а бизнес говорит "клиент" - это finding
3. **Инварианты должны быть defendable** - не decorative validators, а structural protection

## Проверки

### D1. Bounded Contexts Identification

Найти доменные области в коде:

- По namespaces / packages (Django apps, Go packages, JS modules)
- По common terminology в каждой области (sales, inventory, billing - разные контексты)
- По связности классов друг с другом

Проверить:
- Чёткие ли границы или контексты smешаны?
- Есть ли явные integration points (anti-corruption layer)?
- Есть ли shared kernel (общие концепты типа Money, UserId)?

Создай `docs/audit/<TS>/domain/bounded-contexts.md`:

```
## Identified contexts
- sales: apps/sales/, apps/projects/, apps/quotations/
- inventory: apps/products/, apps/stock/
- billing: apps/invoices/, apps/payments/

## Shared kernel
- common/value_objects/ (Money, ProjectId, ContactInfo)

## Integration points
- sales ←→ inventory: SalesItem reads Product (cross-context dependency, OK)
- billing ←→ sales: Invoice has SaleId (proper reference)

## Issues
- pricing logic in shipping module (apps/shipping/calculator.py:47-92)
  - shipping не должен знать pricing rules
  - moving to apps/billing/pricing/
```

### D2. Anaemic Domain Models

Определить anaemic model:
- Только getters/setters (или Python @dataclass без методов)
- Бизнес-логика, которая работает с этой моделью, находится в **сервисах** или **views**
- Модель не защищает инварианты (просто container данных)

Не путать с DTOs - DTO **должны** быть anaemic, это их роль. Proper domain models - не должны.

Critical case (BLOCKER): Order class только с полями, и можно сделать `order.total = -100` без проверок.

### D3. Invariant Protection

Для каждой ключевой бизнес-сущности:

1. **Identify invariants** - что должно быть всегда true:
   - `Order.total >= 0`
   - `Project.status` не может перейти из 'completed' обратно в 'active' без особой логики
   - `User.email` уникален per tenant
   - `Money.amount` non-negative для большинства типов денег

2. **Check enforcement**:
   - В коде модели (best - structural protection)
   - В service layer (acceptable but weaker)
   - Только в DB constraints (вообще плохо - DB layer слишком далеко)
   - Не enforced (CRITICAL)

Создай `docs/audit/<TS>/domain/invariant-violations.md`:

```
## Invariant: Project total cannot be negative

Status: NOT enforced

Evidence:
- apps/projects/models.py:45 — `total = models.DecimalField()` без validators
- apps/projects/services.py:120 — `project.total -= refund_amount` без проверки
- apps/projects/views.py:67 — direct setter без validation

Risk: один баг в refund расчёте → отрицательный total → broken reporting
```

### D4. Logic Leakage

Бизнес-правила НЕ должны жить в:

- **Views/Controllers/Routes** - presentation layer
- **Serializers** (Django REST framework) - кроме примитивной валидации формата
- **Templates** - визуализация, не логика
- **SQL queries (WHERE clauses)** - "active users" - бизнес-правило, должно быть в коде через метод/scope

Бизнес-правила ДОЛЖНЫ жить в:
- **Domain models** (методы класса)
- **Domain services** (операции которые не fit в одну entity)
- **Application services / use cases**

Поиск:
- Grep views/controllers на business terms ("if total > threshold", "if status == 'completed' and ...")
- Grep SQL queries на business filters

### D5. Primitive Obsession

Использование примитивов для значимых концептов:

```python
# Bad
def transfer(from_account: int, to_account: int, amount: float):
    ...

# Good
def transfer(from_account: AccountId, to_account: AccountId, amount: Money):
    ...
```

Где особенно важно:
- IDs (any_id: int → UserId, ProjectId)
- Money (float → Money с currency)
- Email/Phone (str → ValidatedEmail)
- Date ranges (two datetimes → DateRange)
- Geo coordinates (tuple → Coordinates)

В Python: typed wrappers, NewType, dataclass с validation.
В TS: branded types, value objects.
В Go: type aliases с methods.

### D6. God Entities

Сущность которая знает слишком много:
- 30+ полей
- 20+ методов
- Знает про множество других контекстов

Часто это сигнал что нужно extract aggregate roots или value objects.

### D7. Missing Domain Events

Изменения значимых сущностей часто должны порождать events:
- `ProjectCompleted` event при переходе в 'completed' статус
- `OrderShipped` event при первой реализации
- `UserBlocked` event при блокировке

Если события **не** порождаются - downstream системы не могут реагировать. Это часто проявляется в monoliths где всё прибито гвоздями direct calls.

В standard mode - проверить наличие event publishing infrastructure (Celery signals, Django signals, Kafka producer и т.д.) и используется ли она для domain events.

### D8. Ubiquitous Language Consistency

Один концепт = одно имя. Найти inconsistencies:

- "user" / "customer" / "client" - это всё про одно или разные роли?
- "order" / "purchase" / "transaction" - разные контексты или legacy naming?
- "project" / "deal" / "opportunity" - в проектных продажах могут быть разные стадии одной сущности

Проверить документ project context brief (если есть) - сверить с кодом.

## Tooling

В основном **manual review** - tools плохо понимают domain.

Полезные:
- `grep` for business terms across layers
- IDE для нахождения usages класса (показывает где модель используется)
- Reading project context briefs/glossaries

## Severity Application

См. severity rules в `audit-domain.md` команды.

## Output

Findings в `docs/audit/<TS>/domain/findings.json`.

Supporting артефакты:
- `bounded-contexts.md`
- `invariant-violations.md`

## Manual review checklist

- [ ] Каждая ключевая сущность имеет identity (не value object - знает кто я)
- [ ] Каждая сущность защищает свои инварианты
- [ ] Бизнес-логика в models/services, не в views
- [ ] Имена сущностей/полей соответствуют ubiquitous language
- [ ] Aggregates имеют чёткий root (одна точка входа для модификаций)
- [ ] Cross-aggregate references через ID, не direct object reference
