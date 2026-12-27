# ADR-003: PostgreSQL tenancy strategy

- **Status:** Proposed (updated 2026-12-27 after ADR-002 chose PostgreSQL)

## Context
Individual and organization tenants; need isolation, affordable operations and a path for enterprise customers.

## Decision
Shared schema, `tenant_id` column on every tenant-owned table, with **PostgreSQL Row-Level Security** as defense in depth: each request transaction runs `SET LOCAL app.tenant_id = …` and RLS policies compare `tenant_id` to it. The application role used by the API is not the table owner and has no `BYPASSRLS`. Identity tables are global (not tenant-scoped). Enterprise tier may later move to a dedicated database/schema (hybrid) behind the same repository ports.

## Alternatives
Schema per tenant (migration fan-out cost); database per tenant (connection and ops cost); application-only filtering (no safety net).

## Advantages
Low cost; database-enforced isolation catches repository bugs; simple analytics for the platform.

## Disadvantages
RLS adds query-planning care and per-transaction setup; requires connection-pool discipline (`SET LOCAL` only inside a transaction, never session-level on pooled connections); platform/support access must use a separate audited role.

## Consequences
Every tenant table: `tenant_id uuid not null` as leading index column; integration tests attempt cross-tenant reads and must fail; `pkg/pg` transaction scope must be verified to support `SET LOCAL` reliably (spike).

## References
[multi-tenancy](../../04-architecture/multi-tenancy.md)
