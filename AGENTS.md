# AGENTS.md

This repository is developed with AI coding agents. Treat repository documentation as part of the product and keep it synchronized with code.

## Start here

Before changing code:

1. Read `PROJECT.md` for product-specific facts.
2. Read `ARCHITECTURE.md` for the system map.
3. Read only the focused docs relevant to the task:
   - `docs/ENGINEERING.md`
   - `docs/PHOENIX.md`
   - `docs/DATABASE.md`
   - `docs/FRONTEND.md`
   - `docs/AI.md`
   - `docs/SECURITY.md`
   - `docs/STATIC_ANALYSIS.md`
   - `docs/TESTING.md`
   - `docs/OPERATIONS.md`
4. Inspect nearby code before inventing a new pattern.
5. For substantial work, create or update an ExecPlan under `docs/exec-plans/active/`.

For CI checks across Mix projects, dependency reviews and acceptance checks involving tenancy, LiveView access, uploads, provider jobs, realtime delivery or release images, use the [Elixir project harness skill](.agents/skills/elixir-project-harness/SKILL.md).

## Core rules

- Preserve existing architecture unless the task explicitly changes it.
- Prefer the smallest coherent change that solves the real problem.
- Keep domain logic out of controllers, LiveViews, components, jobs and external-adapter modules.
- Use Phoenix contexts as public domain boundaries; do not create contexts mechanically for every schema.
- Keep external IO behind explicit boundaries.
- Never assume optional libraries are installed. Check `mix.exs` first.
- Never add a dependency when a small amount of clear local code is sufficient.
- Never commit secrets, credentials, tokens, production data or private customer content.
- Do not silently weaken authorization, tenant isolation, validation, auditability or error handling.
- Database migrations must be deploy-safe for the project's deployment model.
- New behavior requires tests at the narrowest useful level.
- Fix warnings introduced by the change.
- Treat Credo, Dialyxir and Sobelow as the standard static-analysis stack when configured. Do not silence findings merely to make checks pass.
- Update source-of-truth docs when architecture, behavior, setup or operational assumptions change.

## Phoenix defaults

Unless the repository clearly establishes another convention:

- thin controllers and LiveViews
- domain behavior in contexts/domain modules
- Ecto changesets for validation and persistence rules
- explicit query modules/functions for non-trivial reads
- LiveView for server-driven interactive UI
- small function components for reusable presentation
- PubSub for in-app realtime coordination
- background jobs for slow/retryable external work
- runtime configuration via `runtime.exs` and environment variables

## Before finishing

Run the strongest checks available in this repository. Prefer an existing `mix precommit` alias when present. Otherwise, as applicable:

```bash
mix format --check-formatted
mix compile --warnings-as-errors
mix test
mix credo --strict
mix sobelow --exit
```

Run `mix dialyzer` as part of the full quality gate, especially for substantial domain/API/database changes. See `docs/STATIC_ANALYSIS.md`.

Report:

- what changed
- important design decisions
- migrations/config/deploy implications
- exact validation performed
- anything not validated and why

## Plans

Use `docs/PLANS.md` for planning rules. Plans are living artifacts: record progress, decisions, discoveries and verification, not just an initial checklist.
