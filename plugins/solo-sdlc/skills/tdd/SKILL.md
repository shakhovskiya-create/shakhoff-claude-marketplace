---
name: tdd
description: Apply test-driven development with strict red-green-refactor cycles. Use this skill during implementation phase for any logic that has correctness requirements (business rules, calculations, state transitions, data transformations, parsers). Triggers when user asks for implementation, "write the code", or whenever a feature involves non-trivial logic. Enforces: write failing test first, watch it fail, write minimum code to pass, refactor.
---

# TDD Skill

## Core Loop (Red-Green-Refactor)

1. **Red:** Write a test that describes the next small piece of behavior. Run it. WATCH IT FAIL.
2. **Green:** Write the minimum code to make the test pass. Run it. WATCH IT PASS.
3. **Refactor:** Improve the code (and the test) without changing behavior. Run tests. THEY STILL PASS.

The "watch it fail" and "watch it pass" steps are non-optional. They prevent false confidence (test that's broken and always passes, code that doesn't exist yet but test mysteriously passes).

## When to Trigger

- User says "implement", "write the code", "build the feature"
- The work involves business rules, calculations, state transitions
- The work has acceptance criteria (translate them to tests)

**Skip TDD for:**
- Throwaway prototypes / spikes (mark them as such)
- Pure UI tweaks
- Configuration / infrastructure code with no logic

## Workflow

### Step 1: Read the user story or PRD acceptance criteria

The acceptance criteria become the test cases. Each criterion = one or more tests.

Example acceptance criterion:
> Given a customer with VIP status, when they place an order over $100, then they get free shipping.

Becomes test cases:
- VIP customer + $100 order → free shipping
- VIP customer + $99.99 order → standard shipping
- VIP customer + $200 order → free shipping
- Non-VIP customer + $200 order → standard shipping
- VIP customer + $0 order (edge case) → standard shipping (or error?)

Whatever the language and framework. Examples below.

### Step 2: Write the FIRST failing test

Pick the simplest case. Often the "happy path" minus all complications.

#### Go example
```go
// shipping_test.go
package shipping

import "testing"

func TestVIPCustomerOver100GetsFreeShipping(t *testing.T) {
    customer := Customer{Status: "VIP"}
    order := Order{Total: 100.00}
    
    cost := CalculateShippingCost(customer, order)
    
    if cost != 0.0 {
        t.Errorf("expected 0.0 (free), got %f", cost)
    }
}
```

Run `go test ./...`. Compile error or test fail. **GOOD.**

#### Python example
```python
# test_shipping.py
import pytest
from shipping import calculate_shipping_cost, Customer, Order

def test_vip_customer_over_100_gets_free_shipping():
    customer = Customer(status="VIP")
    order = Order(total=100.00)
    
    cost = calculate_shipping_cost(customer, order)
    
    assert cost == 0.0
```

Run `pytest`. ImportError or test fail. **GOOD.**

#### TypeScript example
```typescript
// shipping.test.ts
import { describe, it, expect } from 'vitest';
import { calculateShippingCost } from './shipping';

describe('calculateShippingCost', () => {
  it('VIP customer with order over $100 gets free shipping', () => {
    const customer = { status: 'VIP' };
    const order = { total: 100.00 };
    
    expect(calculateShippingCost(customer, order)).toBe(0);
  });
});
```

### Step 3: Watch the test fail

Run the test runner. Confirm it fails for the right reason (function doesn't exist, returns wrong value, etc.). If it passes mysteriously, the test is broken.

### Step 4: Write minimum code to pass

The simplest implementation that makes the test pass. Even hardcoding is OK at this stage:

```go
func CalculateShippingCost(customer Customer, order Order) float64 {
    return 0.0  // makes the one test pass
}
```

Run tests. Confirm they pass.

### Step 5: Add the next test

Pick the next case that breaks the simple implementation.

```go
func TestNonVIPCustomerOver100GetsStandardShipping(t *testing.T) {
    customer := Customer{Status: "regular"}
    order := Order{Total: 100.00}
    
    cost := CalculateShippingCost(customer, order)
    
    if cost <= 0.0 {
        t.Errorf("expected positive cost for non-VIP, got %f", cost)
    }
}
```

Run tests. New test fails (returns 0). 

### Step 6: Make it pass with minimal change

```go
func CalculateShippingCost(customer Customer, order Order) float64 {
    if customer.Status == "VIP" {
        return 0.0
    }
    return 5.99  // standard shipping
}
```

Run tests. Both pass.

### Step 7: Continue until all acceptance criteria are tests, all tests pass

After each green, REFACTOR if needed. Don't refactor when red. Don't add features when green - only refactor.

### Step 8: Add edge case tests

The acceptance criteria don't cover everything. Add tests for:
- Boundary values (exactly $100, $0, very large)
- Null / nil / undefined inputs
- Concurrent access if relevant
- Error paths (DB unavailable, downstream service down)

### Step 9: Run coverage

```bash
# Go
go test -cover ./...

# Python
pytest --cov=. --cov-report=term-missing

# TypeScript
npm test -- --coverage
```

Target: 90%+ on changed business logic. 70%+ overall is fine. Don't chase 100% on glue code.

### Step 10: Hand off

Tests are written, code is written, all green, coverage measured. Move to verification (`verify` skill).

## Test Categories (use the right kind)

- **Unit tests:** isolated function/class. Fast (<10ms each). No I/O. Most of your tests.
- **Integration tests:** real DB / real network / real filesystem. Slower (100ms-1s). Test boundaries.
- **Contract tests:** verify your API matches the consumer's expectation. Run on CI.
- **E2E tests:** full user journey through the running app. Slowest (5-30s). Few of these.
- **Property tests:** generative tests (Hypothesis, fast-check, gopter). Great for finding edge cases.
- **Snapshot tests:** for stable structured output. Easy to abuse - keep them small.

## Anti-patterns to flag

- **Testing the implementation, not the behavior.** Test that "user is created" by checking the returned ID, not by mocking and asserting `db.Insert` was called.
- **Mocking everything.** If you mock the thing you're testing, the test proves nothing.
- **Tests that take 60+ seconds to run.** Slow tests get skipped. Fast tests get run.
- **Test interdependence.** Each test sets up its own state. No "must run after test X".
- **Testing the framework.** Don't test that Django's ORM saves a row. Test your business rule.

## Recommendations

After implementation, output:
- Tests that look fragile (will break on refactor that doesn't change behavior)
- Coverage gaps in business-critical paths
- Properties that should become property tests
- Slow tests that should be moved to integration suite
- Test data factories that would simplify future tests
