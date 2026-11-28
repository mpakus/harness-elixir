# Refresh dependency guidance and package the Elixir harness skill

- Started November 28, 2026
- Status completed November 28, 2026

## Objective

Update the versioned examples in the template and give consuming projects a discoverable skill grounded in recent Elixir implementations. The harness ships guidance and shell checks. Applications own their dependency manifests and locks.

## Work

- [x] Inventory template files, quality scripts and recent Elixir project manifests.
- [x] Check the public Hex registry for stable releases.
- [x] Verify tool compatibility and select transferable practices against the owning code or tests.
- [x] Publish dependency guidance and skill with installation instructions.
- [x] Exercise the installed harness in a temporary project and record validation.

## Decisions

Read adjacent projects as evidence. Keep their code, local configuration and lockfiles outside this change. Preserve project-specific runtime floors and exact pins where a patch depends on upstream internals.

## Project evidence

| Local project | Source inspected | Application to the harness |
| --- | --- | --- |
| BOSS (cuckoding.com) | `mix.exs`, `test/boss/checkpoint_recovery_persistence_test.exs` | SQLite-backed acceptance test restarts the repo and replays the command. Check request identity and durable state across restart. |
| ExCable | `mix/compile_bandit_batch.exs`, `test/rails_test.exs`, `docs/benchmarks/current/README.md` | Bandit has an exact pin tied to a compiled patch. Exercise the protocol client after upgrades and match delivered throughput when comparing latency. |
| Echo Beyond | `lib/echo_beyond/providers.ex`, `test/clean_seed_test.exs` | The in-progress scaffold exercises repeatable seeds, manual jobs and a recording provider. Check provider call counts alongside durable results. |
| SafetyHub | `test/safety_hub/safety_test.exs` | The same public context is exercised under two independent organization scopes, including reads and writes using a foreign record. |
| Papereg | `docs/architecture/tenancy.md`, `lib/papereg/tenancy/migrations_runner.ex` | Public and tenant schemas have different owners and migration paths. Include new and existing tenant schemas in migration acceptance. |
| Texas Heavy | `mix.exs`, `test/texas_heavy/parsers/emos_test.exs` | Parser fixtures cover populated and empty schedules. The live upstream test is separately tagged. Preserve that distinction in validation reports. |

## Implementation and verification

- Consolidated the three quality requirements in the static analysis guide. Recorded dated versions for seven optional application libraries in the engineering guide.
- Installed the repository-local skill and exercised the README copy command against an existing Mix fixture. Verified its README survived, the skill was present and project-specific plans were excluded.
- Reproduced the checker selecting the outer Git root in a nested installation. The shell regression now exercises the Mix directory, a missing skill, and filename-only reporting of a synthetic secret.
- The skill validator, Bash syntax checks, `bash tests/harness-check.sh`, template-only `scripts/harness-check.sh full` and `git diff --check` passed.
- On Elixir 1.20.3 / OTP 28.5, resolved the Phoenix/PostgreSQL example and compiled its dependencies. The installed full check passed formatter, warning-as-error compilation, three ExUnit cases, strict Credo, Sobelow and Dialyzer. Hex reported no advisories or retired packages for this lock.
- The separate SQLite variant resolved with ecto_sqlite3 0.26.0. Validation covered dependency resolution only for this variant.
- Consuming projects own runtime pins, lockfiles, release procedures and database migrations. This template refresh requires no migration or deployment.
- Ran the documented `mix quality.full` alias in the test environment with the fixture router configured explicitly. All three cases passed, Sobelow completed without a router warning and Dialyzer reported zero errors.
