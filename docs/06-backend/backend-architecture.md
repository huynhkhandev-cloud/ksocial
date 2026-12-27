# Backend Architecture (`/api`)

Status: **Proposed. `/api` does not exist.** Stack per ADR-002: Blood + PostgreSQL. The structure is port-based; Blood specifics must be re-validated per [assessment](blood-language-assessment.md). No Blood syntax is prescribed here.

## Layers (per module)
- **http** (Minimal API): route registration, authN/authZ middleware, request validation, call one use case, map result → HTTP. No business logic, no persistence.
- **application**: use cases (commands/queries), ports (repository, clock, provider, event bus), transactions, authorization checks via `authorization` interface.
- **domain**: entities, value objects, domain services, domain events. Pure; no I/O.
- **infrastructure**: adapters (PostgreSQL repositories via `pkg/pg`/`pkg/sql`, OIDC client, SMTP/email provider, queue), mappers.

## Proposed tree
```
api/
├── src/
│   ├── main            # entry point, config loading, composition root (only place wiring concrete adapters)
│   ├── platform/       # cross-cutting technical: http server, middleware (correlation id, auth, rate limit, errors), logging, otel, config, event bus, outbox, job runner
│   ├── kernel/         # ids, result/error types, clock, event contracts (no business logic)
│   └── modules/
│       ├── identity/        {http, application, domain, infrastructure, tests}
│       │   ├── application/ (register, login, oidc_start, oidc_callback, link_identity, unlink_identity, revoke_session …)
│       │   ├── domain/      (user, credential, external_identity, session, transaction)
│       │   └── infrastructure/ (postgres repos, oidc_client, jwks_cache, password_hasher, token_signer)
│       ├── authorization/
│       ├── organizations/
│       ├── profiles/ messaging/ meetings/ mail/ files/ notifications/ search/ ai/ billing/ platform_admin/ audit/
├── migrations/         # versioned SQL migrations (schema, indexes, RLS policies)
├── tests/              # cross-module integration, contract, architecture (dependency) tests
└── openapi/            # generated/maintained API contracts
```
Each module exposes a single `public` interface file; other modules may import only that.

## Cross-cutting
- **Errors:** typed domain/application errors → stable codes → HTTP mapping in one place; no stack traces to clients.
- **Validation:** at the http boundary (schema) and invariants in domain.
- **Logging:** structured JSON, correlation id, redaction of secrets/tokens/passwords.
- **Config:** env vars + secret manager; fail fast on missing secrets at startup.
- **Events:** domain events in-process; integration events via transactional outbox → queue; consumers idempotent; versioned names (`identity.user_registered.v1`).
- **Jobs:** outbox relay, email delivery, reminders, payment reconciliation, subscription expiry, usage aggregation, retention purges. Retries with backoff + dead-letter.
- **Tests:** per [testing strategy](../14-testing/testing-strategy.md).

## Blood-specific facts (Verified existence only; maturity unverified)
`http` router/client derive, WebSocket server, `jwt`, `pg`/`redis`/`kv`, `otel`, `metrics`, `ratelimit`, `schedule`, `std.crypto` argon2/hmac/AEAD. Missing (must be built or replaced by HTTP-based services): OIDC/OAuth client, JWKS cache, SMTP, SCIM. TLS must terminate at a reverse proxy per Blood guidance.
