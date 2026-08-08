# Elixir + Phoenix Codex Harness

Reusable repository harness for agent-assisted Elixir/Phoenix development.

It is intentionally product-agnostic, but optimized for the kinds of systems that recur in modern Phoenix projects:

- SaaS and multi-tenant applications
- AI/OCR and document-processing workflows
- marketplace/catalog products
- content/course platforms
- event and directory sites
- admin/back-office interfaces
- APIs, background jobs, object storage and third-party integrations

The harness follows the "map, not encyclopedia" approach: `AGENTS.md` stays short and points agents to focused source-of-truth documents under `docs/`.

## Install in a new project

Copy the harness into the repository root:

```bash
cp -R path/to/elixir-phoenix-codex-harness/. path/to/new-project/
chmod +x scripts/harness-*.sh
```

Then:

1. Fill in `PROJECT.md`.
2. Adjust `ARCHITECTURE.md` after the initial project scaffold exists.
3. Delete sections from docs that are permanently irrelevant to the product.
4. Run `scripts/harness-check.sh`.
5. Commit the harness with the project so repository knowledge evolves with the code.

## Important principle

Do not turn `AGENTS.md` into a giant manual. Put durable detail in the focused docs and link to it from `AGENTS.md`.

## Files

- `AGENTS.md` — agent entry point and non-negotiable workflow
- `AGENTS.override.md.example` — optional local override template
- `PROJECT.md` — product-specific facts and constraints
- `ARCHITECTURE.md` — top-level technical map
- `docs/ENGINEERING.md` — general engineering rules
- `docs/PHOENIX.md` — contexts, controllers, LiveView and boundaries
- `docs/DATABASE.md` — Ecto/PostgreSQL rules
- `docs/FRONTEND.md` — HEEx, LiveView, Tailwind and JS guidance
- `docs/AI.md` — AI/OCR architecture and reliability rules
- `docs/SECURITY.md` — auth, tenancy, secrets, uploads, privacy
- `docs/STATIC_ANALYSIS.md` — Credo, Dialyxir and Sobelow setup/CI policy
- `docs/TESTING.md` — testing pyramid and required evidence
- `docs/OPERATIONS.md` — jobs, storage, telemetry, deploy/runtime rules
- `docs/QUALITY.md` — Definition of Done and quality scoring
- `docs/PLANS.md` — when and how to use ExecPlans
- `docs/PROMPTS.md` — high-signal task prompt patterns
- `docs/exec-plans/TEMPLATE.md` — long-task execution plan template
- `docs/decisions/TEMPLATE.md` — lightweight ADR template
- `docs/product-specs/TEMPLATE.md` — feature/product spec template
- `scripts/harness-check.sh` — repository/harness checks
- `scripts/harness-new-plan.sh` — create timestamped ExecPlan

## Standard quality tooling

For new Phoenix projects, the harness recommends these development dependencies as the default static-analysis baseline:

```elixir
{:credo, "~> 1.7", only: [:dev, :test], runtime: false}
{:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false}
{:sobelow, "~> 0.14", only: [:dev, :test], runtime: false, warn_if_outdated: true}
```

See `docs/STATIC_ANALYSIS.md` for setup, quality aliases and CI behavior.

## Optional tooling

Other application dependencies are not forced by the harness. It knows how to work with common Phoenix choices if they are already selected by the project, including Oban, Backpex, S3-compatible storage, OpenAPI tooling, telemetry/observability libraries and AI providers.

Agents must inspect `mix.exs`, config and existing code before assuming an application dependency is available.
