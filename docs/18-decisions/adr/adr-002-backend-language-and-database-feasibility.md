# ADR-002: Backend language and database (Blood + PostgreSQL)

- **Status:** Accepted by product-owner direction in chat on 2026-12-27 (Blood retained, PostgreSQL replaces MongoDB). Formal sign-off and acceptance of the residual risks below are still required before Phase 1 starts.
- **Date:** 2026-12-27 (supersedes the earlier "Proposed" version, which listed options A–E)

## Context
The original mandate was Blood + MongoDB. Verified 2026-12-27: Blood is early pre-alpha ("do not use in production"); its cryptography, TLS and `pkg/jwt` are unaudited; no MongoDB/BSON package exists. Blood does ship `pkg/pg`, a PostgreSQL v3 wire-protocol client, and `pkg/sql` (queries, transactions, migrations, pooling).

## Decision
1. Backend language: **Blood**.
2. Primary database: **PostgreSQL** (replaces MongoDB). Redis-compatible store (`pkg/redis`) for cache, rate limiting and pub/sub where needed.
3. All database access sits behind repository ports so the infrastructure layer can change without touching domain/application code.

## Verified facts about `pkg/pg` (README, 2026-12-27)
SCRAM-SHA-256 auth (MD5 rejected); optional TLS 1.3 via `SSLRequest` using Blood's own TLS; extended-query protocol with prepared-statement cache; transactions with isolation options and savepoints; COPY in/out; LISTEN/NOTIFY; typed codecs for JSONB, UUID, timestamptz, numeric, arrays, ranges; SQLSTATE helpers (`is_unique`, `is_serialization_failure`, `is_deadlock`); pipeline mode. `pkg/sql` adds pooling, statement cache, retry, `migrate.blood`, row derive. Limitations: `dial_tcp` is IPv4-only; its crypto and TLS are unaudited; production maturity of pool/migrations is unverified.

## Alternatives
Blood + MongoDB (custom driver); hybrid with an audited Identity service; mature stack + MongoDB; prototype first. Not chosen by the product owner.

## Advantages
Removes the missing-driver blocker; relational integrity (unique, FK, check constraints) suits identity, billing and membership; transactional outbox and row-level security available natively.

## Disadvantages / residual risks (not eliminated by this decision)
- R1 Identity code still depends on unaudited `std.crypto`, `pkg/jwt` and TLS. Mitigation: terminate public TLS at a reverse proxy (Blood's own guidance); keep PostgreSQL on a private network and use TLS from a vetted proxy/sidecar if encryption in transit is required; schedule an independent security review of password hashing, JWT/JWKS validation and the OIDC client before launch; fuzz token parsing.
- R2 No OIDC/OAuth client, JWKS cache, SMTP or SCIM library: must be built in Blood or replaced by HTTP-based providers.
- R3 Breaking changes before Blood 1.0: pin compiler version per project, budget for upgrades, keep adapters thin.
- R4 Small ecosystem/hiring pool. Windows is experimental.
- R5 The "MongoDB required" constraint is dropped; any stakeholder expecting MongoDB must be informed.

## Consequences
Data model rewritten for PostgreSQL ([identity-data-model](../../05-identity-and-access/identity-data-model.md), [postgresql-architecture](../../08-database/postgresql-architecture.md)). ADR-003 updated. Phase 0 reduces to confirming risks R1–R5 and a Blood spike (see roadmap).

## References
[blood-language-assessment](../../06-backend/blood-language-assessment.md); https://github.com/anomalyco/blood/blob/dev/pkg/pg/README.md
