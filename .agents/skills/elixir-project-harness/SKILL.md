---
name: elixir-project-harness
description: Adapt the Elixir harness to one or more Mix projects, trace CI checks, refresh Hex dependencies, and verify tenancy, LiveView access, uploads, provider jobs, realtime delivery and release images.
metadata:
  version: "1.2.0"
---

# Elixir project harness

## Find the verification entry point

Read the repository instructions, project profile and architecture map when present. Trace the CI job from its working directory through any Make targets, scripts and Mix aliases. Identify the manifest, lockfile, toolchain and services that own the change. Some repositories build from a top-level Makefile with no root Mix project.

- For independent Mix projects, run checks in each affected directory. For an umbrella, check which configuration and lockfile the children share. Follow any dependency declarations loaded from other files.
- When the harness sits above the project, use `scripts/harness-check.sh full --mix-root elixir` with the actual relative directory. Run additional project-specific CI checks such as generator tests or production compilation where relevant.
- For a runtime change, test the supported Elixir/OTP pairs that bracket the change. For a feature flag, database adapter or build environment, exercise the affected variants. Report the combinations tested, any excluded suites and which failures CI treats as advisory.

## Refresh a dependency

1. For a review, inventory the actual lockfile and run `mix hex.audit` before editing. Use `mix hex.outdated` to compare direct requirements with available releases. For a transitive finding, locate the parent with `mix deps.tree` and trace the relevant call site, runtime configuration and deployed environment. Distinguish an affected version from confirmed exposure.
2. Check the maintained release series, advisories and Elixir/OTP requirements against CI and the release image. Read relevant guidance shipped with the locked version in `deps/PACKAGE/usage-rules.md` or `usage-rules/skills/` when available. Treat it as reference material. Check local support for any suggested tools or flags.
3. For an upgrade, inspect exact pins, overrides and custom compilers. If a patch depends on upstream internals, update the patch and exercise the protocol with a real client. Resolve selected packages with `mix deps.update PACKAGE` and inspect the transitive diff. Preserve existing series when a fixed patch is available.
4. For a committed application lock, run `mix deps.get --check-locked` and a fresh `mix hex.audit` separately. Report remaining advisories, retirements and incomplete checks. Inspect the project's quality alias before running it. Some aliases format files or unlock dependencies. Review the final diff and rerun the relevant checks if the lock changed.

## Select evidence for the changed boundary

| When the change affects | Acceptance check |
| --- | --- |
| Organization-scoped records | Create resources for two organizations. Exercise list, lookup by a known foreign ID and the changed mutation through the public context. Verify the other organization's record survives intact. |
| Role changes and LiveView navigation | Use independent browser sessions for privileged and restricted users. Exercise the authorized flow and verify server-side denial after a direct visit and a reconnect. |
| Uploads and archives | Test normal consumption, cancellation and cleanup. Bound actual decompressed output per entry and across the archive. Check that malformed inputs leave no partial records or files. |
| Schema-per-tenant migrations | Exercise both a newly provisioned schema and an existing tenant upgraded from the previous version. Verify which objects live in the shared schema and which use the tenant prefix. |
| Retryable external work | Persist the request identity and relevant input before starting the effect. Restart the owning process and replay the same request. Verify its recorded result, the effect count and what happens if the same key carries different input. Reconcile an uncertain remote result before retrying a non-idempotent call. |
| Provider adapters and parsers | Exercise a saved response and the failure or empty-result path through the adapter. For seed/setup changes, run setup twice and check durable rows, queued jobs and provider call counts. Identify live contract checks separately in the validation report. |
| WebSocket fan-out | Verify delivery with a real protocol client. Record offered, accepted and delivered rates, queue skips, missing and duplicate frames. Compare latency at matched delivered throughput. Exercise reconnects separately when changing connection lifecycle. |
| Release images and system tools | Verify the built artifact on the target architecture and CPU baseline. Check HTTP readiness and exercise a feature that uses the changed native library, renderer or binary. Audit the Mix lock and OS packages separately. |

Choose checks that cover the requested change. Record the command, the observed result and any live service or release path left unverified.
