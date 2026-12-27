-- Identity schema (docs/05-identity-and-access/identity-data-model.md). PostgreSQL 16+.
create extension if not exists citext;
create schema if not exists identity;

do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'ksocial_app') then
    create role ksocial_app nologin;
  end if;
end $$;

create table identity.users (
  id uuid primary key,
  status text not null check (status in ('pending_verification','active','suspended','deleted')),
  primary_email citext not null,
  email_verified_at timestamptz,
  display_name text not null,
  locale text not null default 'vi',
  security jsonb not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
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
  provider_key text not null,
  issuer text not null,
  subject text not null,
  organization_id uuid,
  email citext,
  email_verified boolean not null default false,
  display_name text,
  assurance jsonb,
  status text not null default 'active' check (status in ('active','disabled')),
  linked_at timestamptz not null default now(),
  last_login_at timestamptz,
  constraint external_identity_uq unique (issuer, subject)
);
create index external_identities_user_idx on identity.external_identities (user_id, status);

create table identity.authentication_transactions (
  id uuid primary key,
  purpose text not null check (purpose in ('login','link','test')),
  provider_key text not null,
  user_id uuid,
  state_hash bytea not null unique,
  nonce text not null,
  code_verifier_enc bytea not null,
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
  auth_method text not null,
  auth_time timestamptz not null,
  amr text[] not null default '{}',
  ip_hash bytea,
  user_agent text,
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  absolute_expires_at timestamptz not null,
  revoked_at timestamptz,
  revoked_reason text
);
create index sessions_user_active_idx on identity.sessions (user_id) where revoked_at is null;

create table identity.refresh_token_families (
  id uuid primary key,
  session_id uuid not null references identity.sessions(id) on delete cascade,
  current_token_hash bytea not null,
  previous_token_hashes bytea[] not null default '{}',
  rotated_at timestamptz not null default now(),
  revoked_at timestamptz
);

create table identity.recovery_tokens (
  id uuid primary key,
  user_id uuid not null references identity.users(id) on delete cascade,
  purpose text not null check (purpose in ('verify_email','reset_password')),
  token_hash bytea not null unique,
  expires_at timestamptz not null,
  used_at timestamptz
);

create table identity.login_attempts (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  identifier_hash bytea not null,
  ip_hash bytea,
  result text not null,
  reason text
);
create index login_attempts_at_idx on identity.login_attempts (at);

create table identity.authentication_audit_events (
  id bigint generated always as identity,
  at timestamptz not null default now(),
  type text not null,
  result text not null,
  reason text,
  user_id uuid,
  organization_id uuid,
  provider_key text,
  ip_hash bytea,
  user_agent text,
  correlation_id text,
  actor_id uuid,
  detail jsonb,
  primary key (id, at)
) partition by range (at);
create table identity.authentication_audit_events_default partition of identity.authentication_audit_events default;

grant usage on schema identity to ksocial_app;
grant select, insert, update, delete on all tables in schema identity to ksocial_app;
revoke update, delete on identity.authentication_audit_events from ksocial_app;
revoke update, delete on identity.authentication_audit_events_default from ksocial_app;
