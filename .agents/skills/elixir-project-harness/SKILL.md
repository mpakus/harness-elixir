---
name: elixir-project-harness
description: Adapt the Elixir harness to a Mix project, refresh its Hex dependencies, or select acceptance checks for changes to tenant scope, provider-backed jobs and realtime delivery.
---

# Elixir project harness

Start at the Mix root that owns the change. Read its agent instructions, project profile and architecture map when present. Check `mix.exs`, `mix.lock`, runtime pins and CI for what actually runs. A Phoenix application may use PostgreSQL or SQLite. A transport service may have neither Phoenix nor a database.

## Refresh a dependency

1. Use `mix hex.outdated` to compare the lock, requirement and available release. Check the release's Elixir requirement and the OTP versions used in CI and the release image.
2. Trace the package through adapters, overrides, custom compilers and release steps before changing its requirement. If a compiler patches a specific upstream release, upgrade the patch and exercise the real client protocol with the new version.
3. Resolve the named packages with `mix deps.update PACKAGE`. Inspect transitive lock changes and run `mix hex.audit` in a fresh Mix invocation. Use the application's normal quality alias and the check that exercises the affected boundary.

## Select evidence for the changed boundary

| When the change affects | Acceptance check |
| --- | --- |
| Organization-scoped records | Create resources for two organizations. Exercise list, lookup by a known foreign ID and the changed mutation through the public context. Verify the other organization's record survives intact. |
| Schema-per-tenant migrations | Exercise both a newly provisioned schema and an existing tenant upgraded from the previous version. Verify which objects live in the shared schema and which use the tenant prefix. |
| Retryable external work | Persist the request identity and relevant input before starting the effect. Restart the owning process and replay the same request. Verify its recorded result, the effect count and what happens if the same key carries different input. Reconcile an uncertain remote result before retrying a non-idempotent call. |
| Provider adapters and parsers | Exercise a saved response and the failure or empty-result path through the adapter. For seed/setup changes, run setup twice and check durable rows, queued jobs and provider call counts. Identify live contract checks separately in the validation report. |
| WebSocket fan-out | Verify delivery with a real protocol client. Record offered, accepted and delivered rates, queue skips, missing and duplicate frames. Compare latency at matched delivered throughput. Exercise reconnects separately when changing connection lifecycle. |

Choose checks that cover the requested change. Record the command, the observed result and any live service or release path left unverified.
