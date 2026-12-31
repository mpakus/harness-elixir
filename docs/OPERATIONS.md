# Operations and Integrations

## Background jobs

If a job system such as Oban is present:

- jobs are adapters, not the home of domain logic
- arguments should be small and durable (usually IDs + explicit metadata)
- reload authoritative data inside the job
- make duplicate/retry behavior safe
- classify discardable vs retryable failures deliberately
- set queues/concurrency according to external service and DB capacity

Do not enqueue sensitive payloads when an ID can reference persisted data safely.

## Object storage

For S3-compatible storage:

- separate storage adapter from domain behavior
- generate keys server-side
- scope keys by environment and ownership/tenant as needed
- store canonical metadata in PostgreSQL
- define deletion lifecycle deliberately
- use presigned URLs with bounded lifetime for private content

## Email/notifications

Domain code should request a notification; delivery adapters handle provider details. Duplicate notifications must be considered for retryable workflows.

## External APIs

Every integration needs:

- timeout behavior
- error translation
- retry policy
- rate-limit strategy if applicable
- credential/config ownership
- observability
- test boundary

Do not retry non-idempotent operations blindly.

## Telemetry and logs

New critical workflows should be diagnosable without reproducing them interactively.

Prefer structured metadata such as:

- request/job correlation ID
- tenant/resource IDs when safe
- provider/operation name
- duration
- result class

Avoid logging raw sensitive content.

## Health

Check what the platform does with a failed probe. Liveness answers whether to restart the process. Readiness answers whether to send new traffic. A temporary database outage can make an instance unready while the process remains healthy.

For readiness, list the endpoints and dependencies required to serve traffic. Keep checks cheap and within the platform timeout. Test startup, normal operation, loss and recovery of a required dependency, and shutdown draining. For example, an HTTP probe might return 200 only while ready and 503 with a short reason in the other states. Verify that draining stops new traffic before the process exits. Keep exception details out of public responses.

## Deployments

For native dependencies and external binaries, match the release CPU baseline and system libraries in the test environment. Exercise a representative operation in the built image under its runtime user, such as rendering a PDF with the packaged fonts. An HTTP health check covers only the path it calls. Scan the deployed image architecture for OS packages and run `mix hex.audit` against the source lockfile even when the final image omits Mix metadata.

Before merging changes with operational impact, state:

- new environment variables/secrets
- migration order
- background queue changes
- storage/CDN changes
- required one-off backfills
- backward-compatibility constraints during rolling deploys

## Scheduled/recurrent work

Use the project's scheduler/job mechanism rather than hidden long-running loops in web processes. Recurrent work must tolerate overlap or use an explicit uniqueness/locking strategy.
