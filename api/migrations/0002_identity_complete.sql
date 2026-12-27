-- Identity complete tables + transactional outbox (docs/05-identity-and-access/identity-data-model.md).
create table if not exists identity.identity_providers (
  key text primary key,
  protocol text not null default 'oidc' check (protocol in ('oidc','saml','webauthn')),
  display_name text not null,
  issuer text not null,
  client_id text not null,
  client_secret_enc bytea,
  authorization_endpoint text not null,
  token_endpoint text not null,
  jwks_uri text not null,
  userinfo_endpoint text,
  end_session_endpoint text,
  scopes text[] not null default '{openid,email,profile}',
  allowed_algorithms text[] not null default '{RS256}',
  supports_iss_param boolean not null default false,
  status text not null default 'active' check (status in ('active','disabled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists identity.user_factors (
  id uuid primary key,
  user_id uuid not null references identity.users(id) on delete cascade,
  kind text not null check (kind in ('totp','webauthn','recovery_code')),
  label text not null,
  secret_enc bytea not null,
  status text not null default 'pending' check (status in ('pending','active','revoked')),
  verified_at timestamptz,
  last_used_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists user_factors_user_idx on identity.user_factors (user_id, status);

create table if not exists identity.account_linking_requests (
  id uuid primary key,
  user_id uuid not null references identity.users(id) on delete cascade,
  provider_key text not null,
  issuer text not null,
  subject text not null,
  status text not null check (status in ('pending','completed','conflict','rejected','expired')),
  reason text,
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);
create index if not exists account_linking_user_idx on identity.account_linking_requests (user_id, created_at desc);

create table if not exists identity.outbox_events (
  id uuid primary key,
  event_type text not null,
  aggregate_id uuid not null,
  tenant_id uuid,
  payload jsonb not null,
  attempts integer not null default 0,
  status text not null default 'pending' check (status in ('pending','processing','delivered','dead_letter')),
  next_attempt_at timestamptz not null default now(),
  last_error text,
  created_at timestamptz not null default now(),
  delivered_at timestamptz
);
create index if not exists identity_outbox_pending_idx on identity.outbox_events (status, next_attempt_at)
  where status in ('pending','processing');

grant select, insert, update, delete on identity.identity_providers to ksocial_app;
grant select, insert, update, delete on identity.user_factors to ksocial_app;
grant select, insert, update, delete on identity.account_linking_requests to ksocial_app;
grant select, insert, update, delete on identity.outbox_events to ksocial_app;
