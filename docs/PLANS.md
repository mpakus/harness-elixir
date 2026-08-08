# Execution Plans

Use an ExecPlan when work is large enough that context may be lost between iterations or when several architectural steps must stay coordinated.

Good candidates:

- new domain capability
- multi-step refactor
- tenancy/authentication change
- large migration/backfill
- major integration
- AI/OCR pipeline
- new public API version
- cross-cutting UI redesign

Small localized fixes can use a short task checklist instead.

## Location

Active:

```text
docs/exec-plans/active/
```

Completed:

```text
docs/exec-plans/completed/
```

Use `scripts/harness-new-plan.sh short-name` to create one from the template.

## A useful plan contains

- objective and user-visible outcome
- current state and relevant paths
- constraints/invariants
- chosen approach
- milestones
- progress checklist
- decisions with reasons
- discoveries during implementation
- validation evidence
- deploy/migration notes

## Living-plan rule

Update the plan as the implementation teaches you something. Do not leave a knowingly false initial plan in place.

When complete, summarize the final state and move the plan to `completed/`.
