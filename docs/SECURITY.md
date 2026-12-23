# Security Rules

Security invariants outrank convenience.

## Authentication

Use the project's established authentication stack. Session/token handling belongs at explicit boundaries. Do not invent custom cryptography or token formats when mature framework/library mechanisms exist.

## Authorization

Authentication answers who; authorization answers whether this actor may perform this action on this resource.

- Authorize server-side.
- Prefer explicit policy/domain checks near use cases.
- Do not depend on UI hiding as authorization.
- Re-check ownership/tenant boundaries for IDs received from clients.

## Multi-tenancy

When enabled, tenant isolation is mandatory and should be tested. Never accept a tenant/company ID from the client as sufficient proof of access.

## Secrets

- no secrets in Git
- no secrets in logs
- no production credentials in examples/tests
- load runtime credentials from the deployment secret mechanism/environment
- scope third-party credentials as narrowly as practical

## Uploads

Treat uploaded files as hostile input:

- enforce size limits
- validate expected content/type with appropriate tooling
- generate storage keys server-side
- never trust filenames as paths
- control public/private access explicitly
- process risky formats in isolated/limited workflows where applicable

For uploads that touch disk, check temporary directory and file permissions under the runtime user. Consume the validated file within its managed lifetime and test cancellation cleanup. For archives, reject unsafe entry paths and enforce both per-entry and total byte limits while decompressing. Treat sizes in the directory as claims to verify. [Plug upload advisory](https://github.com/elixir-plug/plug/security/advisories/GHSA-98gh-x2cw-f3v8)

## Web security

Preserve Phoenix protections for CSRF, signed/encrypted session data and output escaping. Avoid raw HTML rendering unless content is deliberately sanitized.

For redirects and external URLs, validate allowed schemes/hosts where user-controlled input is involved.

## API/webhooks

- authenticate requests according to the integration contract
- verify webhook signatures when offered by the provider
- protect against replay/duplicate delivery where relevant
- rate-limit abuse-sensitive public endpoints as needed
- avoid exposing internal exceptions or SQL details

## Logging/privacy

Log identifiers and operational context, not unnecessary content. Do not log passwords, auth tokens, secret keys, full sensitive forms, raw private documents or model prompts containing protected data by default.

## Dependencies

Security updates should be small, testable changes. Do not silence dependency/security findings without documenting why they are false positives or accepted risk.

## Sobelow

Phoenix applications should use Sobelow as the baseline framework-specific static security scanner. Run `mix sobelow --exit` in the normal CI quality gate when configured. Review findings rather than hiding them with broad exclusions. Any accepted false positive must be narrowly suppressed and have a documented rationale. See `docs/STATIC_ANALYSIS.md`.
