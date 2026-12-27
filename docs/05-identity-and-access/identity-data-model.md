# Identity Data Model (PostgreSQL)

Status: **Proposed** (ADR-002: Blood + PostgreSQL). Nothing exists yet. Owner module: `identity`; `organization_identity_providers` is owned by `organizations`. No other module reads these tables directly — they call the identity application API. Schema `identity` (and `organizations`) separate per module; each module's DB role gets privileges only on its own schema.

Conventions: `id uuid` (UUIDv7, generated in the application; `pkg/pg` has UUID codecs), `timestamptz` in UTC, `created_at/updated_at`, status via `text` + `CHECK`. Emails use `citext` or a lowercase `*_normalized` column. Tokens and secrets are never stored in plaintext.

| Table | Purpose | Tenant scope |
|---|---|---|
| `identity.users` | Internal account (embeds 1:1 security flags) | global |
| `identity.user_credentials` | Password hash, 1:1 with user; separate table for privilege isolation | global |
| `identity.user_factors` | TOTP / WebAuthn / recovery codes (future) | global |
| `identity.external_identities` | `(issuer, subject)` → user | global (org-issued rows carry `organization_id`) |
| `identity.identity_providers` | Global providers (google, kauth) | platform |
| `organizations.organization_identity_providers` | Org OIDC config | `organization_id` |
| `identity.authentication_transactions` | One-time state/nonce/PKCE records | global, short-lived |
| `identity.sessions` | Platform sessions | global |
| `identity.refresh_token_families` | Rotation chain + reuse detection | global |
| `identity.login_attempts` | Throttling + forensics | global, 90 d |
| `identity.account_linking_requests` | Link/conflict workflow | global |
| `identity.recovery_tokens` | Email-verify / password-reset tokens (hashed) | global, short-lived |
| `identity.authentication_audit_events` | Append-only security log | global (+ `organization_id`) |

`SecuritySettings` is columns/`jsonb` on `users`, not a table. `AuthenticationSessions` is `sessions`.

