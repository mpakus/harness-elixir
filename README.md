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

From the harness checkout, copy the template into the target repository. This command preserves existing project files and includes the repository-local Codex skill.

```bash
project=/absolute/path/to/new-project
rsync -aR --ignore-existing --exclude='exec-plans/active/*.md' --exclude='exec-plans/completed/*.md' \
  AGENTS.md AGENTS.override.md.example PROJECT.md ARCHITECTURE.md \
  docs scripts/harness-check.sh scripts/harness-new-plan.sh .agents/skills/elixir-project-harness "$project/"
```

Then:

1. Merge any relevant harness instructions into existing project docs, then fill in `PROJECT.md`.
2. Adjust `ARCHITECTURE.md` after the initial project scaffold exists.
3. Delete sections from docs that are permanently irrelevant to the product.
4. From the target project, run `scripts/harness-check.sh`.
5. Commit the harness with the project so repository knowledge evolves with the code.

## Important principle

Do not turn `AGENTS.md` into a giant manual. Put durable detail in the focused docs and link to it from `AGENTS.md`.

## Using the skill

Open the target repository in Codex and ask, for example, “Use `$elixir-project-harness` to review the lockfile, trace transitive advisories and identify compatible fixes.” The [skill](.agents/skills/elixir-project-harness/SKILL.md) also covers tenant isolation, LiveView access, file uploads, retryable jobs, realtime delivery and release images. Its workflow applies to plain Mix services as well as Phoenix apps.

For a Phoenix change, try “Use `$elixir-project-harness` to verify that a user who loses write access while connected can still read updates but can no longer publish.” The [Phoenix application review](docs/exec-plans/completed/2026-12-30-phoenix-applications.md) links the five products behind the [regression checks](docs/TESTING.md#phoenix-regression-checks) and [readiness guidance](docs/OPERATIONS.md#health).

For an existing installation, review and merge updates to the packaged files. The copy command skips files that already exist.

## Find guidance for installed packages

Run `scripts/harness-check.sh guidance` beside the root Mix project or select a nested project from the harness root.

```bash
scripts/harness-check.sh guidance --mix-root elixir
```

This read-only command lists shell-escaped paths relative to the selected Mix project. It looks under the local `deps/` directory for package rules, topic guides and bundled skills. It skips symlinks, prints no file contents and runs no Mix tasks or quality checks. An empty list can mean dependencies have yet to be fetched or live elsewhere.

When a local `mix.lock` exists, the command reports unmatched package names on stderr while preserving the path list on stdout. This is a text check for conventional lock keys. Shared locks, custom paths and leftover checkouts need [manual source verification](docs/ENGINEERING.md#package-guidance).

The [agent skills review](docs/exec-plans/completed/2026-12-30-agent-skills.md) records the five projects behind this workflow.

## Checking nested Mix projects

You can install the harness beside `mix.exs` or keep one copy at the repository root. For example, if the application lives in `elixir/`, run the following from the repository root.

```bash
scripts/harness-check.sh full --mix-root elixir
```

The three check modes validate the harness files and scan for secrets from the installation directory. They run Mix in the selected directory, which must be inside that tree and contain `mix.exs`. Repeat for each affected project. Without a directory argument, the checker uses the installation directory and performs only harness checks if it contains no `mix.exs`.

Use `structure` for a template check, `quality` for formatting, compilation, tests and configured Credo and Sobelow checks, and `full` to include configured Dialyzer checks. Both code-check modes fail when a Mix project is selected and Mix cannot start. See the [testing guide](docs/TESTING.md#matching-project-ci) for project-specific checks.

The [GitHub project review](docs/exec-plans/completed/2026-12-30-github-project-review.md) records the five repositories and CI practices behind this workflow.

For existing applications, see the [five-project trial](docs/exec-plans/completed/2026-12-30-five-projects.md) and [test setup guide](docs/TESTING.md#testing-an-existing-installation). Both modes stop on formatting, compilation or test failure. After tests pass, `full` runs all configured analyzers, reports each failure and returns the first failing status. `quality` stops at the first failure. A possible secret match or an incomplete scan also fails the check. Review flagged files locally and keep sensitive values out of logs.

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

The template recommends Credo, Dialyxir and Sobelow. Copy the current Mix requirements and quality aliases from the [static analysis guide](docs/STATIC_ANALYSIS.md). For application libraries and database adapters, see the [dependency reference](docs/ENGINEERING.md#application-dependency-versions).

## Optional tooling

Other application dependencies are not forced by the harness. It knows how to work with common Phoenix choices if they are already selected by the project, including Oban, Backpex, S3-compatible storage, OpenAPI tooling, telemetry/observability libraries and AI providers.

Agents must inspect `mix.exs`, config and existing code before assuming an application dependency is available.
