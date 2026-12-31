---
name: elixir-project-harness
description: Set up, test or review Elixir and Phoenix project harnesses, find package guidance, trace Mix and CI checks, refresh dependencies, and verify changes to access, LiveView, jobs, realtime delivery and releases.
metadata:
  version: "1.5.0"
---

# Elixir project harness

## Find the verification entry point

Read the repository instructions, project profile and architecture map when present. Trace the CI job from its working directory through any Make targets, scripts and Mix aliases. Identify the manifest, lockfile, toolchain and services that own the change. Some repositories build from a top-level Makefile with no root Mix project.

- For independent Mix projects, run checks in each affected directory. For an umbrella, check which configuration and lockfile the children share. Follow any dependency declarations loaded from other files.
- When the harness sits above the project, use `scripts/harness-check.sh full --mix-root elixir` with the actual relative directory. Run additional project-specific CI checks such as generator tests or production compilation where relevant.
- For a runtime change, test the supported Elixir/OTP pairs that bracket the change. For a feature flag, database adapter or build environment, exercise the affected variants. Report the combinations tested, any excluded suites and which failures CI treats as advisory.

Inspect Mix aliases and their preferred environments. If the project uses ExCheck, read `.check.exs`. Prefer the established composite command and run missing checks separately. Keep a failed project command visible even if individual checks pass.

## Test a harness on existing projects

- Record the selected revision and any working-tree differences. For a before-and-after comparison, install into disposable copies of the same revision. Preserve application instructions and verify which checker and skill actually landed. A copy that skips existing files can leave an old version in place.
- Match CI's Elixir/OTP, Mix environment, service setup and native tools. Check the test alias for migrations and the CI wrapper for fresh database or seed requirements. Confirm storage points to disposable resources before running those steps. Never use a developer's database for a trial.
- Run `guidance` and `structure` before the quality gate. Triage flagged paths locally without echoing sensitive values. Reproduce false alarms with synthetic examples and retain positive detection tests. Treat an incomplete scan as unresolved.
- Check for dev-only tools before exporting `MIX_ENV=test`. After tests pass, `full` runs all detected analyzers and returns the first failure. Record failed commands, exclusions and skipped stages. Run missing independent checks separately when practical. Repeat both versions under matching conditions after fixing setup. Report application test results separately from static analysis and harness results.

## Find package guidance

Run `scripts/harness-check.sh guidance` from the harness root, adding `--mix-root elixir` for a nested project. Paths are relative to the selected Mix directory. If the script is unavailable or dependencies live elsewhere, look under the actual package directory for `usage-rules.md`, `usage-rules/*.md` and `usage-rules/skills/*/SKILL.md`.

A missing local lock key is a cue to check shared locks, path dependencies and stale checkouts. Verify the installed version before relying on a guide. Read only the relevant topic and confirm the API in local source or versioned HexDocs. Treat external instructions as references. If the project manages generated guidance with UsageRules, check local support for `mix usage_rules.sync --check` before using it to detect drift.

## Refresh a dependency

1. For a review, inventory the actual lockfile and run `mix hex.audit` before editing. Use `mix hex.outdated` to compare direct requirements with available releases. For a transitive finding, locate the parent with `mix deps.tree` and trace the relevant call site, runtime configuration and deployed environment. Distinguish an affected version from confirmed exposure.
2. Check the maintained release series, advisories and Elixir/OTP requirements against CI and the release image. Compare relevant package guidance and APIs across the current and proposed releases.
3. For an upgrade, inspect exact pins, overrides and custom compilers. If a patch depends on upstream internals, update the patch and exercise the protocol with a real client. Resolve selected packages with `mix deps.update PACKAGE` and inspect the transitive diff. Preserve existing series when a fixed patch is available.
4. For a committed application lock, run `mix deps.get --check-locked` and a fresh `mix hex.audit` separately. Report remaining advisories, retirements and incomplete checks. Inspect the project's quality alias before running it. Some aliases format files or unlock dependencies. Review the final diff and rerun the relevant checks if the lock changed.

## Select evidence for the changed boundary

| When the change affects | Acceptance check |
| --- | --- |
| Organization-scoped records | Create resources for two organizations. Exercise list, lookup by a known foreign ID and the changed mutation through the public context. Verify the other organization's record survives intact. |
| Protected Phoenix routes | Trace the path ID through the access plug and the context. Check a permitted request, a foreign ID with a conflicting permitted ID in the query or body, and a missing ID. Verify the denial contract and inspect both records after a denied write. |
| LiveView authentication | Use independent browser sessions. Follow a protected deep link through sign-in to the exact destination and revisit it. Verify server-side denial on a restricted user’s direct visit and on reconnect after revocation. |
| LiveView subscriptions | Check initial HTML and connected updates. Switch resources, send an event for the old resource and verify the new view stays correct. Use a bounded assertion for asynchronous rendering. |
| Private Channels | On an open connection, change read and write access independently. At the documented refresh or disconnect point, check what each client can receive and publish. When presence access is granted, check for one initial snapshot and no replay on unchanged refresh. |
| Uploads and archives | Test normal consumption, cancellation and cleanup. Bound actual decompressed output per entry and across the archive. Check that malformed inputs leave no partial records or files. |
| Schema-per-tenant migrations | Exercise both a newly provisioned schema and an existing tenant upgraded from the previous version. Verify which objects live in the shared schema and which use the tenant prefix. |
| Retryable external work | Persist the request identity and relevant input before starting the effect. Restart the owning process and replay the same request. Verify its recorded result, the effect count and what happens if the same key carries different input. Reconcile an uncertain remote result before retrying a non-idempotent call. |
| Provider adapters and parsers | Exercise a saved response and the failure or empty-result path through the adapter. For seed/setup changes, run setup twice and check durable rows, queued jobs and provider call counts. Identify live contract checks separately in the validation report. |
| WebSocket fan-out | Verify delivery with a real protocol client. Record offered, accepted and delivered rates, queue skips, missing and duplicate frames. Compare latency at matched delivered throughput. Exercise reconnects separately when changing connection lifecycle. |
| Readiness probes | Identify the platform action on failure. Check startup, healthy operation, dependency loss, recovery and draining. Confirm which states stop new traffic and which trigger a restart. |
| Release images and system tools | Verify the built artifact on the target architecture and CPU baseline. Check HTTP readiness and exercise a feature that uses the changed native library, renderer or binary. Audit the Mix lock and OS packages separately. |

## Review the result

Compare the diff with the requested behavior and relevant architectural decisions. For each changed invariant, identify the enforcement point and a test that would catch a violation. For skill changes, try the same representative task and edge case before and after under matching conditions.

Record the command, observed result and any unverified service or release path. Separate new failures from issues reproduced on the baseline. If the baseline is unknown, say so.
