# Static Analysis, Code Smells and Security

Every Phoenix project using this harness should include a small static-analysis toolchain. These tools complement tests; they do not replace them.

## Required development dependencies

Add these dependencies to `mix.exs` unless the project has a documented reason not to:

```elixir
defp deps do
  [
    # ...application dependencies...
    {:credo, "~> 1.7.19", only: [:dev, :test], runtime: false},
    {:dialyxir, "~> 1.4.9", only: [:dev, :test], runtime: false},
    {:sobelow, "~> 0.20.0", only: [:dev, :test], runtime: false, warn_if_outdated: true}
  ]
end
```

Then run:

```bash
mix deps.get
```

These ranges start at the stable releases verified on December 22, 2026 and accept later patches in the same minor series. For an existing application, update only the selected tools. Moving from `~> 0.19.0` to Sobelow 0.20 requires a requirement change before `mix deps.update sobelow`. Review the resulting lockfile and scanner settings. [Credo releases](https://hex.pm/packages/credo/versions) · [Dialyxir releases](https://hex.pm/packages/dialyxir/versions) · [Sobelow releases](https://hex.pm/packages/sobelow/versions)

## Credo — code smells and maintainability

Credo is the default code-quality analyzer.

Run during normal development and before finishing a task:

```bash
mix credo --strict
```

Agent rules:

- Treat new Credo warnings as defects introduced by the change unless there is a strong reason not to.
- Prefer fixing the underlying design/readability problem over disabling a check.
- Do not add broad `.credo.exs` exclusions merely to make CI green.
- A suppression must be narrow and should have an explanatory comment/config rationale when the reason is not obvious.
- Do not mechanically rewrite code into a worse domain model just to satisfy a style suggestion; document the exception instead.

For an existing codebase with many historical findings, establish a baseline and prevent new findings rather than performing an unrelated large cleanup.

## Dialyxir — type and success-typing analysis

Dialyxir runs Dialyzer and is the default deeper static-analysis pass.

Run:

```bash
mix dialyzer
```

The first run can be substantially slower because PLTs may need to be built. Cache PLTs in CI when practical.

Agent rules:

- Investigate Dialyzer warnings instead of adding ignore entries immediately.
- Add `@spec` where it clarifies a meaningful public/internal contract; do not add noisy specs mechanically to every private helper.
- Keep ignore files small and documented.
- Never use `--ignore-exit-status` in a blocking CI quality gate.
- When a warning reveals impossible branches, mismatched return contracts or bad assumptions, fix the implementation rather than only changing the spec.

## Sobelow — Phoenix security analysis

Sobelow is the default Phoenix-focused security scanner.

Run:

```bash
mix sobelow --exit
```

For Sobelow 0.20, use `mix sobelow --exit --strict --summary` to check coverage as well as findings. A partial scan exits with status 2 under `--strict`. Investigate unreadable inputs, parse errors and analysis limits before reporting a clean scan. Include `--include-mix-tasks` when reviewing code in `lib/mix/tasks/`. [Sobelow 0.20 documentation](https://hexdocs.pm/sobelow/0.20.0/readme.html)

If Sobelow reports that it cannot find a Phoenix router, pass the router's path with `--router` or set `router:` in the project's `.sobelow-conf`. Verify the warning clears on the next run.

For additional context while investigating findings:

```bash
mix sobelow --verbose
```

Agent rules:

- Treat High-confidence/high-severity findings as blocking until reviewed.
- Review all findings touching SQL, XSS/raw HTML, redirects, file traversal, command execution, CSRF, secrets, headers and unsafe deserialization.
- Do not globally ignore a Sobelow category to hide one false positive.
- Any skip/ignore must be as narrow as possible and have a documented reason.
- A scanner finding is not automatically exploitable, and a clean scan does not prove the application is secure; apply the security invariants in `docs/SECURITY.md` as well.

## Recommended aliases

For projects that do not already have equivalent aliases, merge these entries into the existing aliases and CLI settings in `mix.exs`. Running the aliases in the test environment lets the nested `test` task share the compilation environment.

```elixir
def cli do
  [preferred_envs: [quality: :test, "quality.full": :test]]
end

defp aliases do
  [
    # ...project aliases...
    quality: [
      "format --check-formatted",
      "compile --warnings-as-errors",
      "test",
      "credo --strict",
      "sobelow --exit --strict --summary"
    ],
    "quality.full": ["quality", "dialyzer"]
  ]
end
```

Dialyzer is intentionally in the full gate because PLT creation/analysis can be expensive on a fresh environment.

## Minimum CI policy

Pull requests should normally run:

```bash
mix deps.get --check-locked
mix hex.audit
mix format --check-formatted
mix compile --warnings-as-errors
mix test
mix credo --strict
mix sobelow --exit --strict --summary
```

Run the first two commands separately for applications with a committed lockfile. The first checks reproducibility and the second checks current advisories and retirements. Record a registry failure as an incomplete audit. Use the flags supported by the project's installed Sobelow version. [Hex audit](https://hexdocs.pm/hex/Mix.Tasks.Hex.Audit.html)

Also run:

```bash
mix dialyzer
```

on CI when PLT caching makes it practical, or at minimum on protected branches/release validation. New projects should prefer running it on every pull request.

## Agent completion policy

Before declaring a code task complete:

1. Run the project's existing precommit/quality alias if present.
2. Otherwise run formatter, compile, tests, Credo and Sobelow when configured.
3. Run Dialyxir for substantial domain/API/database changes or when the project's normal quality gate includes it.
4. Report exactly which checks ran and their result.
5. If a check could not run, say why; never imply validation that was not performed.
