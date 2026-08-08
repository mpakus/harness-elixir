# Quality Bar

## Definition of Done

A change is done when the relevant items are true:

- behavior matches the requested outcome
- architecture follows existing boundaries
- authorization/tenancy implications were considered
- database constraints/migrations are safe
- failure/loading/empty states are handled
- tests cover new or changed behavior
- formatter/compile/tests pass
- `mix credo --strict` passes when Credo is configured
- `mix sobelow --exit` passes when Sobelow is configured
- `mix dialyzer` passes for the project full-quality gate
- configuration and deploy implications are documented
- source-of-truth docs are updated
- no debug code, secrets or accidental data remain

## Review questions

### Correctness

- What invariant does this change rely on?
- What happens on duplicate/retry/concurrent execution?
- Is ordering deterministic where needed?

### Data

- Can the DB enforce this invariant?
- Does the migration lock or rewrite a large table?
- Can old/new app versions coexist during deployment?

### Security

- Is authorization checked server-side?
- Can one tenant/user reference another's resource?
- Is sensitive content logged or sent externally unnecessarily?

### Phoenix

- Is business logic hiding in LiveView/controller/job code?
- Is the context API clear?
- Are there avoidable N+1 queries or oversized socket assigns?

### AI/integrations

- Is external output validated?
- Are timeout/retry/idempotency behaviors clear?
- Can the workflow be diagnosed from persisted state/telemetry?

## Quality score

For large features, optionally score 0-2 in each area:

- correctness
- maintainability
- tests
- security
- data/deploy safety
- observability
- UX/failure states
- documentation

A zero in correctness, security, or data/deploy safety blocks completion.

## Static-analysis gate

The standard harness stack is:

- **Credo** — code smells, readability and maintainability
- **Dialyxir** — Dialyzer integration for type/success-typing problems
- **Sobelow** — Phoenix-specific security findings

See `docs/STATIC_ANALYSIS.md` for dependency declarations, commands and suppression policy. Findings should be fixed or explicitly reviewed; blanket ignore rules are not an acceptable shortcut.
