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

### Application dependency versions

Stable Hex releases verified on November 28, 2026 for libraries used in recent projects. Use the rows that match the application's manifest. Check the chosen release against the Elixir/OTP versions used locally, in CI and in the release image.

| Capability | Package | Stable release |
| --- | --- | --- |
| HTTP framework | [phoenix](https://hex.pm/packages/phoenix) | 1.8.17 |
| Server-rendered interactive UI | [phoenix_live_view](https://hex.pm/packages/phoenix_live_view) | 1.2.15 |
| HTTP and WebSocket server | [bandit](https://hex.pm/packages/bandit) | 1.15.0 |
| SQL access | [ecto_sql](https://hex.pm/packages/ecto_sql) | 3.14.0 |
| PostgreSQL driver | [postgrex](https://hex.pm/packages/postgrex) | 0.23.0 |
| SQLite adapter | [ecto_sqlite3](https://hex.pm/packages/ecto_sqlite3) | 0.26.0 |
| Durable jobs | [oban](https://hex.pm/packages/oban) | 2.24.2 |

Run `mix hex.outdated` in the consuming project to see what its constraints allow. Inspect any exact pins, overrides and build-time patches before editing requirements. Update the selected packages, review `mix.lock`, then run `mix hex.audit` and the project's quality checks. See the [static analysis guide](STATIC_ANALYSIS.md) for development-only dependencies.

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
