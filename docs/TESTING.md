# Testing Rules

Tests are executable evidence of behavior, not a coverage-number exercise.

## Preferred levels

### Pure/domain unit tests

Use for deterministic transformations, policies, parsers, normalization and business rules.

### DataCase/context tests

Use for persistence behavior, constraints, context APIs, tenancy and transactional workflows.

### ConnCase/API tests

Use for routing, authentication, authorization, request/response contracts and integration boundaries.

### LiveView tests

Use for important interactive flows and regressions in server-driven UI behavior.

### Job/integration adapter tests

Test job idempotency, retry-sensitive behavior and adapter contract translation. Stub/mock at explicit external boundaries, not deep inside domain code.

## Phoenix regression checks

Pick the transition affected by the change. Start with a successful operation so that a broken setup cannot pass a denial test.

| Workflow | What to exercise |
| --- | --- |
| Protected HTTP resource | Compare the caller's own record, a foreign record and a missing record. Send a conflicting ID in the query or body. For writes, reload both records and check for unintended effects. |
| Protected deep link | Visit a specific child page while signed out. Check failed sign-in, successful return to that exact page and a fresh visit with the persisted session. Exercise the hook in a browser if JavaScript owns persistence. |
| LiveView receiving updates | Check initial HTML, connect, trigger a scoped update and assert the visible result. Change resources or reconnect, then verify that old events cannot change the new view. Synchronize with a message or bounded assertion. |
| Private channel | On the same connection, change read and write grants separately. Wait for refresh acknowledgement or close, then check delivery and the effect of publishing with a second client. For presence, check initial state on a new grant and no duplicate snapshot on unchanged access. |

### Example ConnCase regression

Here the signed-in user can read `own`, and the application hides inaccessible reports with a 404. Adapt the fixture names, route and expected denial to the project. Exercise the router so the test includes parameter parsing and access plugs.

```elixir
test "the path selects the report even when the query names another one", %{
  conn: conn,
  own: own,
  foreign: foreign
} do
  assert response(get(conn, "/reports/#{own.id}"), 200)

  denied = get(conn, "/reports/#{foreign.id}", %{"id" => own.id})
  assert denied.path_params["id"] == to_string(foreign.id)
  assert response(denied, 404)
end
```

## Regression rule

A bug fix should normally include a test that fails before the fix and passes after it.

## What to test first

Prioritize:

- domain invariants
- authorization
- tenant isolation
- destructive actions
- payment/subscription state if present
- import/OCR normalization
- AI structured-output validation
- webhook duplicate handling
- background-job idempotency
- pagination/order correctness

## Fixtures/factories

Follow the repository's existing pattern. Do not add a factory library solely for a few tests. Keep fixtures minimal and express only data relevant to the behavior under test.

## External services

Tests should not depend on live third-party services by default. Keep adapters mockable/fakeable at deliberate boundaries and include contract/integration verification separately where needed.

## Matching project CI

Follow the workflow's working directory through reusable workflows, Make targets and Mix aliases. Record which checks block a merge, which only report findings and which need a separate invocation. A successful job can include a failing step marked `continue-on-error`.

Inspect `aliases/0`, `cli/0` and any configured `.check.exs` before assuming what a composite command covers. If a runner fails, record that failure even when individual checks pass. A targeted rerun can isolate the cause.

| Change | Evidence to collect |
| --- | --- |
| Library or runtime compatibility | Run supported minimum and current Elixir/OTP pairs. Keep cache keys specific to OS, runtime pair, Mix environment and lockfile. |
| Conditional dependencies or compilation | Compile each affected Mix environment. Include production when a dependency or compiler is production-only. |
| Installer or code generator | Test the installer and compile or test the generated project in its own directory. |
| Database adapter or feature flag | Exercise affected combinations. Report selected tags and partitions so a single shard cannot be mistaken for a full suite. |
| Agent skill or harness | Give the same task and fixture to both versions. Decide the expected result before running them. Check an ordinary case and a case that should be excluded. Score observed behavior, including files changed and commands run. |

## Testing an existing installation

1. Record the revision, local changes and whether the trial uses the working tree or committed files. Use an isolated copy for comparisons. Preserve local project instructions during installation and compare the existing and incoming harness files before replacing them.
2. Match the Elixir and OTP versions used by CI. Trace setup steps before `mix test`, including required executables, fonts, services and fixture data. Check whether the test alias creates and migrates its database or a CI script requires a fresh empty database and then seeds it. Verify the test storage target before running either path.
3. Run `guidance` and `structure` first. Check the source of unmatched guides. For a possible secret, inspect the match locally without printing its value. Reproduce false alarms with synthetic strings. Keep scanning the affected directories.
4. Run the appropriate project checks and record which stages actually ran. Before exporting `MIX_ENV=test` for an entire run, look for tools declared with `only: :dev`. Run those in their configured environment. If a check stops early, run independent checks separately where practical and record skipped stages.
5. After correcting an environment issue, repeat the baseline with the same prerequisites as the candidate. Compare test counts, analyzer findings and configured exclusions separately. A successful exit can include skipped warnings.

## Validation commands

Prefer repository-defined aliases. Baseline:

```bash
mix format --check-formatted
mix compile --warnings-as-errors
mix test
```

Run focused tests during iteration, then the relevant broader suite before finishing.
