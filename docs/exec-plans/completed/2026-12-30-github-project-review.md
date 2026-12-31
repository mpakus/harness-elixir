# GitHub project review and harness 1.2.0

Started December 30, 2026 (Chicago). Completed December 30, 2026.

## Objective

Compare public Elixir projects by GitHub stars, verify which practices their code and CI use, and adapt the reusable skill and checks where evidence supports a change.

## Progress

- [x] Rank public, non-fork, unarchived repositories by primary Elixir language and stars.
- [x] Check all 13 documented package versions against Hex.
- [x] Record comparable project evidence from pinned revisions.
- [x] Update the harness, skill and supporting checks.
- [x] Validate the changes for publication to main.

## Repository snapshot

[GitHub repository search](https://api.github.com/search/repositories?q=language%3AElixir%20archived%3Afalse%20fork%3Afalse%20is%3Apublic&sort=stars&order=desc&per_page=5) returned these repositories at 02:42 UTC on December 31, 2026. The ranking uses public, unarchived, non-fork repositories whose primary language is Elixir. This includes language and framework development alongside Phoenix applications. The live ranking changes over time.

The repository links point to the CI definitions at the reviewed revisions. Test file counts include all tracked files ending in `_test.exs` in each complete recursive Git tree, including fixtures. They measure file counts only. The review examined source and workflow definitions without executing third-party builds.

| Project | Stars | Forks | Test files | CI practice |
| --- | ---: | ---: | ---: | --- |
| [anoma/anoma](https://github.com/anoma/anoma/blob/5bcbf8487a331a20748299ed4fd4d62027f0ffa8/.github/workflows/on_pull_request.yaml) | 33,466 | 4,112 | 18 | Compiles dev, test and prod before separate lint and test jobs. |
| [plausible/analytics](https://github.com/plausible/analytics/blob/8868e5f8ad5cc40ff21ea32f204be88ed78316c9/.github/workflows/elixir.yml) | 30,272 | 1,991 | 367 | Tests two Mix environments with six partitions and selected billing variants. A separate job runs static checks. |
| [openai/symphony](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/.github/workflows/make-all.yml) | 28,762 | 2,954 | 25 | Runs `make all` in `elixir/`. Coverage and Dialyzer are part of CI. Live end-to-end tests have a separate target. |
| [elixir-lang/elixir](https://github.com/elixir-lang/elixir/blob/7021d83648b6a306e37a0d339d4fb25c18c0c006/.github/workflows/ci.yml) | 26,836 | 3,567 | 210 | Builds with Make across OTP versions on Linux and Windows. Formatting, Erlang tests and Elixir tests have separate steps. |
| [phoenixframework/phoenix](https://github.com/phoenixframework/phoenix/blob/867ca8d352be0dd9c2c9cc4e91892ac8a6fa2a62/.github/workflows/ci.yml) | 23,245 | 3,153 | 100 | Runs framework tests on three Elixir/OTP pairs, tests the installer independently and exercises four integration service settings. |

## Decisions for skill 1.2.0

- Three of five repositories have a root `mix.exs`. Symphony keeps its Mix project under `elixir/`, and Elixir builds from a root Makefile. The checker now accepts an explicit nested project. The skill follows CI wrappers and records the working directory. [Symphony Makefile](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/elixir/Makefile) · [Elixir Makefile](https://github.com/elixir-lang/elixir/blob/7021d83648b6a306e37a0d339d4fb25c18c0c006/Makefile)
- Four of five primary workflows use a matrix. Anoma varies compilation environment, Plausible varies test configuration and partitions, and Elixir and Phoenix vary runtime versions. The testing guide selects combinations by the boundary a change touches.
- Three of five invoke both Credo and Dialyzer in the reviewed workflows or their Make targets. Their failure policies differ. Anoma permits strict Credo failures and blocks on the warning category. Plausible reports Hex findings through code scanning. The skill asks which checks actually block delivery. [Anoma lint](https://github.com/anoma/anoma/blob/5bcbf8487a331a20748299ed4fd4d62027f0ffa8/.github/workflows/lint.yaml) · [Plausible audit](https://github.com/plausible/analytics/blob/8868e5f8ad5cc40ff21ea32f204be88ed78316c9/.github/workflows/hex-audit.yml)
- Both Phoenix consumers in this sample use the LiveView 1.1 series in their primary manifests. Keep the supported-series guidance. Choose specific releases from Hex metadata and advisories. Of 13 documented packages, only Mint (1.12.2) and yaml_elixir (2.14.0) advanced. [Plausible manifest](https://github.com/plausible/analytics/blob/8868e5f8ad5cc40ff21ea32f204be88ed78316c9/mix.exs) · [Symphony manifest](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/elixir/mix.exs)

## Verification and rollout

The regression test reproduced a successful harness-only check that skipped a requested nested application. It now verifies the Mix working directory, optional tool detection, paths containing spaces, rejection of missing or external projects and failure when Mix cannot start.

A disposable nested Mix project on Elixir 1.20.5, OTP 28.5 and Hex 2.8.0 passed `mix deps.get --check-locked`, `mix hex.audit` and `scripts/harness-check.sh full --mix-root elixir`. Three tests exercised valid and invalid YAML and verified the resolved Mint client. No network service or database was required. The template checks, Bash regression tests, skill validation and whitespace checks passed.

Existing installations can keep the harness beside their application. The directory option is opt-in. No migration or deployment is required.
