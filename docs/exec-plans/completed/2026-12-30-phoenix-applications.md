# Phoenix application review for harness 1.3.0

Completed December 30, 2026 (Chicago).

## Objective and selection

Identify application practices missing from the harness and turn them into checks that developers can run in their own projects.

The [GitHub search](https://api.github.com/search/repositories?q=language%3AElixir%20archived%3Afalse%20fork%3Afalse%20is%3Apublic&sort=stars&order=desc&per_page=20) on December 31, 2026 UTC ranked public, unarchived, non-fork repositories with Elixir as their primary language by stars. We screened the first 12 results to find five deployable products where a Phoenix endpoint handles a core workflow. This scope can miss applications classified under other languages. Stars change over time.

The ranking excludes Elixir itself, the Phoenix framework, LiveView, Ecto and the Awesome Elixir list. [Anoma's lockfile](https://github.com/anoma/anoma/blob/5bcbf8487a331a20748299ed4fd4d62027f0ffa8/mix.lock) contains no Phoenix package. [Symphony](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/elixir/README.md#L119) uses Phoenix for optional observability. Supabase Realtime qualifies because its deployed service delivers the product through Phoenix sockets.

## Snapshot

Each project links to the application lockfile at the reviewed commit. Test files count tracked paths ending in `_test.exs` across the entire repository, including fixtures. This count says nothing about coverage.

| Rank | Application | Stars | Test files | Phoenix | LiveView |
| ---: | --- | ---: | ---: | --- | --- |
| 1 | [plausible/analytics](https://github.com/plausible/analytics/blob/8868e5f8ad5cc40ff21ea32f204be88ed78316c9/mix.lock) | 30,272 | 367 | 1.8.9 | 1.1.33 |
| 2 | [teslamate-org/teslamate](https://github.com/teslamate-org/teslamate/blob/553f3a053d67f888f0777819644b81d753ec3808/elixir/mix.lock) | 9,474 | 75 | 1.8.19 | 1.2.18 |
| 3 | [firezone/firezone](https://github.com/firezone/firezone/blob/69b730f8bc8ce507d069d142682aa673b6882db2/elixir/mix.lock) | 9,236 | 479 | 1.8.19 | 1.2.18 |
| 4 | [supabase/realtime](https://github.com/supabase/realtime/blob/c652d112df0094fe8e0ca0b500d0c8f163ff148b/mix.lock) | 7,715 | 266 | 1.8.18 | 1.2.18 |
| 5 | [livebook-dev/livebook](https://github.com/livebook-dev/livebook/blob/6e0481ea5b2dc33678488eafc146c378029c6ea6/mix.lock) | 6,146 | 96 | 1.8.17 | 1.2.15 |

All five lock Phoenix 1.8 and four lock LiveView 1.2. Two keep the main Mix project under `elixir/`. Keep the existing dependency guidance and nested Mix support. Choose versions from compatibility and advisory evidence in the target project.

## What changed and why

1. **Plausible** takes the site domain from the [route](https://github.com/plausible/analytics/blob/8868e5f8ad5cc40ff21ea32f204be88ed78316c9/lib/plausible_web/plugs/authorize_site_access.ex#L157) and [tests a conflicting query parameter](https://github.com/plausible/analytics/blob/8868e5f8ad5cc40ff21ea32f204be88ed78316c9/test/plausible_web/plugs/authorize_site_access_test.exs#L110). The [ConnCase example](../../TESTING.md#example-conncase-regression) checks an authorized request first, then the denied request through the router.
2. **TeslaMate** [subscribes on connected mount](https://github.com/teslamate-org/teslamate/blob/553f3a053d67f888f0777819644b81d753ec3808/elixir/lib/teslamate_web/live/car_live/summary.ex#L17) to updates for one vehicle. Its [LiveView tests](https://github.com/teslamate-org/teslamate/blob/553f3a053d67f888f0777819644b81d753ec3808/elixir/test/teslamate_web/live/car_summary_live_test.exs#L283) check the initial and subsequent loading indicators. The [LiveView guide](../../PHOENIX.md#liveview) also covers changes of resource within the same process.
3. **Firezone** distinguishes [startup, draining and database failure](https://github.com/firezone/firezone/blob/69b730f8bc8ce507d069d142682aa673b6882db2/elixir/lib/portal/health.ex#L31) and [tests each readiness response](https://github.com/firezone/firezone/blob/69b730f8bc8ce507d069d142682aa673b6882db2/elixir/test/portal/health_test.exs#L44). The [operations guide](../../OPERATIONS.md#health) asks which failures should stop traffic and which warrant a restart.
4. **Supabase Realtime** [refreshes topic policies](https://github.com/supabase/realtime/blob/c652d112df0094fe8e0ca0b500d0c8f163ff148b/lib/realtime_web/channels/realtime_channel.ex#L499) and checks [read and write access separately](https://github.com/supabase/realtime/blob/c652d112df0094fe8e0ca0b500d0c8f163ff148b/test/integration/rt_channel/token_handling_test.exs#L109) on a joined socket. Its [presence tests](https://github.com/supabase/realtime/blob/c652d112df0094fe8e0ca0b500d0c8f163ff148b/test/integration/rt_channel/presence_read_granted_on_refresh_test.exs#L24) distinguish newly granted access from unchanged access. The [Channel checks](../../TESTING.md#phoenix-regression-checks) cover delivery and publishing after refresh.
5. **Livebook** [builds a local return path](https://github.com/livebook-dev/livebook/blob/6e0481ea5b2dc33678488eafc146c378029c6ea6/lib/livebook_web/live/app_auth_live.ex#L20) and [tests return to the original session](https://github.com/livebook-dev/livebook/blob/6e0481ea5b2dc33678488eafc146c378029c6ea6/test/livebook_web/live/app_auth_live_test.exs#L103) after the persistence hook acknowledges sign-in. The skill checks the exact destination, a fresh visit and denial after revocation.

## Verification and rollout

- [x] Inspect manifests, lockfiles, product entry points, implementations and tests at pinned revisions. Third-party applications were reviewed statically.
- [x] Update the project profile, focused guides and skill 1.3.0. The new checks apply when a change touches the corresponding workflow.
- [x] Run the documented ConnCase test in a disposable Phoenix 1.8.19 project. A fixture preferring the query ID returned 200 instead of 404 and failed. Using the route ID passed the unchanged test.
- [x] Run `scripts/harness-check.sh full --mix-root elixir` on that installation with Elixir 1.20.5 and OTP 28.5. Formatting, compilation with warnings as errors, four tests, strict Credo, Sobelow and Dialyzer passed. A separate strict Sobelow scan completed. The fixture used an in-process test router. It did not exercise a deployed service, browser or WebSocket client.
- [x] Run the template check, shell regressions, skill validator and whitespace checks.

Existing installations can merge the updated skill and guides. There are no new dependencies, migrations, configuration requirements or deployment steps.
