# Database and Ecto Rules

PostgreSQL is the system of record unless `PROJECT.md` explicitly states otherwise.

## Schemas

- Model database constraints in migrations and mirror user-facing validation in changesets where useful.
- Use database uniqueness/foreign-key/check constraints for invariants that must survive concurrency.
- Do not rely only on application validation for integrity.
- Respect the project's established primary-key strategy.

## Changesets

Separate changesets when different workflows have materially different rules, for example:

```elixir
registration_changeset/2
admin_changeset/2
publish_changeset/2
```

Avoid a single mega-changeset full of caller-dependent flags.

## Queries

- Always make ordering explicit when result order matters.
- Pagination must have deterministic ordering, preferably with a unique tie-breaker.
- Avoid N+1 queries; preload intentionally.
- Select only required fields for large reporting/read-model queries.
- Keep non-trivial reusable reads in named query functions/modules.
- Use `Ecto.Multi` for multi-step database transactions when it improves clarity and atomicity.

## Migrations

Production migrations must be deploy-safe.

Before writing a migration, consider:

- table size
- lock behavior
- concurrent traffic
- old and new application versions running during rolling deployment
- whether data backfill should be separate from schema change

Prefer expand/contract for risky schema changes:

1. add compatible structure
2. deploy code supporting both states
3. backfill
4. switch reads/writes
5. remove old structure later

Do not mix a huge data rewrite into a schema migration without a deliberate reason.

## Multi-tenancy

Only apply this section when enabled in `PROJECT.md`.

Tenant safety must cover:

- queries and joins
- uniqueness rules
- job arguments
- caches
- uploads/storage keys
- PubSub topics
- external integration credentials
- search indexes
- reporting/export paths

A test suite should include at least one cross-tenant isolation regression test for critical resources.

## JSONB / flexible data

Use JSONB for genuinely variable or external payloads, not to avoid modeling stable domain structure. Validate expected structure before business logic depends on it.

## Reporting

For heavy reports, separate write models from optimized read queries. Consider database views/materialized views only when their refresh/ownership/deploy behavior is documented.
