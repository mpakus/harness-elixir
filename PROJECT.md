# Project Profile

Fill this file when starting a new project. Keep it short and factual.

## Identity

- Product name: `TODO`
- OTP app: `TODO`
- Mix project location: `repository root / subdirectory`
- CI entry point and working directory: `TODO`
- Main web module, if applicable: `TODO`
- One-sentence purpose: `TODO`
- Primary users: `TODO`

## Product capabilities

Mark only what actually applies.

- [ ] Public marketing/content site
- [ ] Authenticated web application
- [ ] LiveView-heavy UI
- [ ] JSON/API consumers
- [ ] Admin/back-office UI
- [ ] Multi-tenancy
- [ ] Background jobs
- [ ] Email
- [ ] Object storage/uploads
- [ ] Image processing
- [ ] AI/LLM features
- [ ] OCR/document extraction
- [ ] Search
- [ ] Realtime/PubSub
- [ ] Payments/subscriptions
- [ ] External CRM/marketplace integrations
- [ ] Mobile app/API backend
- [ ] Localization/i18n

## Technical choices

- Elixir version: `from .tool-versions/mise/mix.exs`
- OTP version: `TODO`
- Phoenix version: `from mix.exs`
- Database and adapter: `PostgreSQL / SQLite / none / other`
- Dependency pins required by local patches: `none / package, patch path and verification command`
- Primary ID strategy: `TODO`
- CSS/UI: `TODO`
- Background jobs: `none / Oban / other`
- Admin UI: `none / Backpex / custom / other`
- Object storage: `none / S3-compatible / other`
- Search: `none / PostgreSQL / external / other`
- AI provider(s): `none / TODO`
- Deployment: `TODO`
- Observability: `TODO`

## Tenancy

- Model: `none / row-based / schema-based / database-based / other`
- Tenant identifier: `TODO`
- Tenant resolution: `TODO`
- Cross-tenant admin behavior: `TODO`

If multi-tenancy is enabled, tenant isolation is a correctness and security invariant. Every query, cache key, job payload, file key and external operation must preserve the tenant boundary unless explicitly documented otherwise.

## Authentication and authorization

- Authentication: `TODO`
- Authorization model: `TODO`
- Roles/permissions: `TODO`
- SSO/passkeys/SAML/OIDC: `TODO`
- Protected routes and topics: `resource identifier, access policy, denial response`
- Open sessions after permission changes: `refresh, disconnect, expiry or other`

## Data sensitivity

- Sensitive data classes: `TODO`
- Retention/deletion requirements: `TODO`
- Audit requirements: `TODO`

## Local development

```bash
# setup
TODO

# run
TODO

# test
TODO
```

## Non-negotiable product rules

1. `TODO`
2. `TODO`
3. `TODO`
