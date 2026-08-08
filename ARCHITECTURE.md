# Architecture

This document is the top-level system map. Keep it descriptive, not aspirational: it should explain the architecture that exists now.

## Shape

Preferred default for a Phoenix application:

```text
Browser / Mobile / API Client
            |
            v
 Phoenix Router / Endpoint
            |
      +-----+------------------+
      |                        |
 Controllers/API          LiveView/UI
      |                        |
      +-----------+------------+
                  |
                  v
          Domain Contexts
      +-----------+------------+
      |           |            |
   Queries     Commands     Policies
      |           |            |
      +-----------+------------+
                  |
             Ecto / Repo
                  |
              PostgreSQL

External systems are reached through adapters from domain/application boundaries,
not directly from controllers or LiveViews.
```

## Layers and responsibilities

### Web layer

Owns HTTP, params, sessions, LiveView lifecycle, rendering and transport-specific concerns.
It should orchestrate domain calls, not contain business workflows.

### Domain/application layer

Phoenix contexts and focused domain modules own use cases, invariants and workflows.
Public context APIs should read like product actions rather than CRUD plumbing when practical.

### Persistence layer

Ecto schemas, changesets and query functions map domain data to PostgreSQL.
Complex read models may use dedicated query modules instead of bloating schemas or contexts.

### Integration layer

External APIs, storage, AI providers, mail, search services and other remote systems live behind explicit modules/interfaces. Their response shapes should not leak through the domain.

### Async layer

Retryable, slow, rate-limited or externally dependent work should run asynchronously when user-facing latency does not require synchronous completion.

## Domain map

Replace this section with actual contexts after project creation.

| Context | Owns | Depends on | Notes |
|---|---|---|---|
| `TODO` | `TODO` | `TODO` | `TODO` |

## Important flows

Document only high-value flows that future agents need to navigate safely.

### Example: uploaded document -> extracted data

```text
Upload -> validation -> durable storage -> processing record
       -> background extraction -> normalized result -> human review
       -> domain action/export
```

### Example: AI-assisted operation

```text
User action -> domain request -> deterministic validation
            -> AI adapter -> structured result
            -> schema/domain validation -> persist/audit
            -> UI result
```

AI output is untrusted input until validated.

## Capability patterns

### Multi-tenancy

Enable only when `PROJECT.md` says the project is multi-tenant. Tenant resolution should happen once at the application boundary and be carried explicitly through data access and async work. Avoid implicit global tenant state unless the repository deliberately standardizes and tests it.

### Object storage

Store metadata and ownership in PostgreSQL; store large binaries in object storage. Keep storage keys deterministic, scoped and non-secret. Prefer presigned/direct upload patterns when appropriate for large files.

### Back-office/admin

Admin frameworks such as Backpex are presentation/admin tools, not a replacement for domain boundaries. Admin actions should call the same domain APIs and authorization policies as the rest of the application where practical.

### Background jobs

If the project uses Oban or another job system, jobs should be small adapters around idempotent domain operations. Persist enough state to retry safely.

## Architecture changes

A change belongs in an ADR under `docs/decisions/` when it introduces or replaces a major dependency, storage model, tenancy model, integration boundary, authentication scheme or cross-cutting architectural convention.
