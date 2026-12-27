# Multi-Tenancy

Status: **Proposed** (ADR-003, PostgreSQL).

## Options
| Option | Pros | Cons |
|---|---|---|
| Shared tables, `tenant_id` column + RLS | Simple, cheap, DB-enforced safety net | Needs per-transaction tenant setup; pool discipline |
| Schema per tenant | Better isolation | Migration fan-out |
| Database per tenant | Strongest isolation | Ops and connection cost |
| Hybrid | Large/regulated tenants get a dedicated DB | Complexity |

**Recommendation:** shared tables with mandatory `tenant_id`, enforced by (1) a repository layer that requires a `TenantContext` and (2) PostgreSQL Row-Level Security keyed on `current_setting('app.tenant_id')` set with `SET LOCAL` per transaction. The API's DB role is not the table owner and lacks `BYPASSRLS`. The data-access port allows routing enterprise tenants to a dedicated database later.

## Model
- Every user has a personal tenant (`type: personal`) plus 0..n organization tenants. Organization == tenant.
- Tenant context = `(userId, organizationId)` resolved from the route/header and **verified against `memberships`** on every request; client-supplied tenant ids are untrusted (ORG-FR-001).
- Identity data is **global** (users are cross-tenant); content and config are tenant-scoped.
- Platform admin access to tenant data is denied by default; support access uses a separate audited DB role and a time-boxed grant.
- Quotas and billing attach to the tenant (`billing` module).

## Isolation rules
1. Every tenant table has `tenant_id` as the leading column of composite indexes and an RLS policy (`using` and `with check`).
2. Repositories take a `TenantContext`; a query without it fails (arch test + integration test attempting cross-tenant reads/writes).
3. Search, AI retrieval and file access apply the same permission filter as the primary API.
4. Background jobs carry `tenant_id` explicitly and set it per transaction.
5. Settings are transaction-scoped only (`SET LOCAL`), never session-level, because connections are pooled. Verify in the Phase 0 spike that Blood's pool/transaction API supports this and that any external pooler runs in a compatible mode.
6. Per-tenant encryption keys are an option for the hybrid tier (**Unresolved**).

## Invitations & switching
Invitation = signed one-time token + `invitations` row (email, role, expiry). Accepting requires authentication; the accepting user must verify control of the invited email or be the intended account. Org switching changes only the active tenant context; sessions are global.