## DDL (illustrative; migrations are authoritative once written)
```sql
create extension if not exists citext;

create table identity.users (
  id uuid primary key,
  status text not null check (status in ('pending_verification','active','suspended','deleted')),
  primary_email citext not null,
  email_verified_at timestamptz,
  display_name text not null,
  locale text not null default 'vi',
  security jsonb not null default '{}',           -- mfa flags, counters; no secrets
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
-- uniqueness only for verified primary emails
create unique index users_verified_email_uq on identity.users (primary_email)
  where email_verified_at is not null and status <> 'deleted';

create table identity.user_credentials (
  user_id uuid primary key references identity.users(id) on delete cascade,
  algorithm text not null check (algorithm = 'argon2id'),
  params jsonb not null,
  hash text not null,
  changed_at timestamptz not null default now(),
  must_change boolean not null default false
);

create table identity.external_identities (
  id uuid primary key,
  user_id uuid not null references identity.users(id),
  provider_key text not null,                        -- google | kauth | org:<orgId>:<providerId>
  issuer text not null,
  subject text not null,
  organization_id uuid,
  email citext,
  email_verified boolean not null default false,
  display_name text,
  assurance jsonb,                                   -- acr/amr summary
  status text not null default 'active' check (status in ('active','disabled')),
  linked_at timestamptz not null default now(),
  last_login_at timestamptz,
  constraint external_identity_uq unique (issuer, subject)   -- one external identity <-> one user, platform-wide
);
create index external_identities_user_idx on identity.external_identities (user_id, status);

create table identity.authentication_transactions (
  id uuid primary key,
  purpose text not null check (purpose in ('login','link','test')),
  provider_key text not null,
  user_id uuid,                                      -- set for purpose=link
  state_hash bytea not null unique,
  nonce text not null,
  code_verifier_enc bytea not null,                  -- envelope-encrypted
  redirect_uri text not null,
  return_to text,
  browser_binding_hash bytea not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null,
  consumed_at timestamptz
);
create index auth_tx_expiry_idx on identity.authentication_transactions (expires_at);

create table identity.sessions (
  id uuid primary key,
  user_id uuid not null references identity.users(id),
  family_id uuid not null,
  audience text not null check (audience in ('app','console')),
  auth_method text not null, auth_time timestamptz not null, amr text[] not null default '{}',
  ip_hash bytea, user_agent text,
  created_at timestamptz not null default now(), last_seen_at timestamptz not null default now(),
  absolute_expires_at timestamptz not null,
  revoked_at timestamptz, revoked_reason text
);
create index sessions_user_active_idx on identity.sessions (user_id) where revoked_at is null;

create table identity.refresh_token_families (
  id uuid primary key,
  session_id uuid not null references identity.sessions(id) on delete cascade,
  current_token_hash bytea not null,
  previous_token_hashes bytea[] not null default '{}',   -- bounded by application (N most recent)
  rotated_at timestamptz not null default now(),
  revoked_at timestamptz
);

create table identity.authentication_audit_events (
  id bigint generated always as identity,
  at timestamptz not null default now(),
  type text not null, result text not null, reason text,
  user_id uuid, organization_id uuid, provider_key text,
  ip_hash bytea, user_agent text, correlation_id text, actor_id uuid, detail jsonb,
  primary key (id, at)
) partition by range (at);                              -- monthly partitions; drop by retention
revoke update, delete on identity.authentication_audit_events from app_role;   -- append-only
```
Other tables follow the same pattern: `identity_providers(key pk, protocol, issuer, client_id, client_secret_enc, status, …)`, `organizations.organization_identity_providers(id, organization_id, issuer, client_id, client_secret_enc, endpoints jsonb, scopes text[], claim_mapping jsonb, allowed_algorithms text[], jit jsonb, status, unique(organization_id, issuer, client_id))` plus `organization_domains(domain unique where verified_at is not null, organization_id, verified_at)` so a verified domain belongs to exactly one organization; `login_attempts`, `recovery_tokens(token_hash unique, user_id, purpose, expires_at, used_at)`, `account_linking_requests`, `user_factors`.

## Behavioural rules implemented in the database
- **Atomic single-use consumption:** `update identity.authentication_transactions set consumed_at = now() where state_hash = $1 and consumed_at is null and expires_at > now() returning *` — zero rows ⇒ reject (replay, expiry).
- **Link conflicts:** insert into `external_identities` and map SQLSTATE `23505` (`is_unique`) on `external_identity_uq` to `identity_already_linked`.
- **Last-method protection:** unlink runs in one transaction that locks the user row (`select … for update`) before counting remaining usable methods, preventing two concurrent unlinks from removing the final method.
- **Refresh rotation:** `update … where id = $1 and current_token_hash = $2 returning` — if no row matches but the hash is in `previous_token_hashes`, revoke the family (reuse detected).
- **Expiry cleanup:** no TTL indexes in PostgreSQL; a scheduled job (`pkg/schedule` or external cron) deletes expired transactions/tokens and drops old audit partitions.
- **Privilege isolation:** `user_credentials`, `recovery_tokens` and `*_secret_enc` columns are readable only by the identity DB role; console/reporting roles get views that exclude them.

## Token storage policy
Refresh and recovery tokens: SHA-256 of a CSPRNG value. Client secrets and PKCE verifiers: application-level envelope encryption (key id stored alongside ciphertext; master key from a secret manager). External provider tokens (access/refresh/ID): **not stored**. If a product need arises, use a separate table, envelope-encrypted, restricted role, TTL job.

## Retention (defaults — **Unresolved**, legal review pending)
Transactions: 1 day after expiry. Login attempts: 90 days. Audit events: 13 months. Sessions: 30 days after revocation/expiry. Soft-deleted users: purge window per privacy policy.
