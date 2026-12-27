# PostgreSQL Architecture

Status: **Proposed** (ADR-002, ADR-003). Replaces the earlier MongoDB plan. Access through Blood `pkg/pg` / `pkg/sql` (capabilities and limits: [ADR-002](../18-decisions/adr/adr-002-backend-language-and-database-feasibility.md)).

## Standards
- One schema per owning module (`identity`, `organizations`, `authorization`, `messaging`, `meetings`, `files`, `notifications`, `ai`, `billing`, `audit`). A module's DB role can only touch its own schema; cross-module reads go through application APIs or events.
- Primary keys: UUIDv7 (time-ordered, index-friendly). Money: `numeric` with currency code (never float). Timestamps: `timestamptz`.
- Constraints in the database: `NOT NULL`, `CHECK` for enums, `UNIQUE`, foreign keys within a module (cross-module references are ids without FK, validated by the application).
- Tenant tables: `tenant_id uuid not null`, leading column of composite indexes, protected by RLS ([multi-tenancy](../04-architecture/multi-tenancy.md)).
- Migrations: versioned SQL files under `api/migrations`, applied by a controlled step (`pkg/sql/migrate.blood` exists; production-readiness unverified → spike). Expand/contract for zero-downtime changes. No application role runs DDL.
- Transactions: default `READ COMMITTED`; use `SERIALIZABLE`/row locks only where documented (e.g., unlink-last-method, billing state transitions); retry on SQLSTATE serialization/deadlock (`is_serialization_failure`, `is_deadlock`).
- Transactional outbox table per module (`outbox_events`), relayed by workers using `FOR UPDATE SKIP LOCKED`. `LISTEN/NOTIFY` may wake the relay but is not a delivery guarantee.
- High-volume append tables (`messages`, audit events) are range-partitioned by time; messages additionally carry `(conversation_id, seq)` unique.
- Flexible attributes use `jsonb` sparingly (claim mappings, provider endpoints); anything queried or constrained gets real columns.
- Search: start with PostgreSQL full-text (`tsvector`); `pgvector` for embeddings is an option for RAG (extension availability on the chosen host and `pkg/pg` type support for `vector` — **Unresolved**; custom type would need text-format handling).

## Operations
Managed or self-hosted PostgreSQL 16+ (**Unresolved**), primary + streaming replica, PITR backups with restore drills, connection pooling (`pkg/sql/pg` pool; PgBouncer in transaction mode is **incompatible** with session state and with `SET LOCAL` unless inside a transaction — design uses transaction-scoped settings only; prepared-statement cache behaviour behind PgBouncer must be tested).
Network: keep the database on a private network. `pkg/pg` TLS is Blood's own unaudited TLS 1.3 and `dial_tcp` is IPv4-only; if encryption in transit is required, evaluate a vetted TLS tunnel/sidecar or an audited path (**risk R1**).
Encryption at rest via storage/volume or provider; column-level envelope encryption for secrets.

## Catalog (owner → tables), field-level specs pending
identity: see [identity-data-model](../05-identity-and-access/identity-data-model.md). organizations: organizations, memberships, invitations, organization_domains, organization_identity_providers. authorization: roles, role_permissions, role_assignments. messaging: conversations, conversation_members, messages, reactions, read_markers. meetings: meetings, calendar_events, attendees. files: files, file_links. notifications: notifications, delivery_attempts. ai: ai_providers, ai_models, ai_usage_events, knowledge_documents, embeddings. billing: plans, subscriptions, invoices, payments, webhook_events (unique on SePay `id`), usage_counters. audit: audit_logs.

Field-level schemas for non-identity tables are **Unresolved**.
