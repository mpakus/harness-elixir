# Frontend Rules

## Default approach

Prefer Phoenix LiveView + HEEx for application UI unless the product has a concrete reason for a separate client application.

Use Tailwind or the repository's established CSS system consistently; do not introduce a second design system casually.

## HEEx

- Keep templates readable; move repeated presentation into components.
- Use semantic HTML.
- Preserve keyboard accessibility and labels.
- Render authorization-dependent actions from server-authoritative permissions.
- Never render unsanitized user/AI HTML.

## LiveView state

Keep the socket as small as practical. Do not store large duplicate datasets when IDs/derived state are sufficient.

Represent loading, success, empty and failure states intentionally for asynchronous operations.

## JavaScript

Use JS hooks when browser APIs or client-only behavior require them. Keep domain state on the server when possible.

A hook should have a narrow contract and clean up listeners/resources in lifecycle callbacks.

Do not build a parallel SPA state system inside a LiveView application without an architectural decision.

## Forms

- Use changesets/forms as the primary validation feedback path.
- Preserve server-side validation regardless of client hints.
- Handle repeated submission safely for operations that can duplicate side effects.

## Files/images

Validate type/size server-side. Treat metadata supplied by browsers as untrusted. For large files, prefer upload flows that avoid unnecessary application-memory buffering.

## UX for AI/OCR

AI features must expose uncertainty and processing state appropriately. Do not present unvalidated extracted/generated data as guaranteed fact. Provide human correction/review where the business consequence warrants it.
