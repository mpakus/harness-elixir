# Phoenix Application Rules

## Contexts

Contexts are public boundaries around coherent product capabilities.

Good context APIs:

```elixir
Accounts.register_user(attrs)
Documents.submit_for_processing(document, actor)
Catalog.publish_listing(listing, actor)
Courses.enroll(user, course)
Events.publish_event(event, actor)
```

Avoid a giant context that accumulates unrelated CRUD solely because schemas share a database.

Cross-context calls are acceptable when they represent a real dependency. Avoid circular dependencies; extract a smaller shared domain concept or orchestrator when needed.

## Controllers

Controllers should:

- parse transport input
- authenticate/authorize through established mechanisms
- call a context/use-case function
- translate the result to HTTP

Do not put multi-step business transactions, SQL fragments or external API clients in controllers.

For a route such as `/reports/:id`, identify the report from the path. Scope the lookup to the caller and use that same authorized report throughout the action. A filter, form field or shared link must never switch the target. Follow the project's denial policy, including whether a missing record and a private record should look identical.

## LiveView

LiveViews should own UI state and orchestration, not core business rules.

Prefer:

- `mount/3` for initial state
- `handle_params/3` for URL-driven state
- `handle_event/3` for UI events that delegate to contexts
- streams for large/changing collections when appropriate
- async work only when lifecycle and error states are handled explicitly
- function components for reusable rendering

Avoid enormous LiveViews. Split by user workflow, then components by presentation responsibility.

Never trust client-provided IDs or hidden fields for authorization. Reload/authorize resources server-side.

When sign-in interrupts a deep link, reconstruct a local destination from validated route data. Check access again at the destination, including after reconnect. A client hook can acknowledge session persistence, but the server decides access.

Render an initial snapshot on the HTTP request. Start subscriptions and timers only on the connected mount with `connected?(socket)`. Scope subscriptions to the authorized resource. If live navigation changes that resource in the same process, retire the old subscription and ignore late messages for the previous resource.

## Components

A component should have a small explicit assign contract. Do not make reusable components depend on hidden global assigns when passing the value directly is clearer.

## PubSub

Publish domain-relevant events after successful state changes when realtime UI needs them. Keep event names stable and payloads minimal; subscribers should reload authoritative data if payload staleness could matter.

## Channels

For private topics, define who may join, receive and publish. Decide when a permission change takes effect on an open connection. At that boundary, recompute access or close the affected subscription. If a client gains access to a stream of incremental updates, send the current state before it must interpret changes. Avoid replaying the snapshot on every unchanged refresh.

See [Phoenix regression checks](TESTING.md#phoenix-regression-checks) for examples.

## APIs

- Version externally consumed APIs intentionally.
- Validate inputs at the boundary.
- Return stable error shapes.
- Do not expose Ecto structs accidentally as public contracts.
- Paginate unbounded collections.
- Use deterministic ordering for pagination.
- Treat webhook handlers as duplicate-delivery candidates.

## Admin UI

Backpex or other admin tooling may accelerate CRUD/admin screens, but authorization and important actions still belong to domain/application boundaries.
