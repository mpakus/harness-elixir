# Testing Rules

Tests are executable evidence of behavior, not a coverage-number exercise.

## Preferred levels

### Pure/domain unit tests

Use for deterministic transformations, policies, parsers, normalization and business rules.

### DataCase/context tests

Use for persistence behavior, constraints, context APIs, tenancy and transactional workflows.

### ConnCase/API tests

Use for routing, authentication, authorization, request/response contracts and integration boundaries.

### LiveView tests

Use for important interactive flows and regressions in server-driven UI behavior.

### Job/integration adapter tests

Test job idempotency, retry-sensitive behavior and adapter contract translation. Stub/mock at explicit external boundaries, not deep inside domain code.

## Regression rule

A bug fix should normally include a test that fails before the fix and passes after it.

## What to test first

Prioritize:

- domain invariants
- authorization
- tenant isolation
- destructive actions
- payment/subscription state if present
- import/OCR normalization
- AI structured-output validation
- webhook duplicate handling
- background-job idempotency
- pagination/order correctness

## Fixtures/factories

Follow the repository's existing pattern. Do not add a factory library solely for a few tests. Keep fixtures minimal and express only data relevant to the behavior under test.

## External services

Tests should not depend on live third-party services by default. Keep adapters mockable/fakeable at deliberate boundaries and include contract/integration verification separately where needed.

## Validation commands

Prefer repository-defined aliases. Baseline:

```bash
mix format --check-formatted
mix compile --warnings-as-errors
mix test
```

Run focused tests during iteration, then the relevant broader suite before finishing.
