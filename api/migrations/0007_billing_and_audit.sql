-- Billing (SePay), Cross-Domain Audit (append-only), and Platform Admin schemas.
create schema if not exists billing;
create schema if not exists audit;
create schema if not exists platform_admin;

create table billing.plans (
  id uuid primary key,
  code text not null unique,
  name text not null,
  version integer not null default 1,
  price_amount numeric(18,2) not null check (price_amount >= 0),
  currency text not null default 'VND',
  billing_interval text not null default 'monthly' check (billing_interval in ('monthly','yearly')),
  max_seats integer not null default 5,
  max_storage_mb integer not null default 1024,
  monthly_ai_tokens bigint not null default 100000,
  sso_enabled boolean not null default false,
  status text not null default 'active' check (status in ('active','archived')),
  created_at timestamptz not null default now()
);

create table billing.subscriptions (
  id uuid primary key,
  tenant_id uuid not null unique,
  plan_id uuid not null references billing.plans(id),
  pending_plan_id uuid references billing.plans(id),
  status text not null check (status in ('trialing','active','past_due','canceled','expired')),
  current_period_start timestamptz not null default now(),
  current_period_end timestamptz not null,
  canceled_at timestamptz,
  updated_at timestamptz not null default now()
);
create index subscriptions_tenant_idx on billing.subscriptions (tenant_id, status);

create table billing.invoices (
  id uuid primary key,
  tenant_id uuid not null,
  subscription_id uuid not null references billing.subscriptions(id),
  payment_code text not null unique,
  amount numeric(18,2) not null check (amount >= 0),
  currency text not null default 'VND',
  status text not null check (status in ('open','paid','void','uncollectible')),
  due_at timestamptz not null,
  paid_at timestamptz,
  created_at timestamptz not null default now()
);
create index invoices_tenant_idx on billing.invoices (tenant_id, created_at desc);

create table billing.payments (
  id uuid primary key,
  tenant_id uuid not null,
  invoice_id uuid not null references billing.invoices(id),
  sepay_event_id bigint unique,
  amount numeric(18,2) not null check (amount > 0),
  currency text not null default 'VND',
  gateway text not null default 'sepay',
  reference_code text not null default '',
  status text not null check (status in ('paid','refunded')),
  paid_at timestamptz not null default now()
);
create index payments_tenant_idx on billing.payments (tenant_id, paid_at desc);

create table billing.webhook_events (
  id uuid primary key,
  provider text not null default 'sepay',
  external_event_id bigint not null unique,
  payload jsonb not null,
  outcome text not null check (outcome in ('matched','reconciliation','ignored_outbound','duplicate')),
  received_at timestamptz not null default now()
);

create table billing.reconciliation_queue (
  id uuid primary key,
  sepay_event_id bigint not null unique,
  payment_code text,
  expected_amount numeric(18,2),
  received_amount numeric(18,2) not null,
  reason text not null check (reason in ('unknown_code','underpayment','overpayment','invoice_not_open','ambiguous_match')),
  status text not null default 'open' check (status in ('open','resolved','refunded')),
  resolved_by uuid,
  resolution_note text,
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

create table billing.usage_counters (
  tenant_id uuid not null,
  metric text not null,
  period_key text not null,
  value bigint not null default 0,
  updated_at timestamptz not null default now(),
  primary key (tenant_id, metric, period_key)
);

-- Cross-domain append-only audit log
create table audit.audit_logs (
  id bigint generated always as identity,
  at timestamptz not null default now(),
  tenant_id uuid,
  actor_id uuid,
  action text not null,
  resource_type text not null,
  resource_id text,
  result text not null,
  reason text,
  correlation_id text,
  ip_hash bytea,
  detail jsonb not null default '{}',
  primary key (id, at)
) partition by range (at);
create table audit.audit_logs_default partition of audit.audit_logs default;
create index audit_logs_tenant_idx on audit.audit_logs (tenant_id, at desc);

-- Platform admin tables
create table platform_admin.feature_flags (
  key text primary key,
  enabled boolean not null default false,
  description text not null default '',
  rollout_percent integer not null default 0 check (rollout_percent >= 0 and rollout_percent <= 100),
  updated_by uuid,
  updated_at timestamptz not null default now()
);

create table platform_admin.support_grants (
  id uuid primary key,
  tenant_id uuid not null,
  platform_admin_id uuid not null,
  approved_by_user_id uuid not null,
  reason text not null,
  expires_at timestamptz not null,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);

-- RLS for tenant-scoped billing tables
alter table billing.subscriptions enable row level security;
alter table billing.subscriptions force row level security;
create policy subscriptions_tenant_isolation on billing.subscriptions
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table billing.invoices enable row level security;
alter table billing.invoices force row level security;
create policy invoices_tenant_isolation on billing.invoices
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table billing.payments enable row level security;
alter table billing.payments force row level security;
create policy payments_tenant_isolation on billing.payments
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table billing.usage_counters enable row level security;
alter table billing.usage_counters force row level security;
create policy usage_counters_tenant_isolation on billing.usage_counters
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

grant usage on schema billing, audit, platform_admin to ksocial_app;
grant select, insert, update, delete on all tables in schema billing to ksocial_app;
grant select, insert on audit.audit_logs to ksocial_app;
grant select, insert on audit.audit_logs_default to ksocial_app;
revoke update, delete on audit.audit_logs from ksocial_app;
revoke update, delete on audit.audit_logs_default from ksocial_app;
grant select, insert, update, delete on all tables in schema platform_admin to ksocial_app;
