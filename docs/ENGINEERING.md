# Engineering Rules

## Optimize for maintainability

Prefer boring, explicit Elixir over clever abstractions. A future developer or agent should be able to infer behavior from module names, function contracts, tests and nearby docs.

## Change strategy

1. Understand the existing path end-to-end.
2. Identify the invariant that must remain true.
3. Make the smallest coherent change.
4. Add evidence: tests, logs, metrics or reproducible verification.
5. Update documentation when the source of truth changed.

Avoid opportunistic refactors unless they materially reduce the risk of the requested change.

## Module design

- Keep modules cohesive and named after responsibilities.
- Prefer public functions that describe intent (`publish_course/2`) over generic plumbing (`update_record/2`) when the domain supports it.
- Keep pure transformation logic separate from IO when possible.
- Avoid callback/behaviour abstractions until there are real interchangeable implementations or a testing boundary that justifies them.
- Do not create a GenServer merely to "make something a process". Use processes for state, concurrency, lifecycle or fault-isolation needs.
- Let supervisors own process lifecycle.

## Dependencies

Before adding one:

- check whether the project already solves the problem
- compare dependency cost with a small local implementation
- verify maintenance/compatibility
- understand runtime and transitive impact
- document major architectural dependencies

Do not replace established libraries casually.

### Package guidance

Use `scripts/harness-check.sh guidance` to locate relevant rules before changing how the project calls a package. For example, a LiveView task may need only `deps/phoenix/usage-rules/liveview.md`. Check that the package belongs to this project and matches its lock or path dependency. Old checkouts can remain in `deps/`. For a shared umbrella directory, a custom `deps_path`, `MIX_DEPS_PATH` or linked package, inspect the configured source directly.

Treat package instructions as reference material. Confirm the API against the installed module or the documentation for the locked release. Keep project decisions and local exceptions in project-owned files.

If the project already generates instructions with UsageRules, inspect its configuration and the installed task's supported flags first. Where supported, `mix usage_rules.sync --check` reports drift without rewriting files. Update the source configuration for intentional changes, regenerate through the project workflow and review the diff for lost local instructions.

### Application dependency versions

Stable Hex releases checked on December 30, 2026. Use this snapshot to review packages already in the dependency tree. Keep transitive libraries under their existing owner unless the application uses them directly.

| Capability | Package | Stable release |
| --- | --- | --- |
| HTTP framework | [phoenix](https://hex.pm/packages/phoenix) | 1.8.19 |
| Interactive UI | [phoenix_live_view](https://hex.pm/packages/phoenix_live_view) | 1.2.18 |
| Request parsing and uploads | [plug](https://hex.pm/packages/plug) | 1.21.0 |
| HTTP and WebSocket server | [bandit](https://hex.pm/packages/bandit) | 1.16.0 |
| HTTP transport | [mint](https://hex.pm/packages/mint) | 1.12.2 |
| SQL access | [ecto_sql](https://hex.pm/packages/ecto_sql) | 3.15.0 |
| PostgreSQL driver | [postgrex](https://hex.pm/packages/postgrex) | 0.23.1 |
| SQLite adapter | [ecto_sqlite3](https://hex.pm/packages/ecto_sqlite3) | 0.27.0 |
| Durable jobs | [oban](https://hex.pm/packages/oban) | 2.24.3 |
| YAML parsing | [yaml_elixir](https://hex.pm/packages/yaml_elixir) | 2.14.0 |

Check the project's supported series first. LiveView projects on `~> 1.1.0` can take [1.1.36](https://hex.pm/packages/phoenix_live_view/1.1.36) within that range. Hex retired [Postgrex 0.23.0](https://hex.pm/packages/postgrex/0.23.0) for a security issue. Oban 2.24.3, ecto_sqlite3 0.27.0 and yaml_elixir 2.14.0 each require Elixir `~> 1.17`.

Check the resolved Mint version even when an HTTP client pulls it in transitively. Mint 1.12.2 bounds the size of response content lengths to address [CVE-2026-155482](https://github.com/elixir-mint/mint/security/advisories/GHSA-342q-p7p7-qqcm).

Check the runtime separately from the lockfile. [Elixir 1.20.5](https://github.com/elixir-lang/elixir/releases/tag/v1.20.5) includes security fixes for URI, JSON and Mix. For projects using a registry mirror, verify that it forwards the signing keys and freshness header required by [Hex 2.8.0](https://github.com/hexpm/hex/releases/tag/v2.8.0).

Follow the [dependency refresh workflow](../.agents/skills/elixir-project-harness/SKILL.md#refresh-a-dependency) and the [quality tool guide](STATIC_ANALYSIS.md).

## Configuration

- Compile-time config belongs in compile-time config.
- Runtime secrets/endpoints belong in `runtime.exs` / environment variables.
- Fail clearly on missing required production configuration.
- Development defaults must never accidentally become insecure production defaults.

## Errors

- Use tagged tuples for expected domain failures when appropriate.
- Raise for programmer errors and truly exceptional states, not normal control flow.
- Preserve useful context while avoiding sensitive data in logs.
- Translate low-level errors into stable domain errors at boundaries.

## Concurrency

Use Task/async streams/processes only where concurrency improves latency or isolation and bounded concurrency is understood. Avoid unbounded fan-out against databases or external APIs.

## Idempotency

External callbacks, job retries, import operations, AI processing and payment-like workflows should be designed to tolerate duplicate delivery whenever duplicates are plausible.

## Static analysis

Use Credo and Dialyxir as design feedback, not merely CI hurdles. Credo findings can reveal code smells and unnecessarily complex code; Dialyzer warnings often reveal incorrect assumptions about function contracts and unreachable branches. The detailed policy is in `docs/STATIC_ANALYSIS.md`.
