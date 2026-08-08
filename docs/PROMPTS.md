# High-Signal Codex Task Prompts

These are patterns, not mandatory wording.

## Feature

```text
Implement <user-visible capability>.

Start by tracing the existing flow through <likely context/web modules> and follow established patterns.
Constraints:
- <authorization/tenancy rule>
- <data invariant>
- <UX requirement>
- do not add dependencies unless justified

Add tests at the appropriate levels and run the repository's precommit checks.
If the change is substantial, create/update an ExecPlan first.
```

## Bug

```text
Reproduce and fix <bug>.

Find the root cause rather than patching the rendered symptom.
Add a regression test that demonstrates the failure before the fix.
Preserve existing public behavior outside the bug.
Run focused tests plus relevant broader checks.
```

## Refactor

```text
Refactor <area> to <goal> without changing externally observable behavior.

First characterize current behavior with tests if coverage is weak.
Keep the patch incremental and avoid unrelated cleanup.
Explain any boundary/API changes and update ARCHITECTURE.md if ownership moves.
```

## Ecto migration

```text
Implement the schema/data change for <goal>.

Assess table size, locks and rolling-deploy compatibility.
Prefer expand/contract if old and new code may run concurrently.
Separate large backfills from schema migration when appropriate.
Add/adjust DB constraints and regression tests.
```

## AI/OCR feature

```text
Implement <AI/OCR capability> behind an explicit application boundary.

Requirements:
- provider response is untrusted input
- use structured output where practical
- deterministic validation before persistence/action
- async/idempotent processing if operation is slow or retryable
- persist useful processing status/errors
- avoid sensitive prompt/result logging
- test normalization/validation without live provider calls
```

## Review

```text
Review this change for correctness first, then security/tenancy, data safety,
Phoenix boundary violations, concurrency/idempotency, tests and operational risk.
Report concrete findings with file/line references. Avoid style-only comments unless
style obscures correctness or maintainability.
```
