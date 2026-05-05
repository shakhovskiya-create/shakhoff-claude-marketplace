---
name: ddd-modeling
description: Apply Domain-Driven Design to identify bounded contexts, aggregates, entities, value objects, and the ubiquitous language. Use this skill during architecture phase when the domain has multiple subdomains, complex business rules, or non-trivial invariants. Triggers on mentions of DDD, bounded contexts, aggregates, entities, ubiquitous language, or domain modeling. Outputs a glossary and context map.
---

# DDD Modeling Skill

## When to Trigger

During architecture phase, especially when:
- The domain has multiple subdomains (sales, inventory, billing, shipping)
- Business rules are non-trivial (pricing logic, eligibility, workflows)
- Multiple teams (or future teams) will work on different parts
- The user mentions DDD, bounded contexts, or aggregates explicitly

Skip this skill for trivial CRUD apps with a single subdomain.

## Core Concepts (cheat sheet)

- **Domain:** the problem space.
- **Subdomain:** a logical part of the domain (e.g., billing within e-commerce).
- **Bounded Context:** a explicit boundary within which a domain model applies. Same word can mean different things in different contexts (Order in Sales vs Order in Shipping).
- **Ubiquitous Language:** a glossary of terms agreed between users and developers, used everywhere (code, docs, conversations).
- **Aggregate:** a cluster of domain objects treated as a single unit for data changes. Has a root entity. Enforces invariants at its boundary.
- **Entity:** has identity (ID), can change over time.
- **Value Object:** identified by its attributes, immutable. (Money, Address, DateRange).
- **Domain Event:** something that happened in the domain that other parts care about (OrderPlaced, PaymentFailed).
- **Repository:** abstraction for persisting/loading aggregates.
- **Domain Service:** logic that doesn't naturally fit on an entity (transferring money between accounts).
- **Application Service:** orchestrates domain operations, handles transactions, no business logic itself.
- **Anti-Corruption Layer (ACL):** translation layer between bounded contexts to prevent foreign concepts leaking in.

## Workflow

### Step 1: Identify subdomains

From the brief and PRD, list subdomains. Classify each:
- **Core:** strategic, differentiates from competitors (build with care)
- **Supporting:** necessary but not differentiating (build adequately)
- **Generic:** off-the-shelf is fine (auth, billing, comments)

### Step 2: Identify bounded contexts

Each subdomain typically maps to one bounded context, but not always. Sometimes a subdomain has multiple contexts (e.g., Sales subdomain might have a separate Quote context and Order context).

Output a context map. Include relationships between contexts:
- **Partnership:** two contexts collaborate, fail together
- **Customer-Supplier:** upstream provides, downstream depends
- **Conformist:** downstream accepts upstream model as-is
- **Anti-Corruption Layer:** downstream translates upstream model
- **Open Host Service / Published Language:** upstream provides standard interface
- **Shared Kernel:** small shared model between two contexts
- **Separate Ways:** no integration, intentionally

### Step 3: Build the ubiquitous language glossary

Write `docs/specs/<feature>/glossary.md`:

```markdown
# <Feature> - Ubiquitous Language

This glossary is the source of truth for domain terms. All code, comments, docs, and conversations use these terms exactly.

## Bounded Context: Sales

### Order
A customer's intent to purchase a set of products at agreed prices. Has a lifecycle: Draft → Submitted → Confirmed → Fulfilled | Cancelled.

**NOT to be confused with:** Order in Shipping context, which represents a packed shipment.

### Order Line
A single product+quantity within an Order.

### Customer
... (define every domain term)

## Bounded Context: Shipping

### Shipment
A physical package with one or more Order Lines from one or more Sales Orders.

...
```

### Step 4: Identify aggregates per context

For each bounded context, identify aggregates. Rules of thumb:
- Each aggregate has ONE root entity
- Other entities/value objects in the aggregate are accessed only through the root
- Invariants of the aggregate are enforced atomically (one transaction)
- Aggregates reference other aggregates by ID only, never by direct object reference
- Smaller aggregates are usually better (fewer concurrency issues)

For each aggregate, document:

```markdown
### Aggregate: Order

**Root entity:** Order
**Members:**
- OrderLine (entity, identified by line number within order)
- ShippingAddress (value object)
- BillingAddress (value object)

**Invariants enforced at boundary:**
1. Total amount equals sum of line amounts
2. Submitted orders cannot have zero lines
3. Cancelled orders cannot transition to any other state

**Domain events emitted:**
- OrderSubmitted(orderId, customerId, totalAmount, timestamp)
- OrderCancelled(orderId, reason, timestamp)
- OrderConfirmed(orderId, timestamp)

**Repository:** OrderRepository (load by ID, save full aggregate)
```

### Step 5: Identify domain services

Logic that doesn't fit on an aggregate. Common examples:
- TransferMoneyService (touches two Account aggregates)
- PricingService (uses Customer, Product, PromotionCode)
- AvailabilityService (checks Inventory and OrderQueue)

### Step 6: Map domain events to integration

For each domain event, decide:
- Internal-only (other code in same context reacts)
- Integration event (other bounded contexts subscribe)
- External event (third parties subscribe)

Document the event schema:

```markdown
### OrderSubmitted

**Type:** Integration event
**Schema (v1):**
```json
{
  "eventId": "uuid",
  "occurredAt": "ISO-8601",
  "orderId": "uuid",
  "customerId": "uuid",
  "totalAmount": { "amount": "decimal", "currency": "ISO-4217" },
  "lines": [ { "productId": "uuid", "quantity": "int", "unitPrice": {...} } ]
}
```

**Subscribers:**
- Shipping context (creates a Shipment)
- Billing context (creates an Invoice)
- Analytics context (logs for reporting)

**Versioning:** when changes are needed, emit OrderSubmitted-v2 alongside v1 for at least 30 days.
```

### Step 7: Hand off

Output:
- Glossary at `docs/specs/<feature>/glossary.md`
- Context map at `docs/architecture/<feature>/context-map.md`
- Aggregate descriptions at `docs/architecture/<feature>/aggregates.md`

The architecture skill will pick these up.

## Anti-patterns to flag

- **God aggregate:** an aggregate that holds everything (Customer with all their Orders, Addresses, Payments). Split it.
- **Anemic domain model:** entities are just data bags, all logic in services. Push logic into entities.
- **Leaking implementation:** "OrderRow" or "OrderDTO" in domain language. Domain talks domain.
- **Shared database:** two bounded contexts sharing tables. Use ACL or events.

## Recommendations

After modeling, surface:
- Which bounded contexts are most likely to need teams of their own later
- Which aggregates have invariants that will be hard to enforce
- Where the ubiquitous language is still ambiguous (flag for user)
