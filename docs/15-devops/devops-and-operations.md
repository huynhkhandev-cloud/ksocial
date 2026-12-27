# DevOps and Operations

Status: **Proposed.** No CI, containers or infrastructure exist. Hosting, cloud and budget are **Unresolved**; this document is provider-neutral. Blood-specific build and deploy behaviour is unverified and belongs to the Phase 0 spike.

## Environments
| Env | Purpose | Data | Providers |
|---|---|---|---|
| local | Developer machines | Seed/fixture data only | Fake OIDC issuer, SePay simulator, mock AI |
| ci | Ephemeral per pipeline | Fresh containers | Fakes only |
| staging | Pre-release, production-like | Synthetic | Google/KAuth **staging or test clients**, SePay test webhook |
| production | Live | Real | Production clients |
Rules: separate OIDC clients, redirect URIs, secrets, databases and encryption keys per environment; no production data in lower environments; staging hostnames carry a `staging` label.

## Configuration and secrets
Twelve-factor env vars; secrets from a secret manager (never committed). A committed `.env.example` lists names only. Startup fails fast on missing or malformed secrets. Rotation runbooks for: OIDC client secrets, session signing keys, envelope-encryption master key, SePay webhook key, database credentials. Signing and encryption keys carry a `kid` so two versions overlap during rotation.

## CI pipeline (per pull request)
1. Lint and format (frontends: unified ESLint or oxlint choice, see GAP-004; backend: Blood formatter/checker as available).
2. Typecheck / compile (`tsc -b`, Blood check).
3. Unit and application tests; architecture (dependency-rule) tests.
4. Integration tests against containerized PostgreSQL and Redis with fake providers.
5. Secret scan and dependency/vulnerability scan.
6. Build artifacts; frontend bundle-size and Lighthouse budget check.
7. Contract check: OpenAPI diff, breaking changes require a version bump.
Main branch additionally: build container images, sign them, publish with immutable tags.

## CD
- Deploy to staging automatically on merge; production by manual approval.
- Database migrations run as a separate pre-deploy step using a DDL-capable role; the API role cannot run DDL. Expand/contract: deploy additive migration → deploy code → remove old columns in a later release.
- Strategy: rolling or blue/green with health checks (`/healthz` liveness, `/readyz` readiness including DB). Rollback = redeploy previous image; migrations must be backward compatible for one release.
- Feature flags (managed in `/console`) decouple release from exposure.

## Runtime topology (initial)
Reverse proxy (TLS, HSTS, rate limiting, request size limits; required because Blood advises terminating TLS in front) → API instances → PostgreSQL primary (+ replica) and Redis-compatible store; separate worker process for outbox relay and jobs; object storage; later the realtime gateway and SFU/TURN as separate services. PostgreSQL stays on a private network ([postgresql-architecture](../08-database/postgresql-architecture.md)).

## Observability
- **Logs:** structured JSON, correlation id on every line, redaction filter for passwords, tokens, secrets, authorization headers; central aggregation; audit logs separate from application logs.
- **Metrics:** RED per endpoint, DB pool saturation, outbox lag, job queue depth/failures, WebSocket connections, login success/failure by method and provider, refresh-reuse events, AI token usage and cost, webhook processing results.
- **Traces:** OpenTelemetry through API, DB and outbound provider calls (Blood has `pkg/otel`; maturity unverified).
- **Alerts (initial):** 5xx rate, p95 latency, DB connection exhaustion, replication lag, outbox lag, failed backups, spike in failed logins or `auth.refresh_reuse`, provider error rate, SePay webhook failures, certificate expiry.

## Backup and recovery
PostgreSQL: continuous WAL archiving for point-in-time recovery plus daily base backups, encrypted, stored in a separate account/region; target RPO ≤ 15 min and RTO ≤ 8 h (Pilot) / ≤ 4 h (Launch) ([NFR-REL-002](../03-product-requirements/non-functional-requirements.md)). Restore drill each quarter with a written result. Object storage versioning on. Key backups handled separately from data backups; losing the envelope-encryption master key makes secrets unrecoverable, so it needs its own escrow procedure.

## Disaster recovery
Runbook covers: database loss, region outage, credential leak, provider compromise (disable provider, revoke its sessions), bad deploy. Initial design is single-region with restorable backups; multi-region is a Phase 8 evaluation.

## Incident response
Severity levels, on-call owner, communication template, post-incident review within five working days. Security incidents: preserve audit evidence, rotate affected secrets, revoke sessions, notify users and regulators as legally required (**legal review pending**).

## Data retention jobs
Scheduled cleanup of expired authentication transactions and tokens, old login attempts, audit partition drops per retention, soft-deleted account purge. Each job is idempotent, logged and alerting on failure.
