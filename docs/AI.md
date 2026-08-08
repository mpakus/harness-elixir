# AI and OCR Rules

Apply this document only when `PROJECT.md` enables AI/LLM/OCR features.

## Architecture

AI is an external dependency, not domain truth.

Recommended flow:

```text
Domain request
  -> provider-neutral application interface
  -> provider adapter
  -> structured response
  -> deterministic validation/normalization
  -> domain decision/persistence
```

Do not call model-provider SDKs directly from controllers, LiveViews, Ecto schemas or unrelated contexts.

## Structured output

Prefer machine-validated structured output over parsing prose when the result feeds application logic.

Validate:

- required fields
- types/enums
- identifiers against allowed resources
- date/number formats
- tenant/user ownership
- business invariants

Treat every model response as untrusted external input.

## OCR/document processing

Keep these stages distinct when possible:

1. ingestion
2. durable source storage
3. OCR/extraction
4. normalization
5. validation
6. human correction/review
7. final domain action

Persist processing status and failure reason so work can be retried and audited.

## Async and retries

Long-running extraction/generation should generally be asynchronous. Jobs should be idempotent, bounded and safe to retry. Distinguish transient provider failures from invalid content/results.

## Provider abstraction

Do not over-generalize prematurely, but keep enough separation that prompts/application contracts are not inseparable from HTTP SDK details.

A practical split might be:

```text
MyApp.AI.Extractor          # application contract
MyApp.AI.Prompt             # prompt/template construction
MyApp.AI.Schema             # expected structured result
MyApp.AI.OpenAIAdapter      # provider-specific transport
```

Use names that match the project's domain.

## Prompt management

Important prompts are code/config artifacts:

- version them
- test deterministic surrounding logic
- document expected schema and failure behavior
- avoid embedding secrets/private data unnecessarily

## Cost and latency

For production features, make model choice explicit by workload. Record enough telemetry to understand latency, error rates and usage without logging sensitive prompt content by default.

## Safety and privacy

Only send data required for the task. Respect product retention/privacy requirements and provider configuration. Redact or minimize sensitive data where feasible.

## AI-generated actions

For consequential mutations, prefer "AI proposes, deterministic code validates, domain layer executes" over giving generated output unrestricted mutation authority.
