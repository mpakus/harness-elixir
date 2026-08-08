# ExecPlan: <title>

- Status: active
- Owner: Codex + developer
- Started: YYYY-MM-DD
- Updated: YYYY-MM-DD

## Objective

Describe the user-visible/product outcome, not just the code change.

## Current state

Relevant modules, routes, schemas, tables, jobs and integrations:

- `path/to/file.ex` — why it matters

## Constraints and invariants

- authorization/tenant rule
- data integrity rule
- compatibility/deployment constraint
- performance/latency constraint

## Approach

Describe the chosen design and why it fits existing architecture.

## Milestones

- [ ] Characterize current behavior / add missing regression coverage
- [ ] Implement domain/data changes
- [ ] Implement web/API/UI changes
- [ ] Implement async/integration changes if needed
- [ ] Verify migrations/deployment behavior
- [ ] Run validation suite
- [ ] Update documentation

## Progress log

### YYYY-MM-DD

- Started plan.

## Decisions

### Decision: <name>

- Choice:
- Alternatives considered:
- Reason:

## Discoveries

Record surprising code behavior, constraints or follow-up debt discovered while implementing.

## Validation

Commands and results:

```bash
# TODO
```

Manual/visual verification:

- TODO

## Deployment / migration notes

- Environment/config changes:
- Migration order:
- Backfill:
- Rollback/compatibility notes:

## Final summary

Fill when complete, then move this file to `docs/exec-plans/completed/`.
