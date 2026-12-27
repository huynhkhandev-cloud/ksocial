-- Organizations & Authorization schemas with PostgreSQL Row-Level Security (ADR-003).
create schema if not exists organizations;
create schema if not exists "authorization";

create table organizations.organizations (
  id uuid primary key,
  slug text not null unique,
  name text not null,
  kind text not null check (kind in ('personal','organization')),
  status text not null default 'active' check (status in ('active','suspended','deleted')),
  owner_user_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table organizations.memberships (
  id uuid primary key,
  tenant_id uuid not null references organizations.organizations(id) on delete cascade,
  user_id uuid not null,
  role text not null check (role in ('owner','admin','member','guest')),
  status text not null default 'active' check (status in ('active','suspended','removed')),
  joined_via text not null default 'created' check (joined_via in ('created','invitation','jit','admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint memberships_tenant_user_uq unique (tenant_id, user_id)
);
create index memberships_tenant_idx on organizations.memberships (tenant_id, status);
create index memberships_user_idx on organizations.memberships (user_id, status);

create table organizations.invitations (
  id uuid primary key,
  tenant_id uuid not null references organizations.organizations(id) on delete cascade,
  email citext not null,
  role text not null check (role in ('admin','member','guest')),
  token_hash bytea not null unique,
  invited_by_user_id uuid not null,
  status text not null default 'pending' check (status in ('pending','accepted','revoked','expired')),
  expires_at timestamptz not null,
  accepted_by_user_id uuid,
  accepted_at timestamptz,
  created_at timestamptz not null default now()
);
create index invitations_tenant_idx on organizations.invitations (tenant_id, status, expires_at);

create table organizations.organization_domains (
  id uuid primary key,
  tenant_id uuid not null references organizations.organizations(id) on delete cascade,
  domain citext not null,
  txt_token text not null,
  verified_at timestamptz,
  created_at timestamptz not null default now()
);
create unique index org_domains_verified_uq on organizations.organization_domains (domain)
  where verified_at is not null;
create index org_domains_tenant_idx on organizations.organization_domains (tenant_id, domain);

create table organizations.organization_identity_providers (
  id uuid primary key,
  tenant_id uuid not null references organizations.organizations(id) on delete cascade,
  name text not null,
  issuer text not null,
  client_id text not null,
  client_secret_enc bytea not null,
  secret_last4 text not null,
  endpoints jsonb not null default '{}',
  scopes text[] not null default '{openid,profile,email}',
  claim_mapping jsonb not null default '{}',
  allowed_algorithms text[] not null default '{RS256}',
  redirect_uri text not null,
  jit jsonb not null default '{"enabled":false,"defaultRole":"member"}',
  last_test_ok_at timestamptz,
  status text not null default 'draft' check (status in ('draft','active','disabled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint org_idp_uq unique (tenant_id, issuer, client_id)
);
create index org_idp_tenant_idx on organizations.organization_identity_providers (tenant_id, status);

create table organizations.organization_login_policies (
  tenant_id uuid primary key references organizations.organizations(id) on delete cascade,
  allowed_methods text[] not null default '{password,google,kauth,org_oidc}',
  enforce_sso boolean not null default false,
  sso_fallback text not null default 'owners_only' check (sso_fallback in ('none','owners_only')),
  sso_reauth_window_seconds integer not null default 3600,
  updated_at timestamptz not null default now()
);

create table organizations.outbox_events (
  id uuid primary key,
  event_type text not null,
  aggregate_id uuid not null,
  tenant_id uuid not null,
  payload jsonb not null,
  attempts integer not null default 0,
  status text not null default 'pending' check (status in ('pending','processing','delivered','dead_letter')),
  next_attempt_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

-- Authorization schema
create table "authorization".roles (
  id uuid primary key,
  tenant_id uuid,
  scope text not null check (scope in ('platform','organization','workspace','team')),
  name text not null,
  description text not null default '',
  is_system boolean not null default false,
  created_at timestamptz not null default now(),
  constraint roles_scope_name_uq unique (tenant_id, scope, name)
);

create table "authorization".role_permissions (
  role_id uuid not null references "authorization".roles(id) on delete cascade,
  permission text not null,
  primary key (role_id, permission)
);

create table "authorization".role_assignments (
  id uuid primary key,
  tenant_id uuid,
  user_id uuid not null,
  role_id uuid not null references "authorization".roles(id) on delete cascade,
  scope_id uuid,
  granted_by uuid,
  expires_at timestamptz,
  created_at timestamptz not null default now()
);
create index role_assignments_lookup_idx on "authorization".role_assignments (tenant_id, user_id);

-- Row-Level Security for tenant-scoped organization tables
alter table organizations.memberships enable row level security;
alter table organizations.memberships force row level security;
create policy memberships_tenant_isolation on organizations.memberships
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table organizations.invitations enable row level security;
alter table organizations.invitations force row level security;
create policy invitations_tenant_isolation on organizations.invitations
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table organizations.organization_domains enable row level security;
alter table organizations.organization_domains force row level security;
create policy org_domains_tenant_isolation on organizations.organization_domains
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table organizations.organization_identity_providers enable row level security;
alter table organizations.organization_identity_providers force row level security;
create policy org_idp_tenant_isolation on organizations.organization_identity_providers
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table organizations.organization_login_policies enable row level security;
alter table organizations.organization_login_policies force row level security;
create policy org_login_policy_tenant_isolation on organizations.organization_login_policies
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

grant usage on schema organizations to ksocial_app;
grant select, insert, update, delete on all tables in schema organizations to ksocial_app;
grant usage on schema "authorization" to ksocial_app;
grant select, insert, update, delete on all tables in schema "authorization" to ksocial_app;
