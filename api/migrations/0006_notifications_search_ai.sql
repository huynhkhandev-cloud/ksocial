-- Notifications, Search (tsvector), and AI Platform schemas with RLS.
create schema if not exists notifications;
create schema if not exists ai;

create table notifications.notifications (
  id uuid primary key,
  tenant_id uuid not null,
  user_id uuid not null,
  kind text not null,
  title text not null,
  body text not null,
  resource_type text,
  resource_id uuid,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create index notifications_user_idx on notifications.notifications (tenant_id, user_id, created_at desc);

create table notifications.delivery_attempts (
  id uuid primary key,
  tenant_id uuid not null,
  notification_id uuid not null references notifications.notifications(id) on delete cascade,
  channel text not null check (channel in ('in_app','email','push')),
  status text not null check (status in ('pending','sent','failed','dead_letter')),
  attempt_number integer not null default 1,
  error_message text,
  attempted_at timestamptz not null default now()
);
create index delivery_attempts_idx on notifications.delivery_attempts (tenant_id, notification_id);

-- AI platform
create table ai.ai_providers (
  id uuid primary key,
  key text not null unique,
  display_name text not null,
  base_url text not null,
  api_key_enc bytea not null,
  status text not null default 'active' check (status in ('active','disabled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table ai.ai_models (
  id uuid primary key,
  provider_id uuid not null references ai.ai_providers(id) on delete cascade,
  model_id text not null,
  display_name text not null,
  capabilities text[] not null default '{chat}',
  context_limit integer not null default 128000,
  input_cost_per_million numeric(12,6) not null default 0,
  output_cost_per_million numeric(12,6) not null default 0,
  cached_cost_per_million numeric(12,6) not null default 0,
  fallback_model_id text,
  status text not null default 'active' check (status in ('active','disabled')),
  constraint ai_model_provider_uq unique (provider_id, model_id)
);

create table ai.ai_quotas (
  tenant_id uuid primary key,
  monthly_token_limit bigint not null default 100000,
  reserved_tokens bigint not null default 0,
  used_tokens bigint not null default 0,
  period_start_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table ai.ai_usage_events (
  id uuid primary key,
  tenant_id uuid not null,
  user_id uuid not null,
  request_id text not null unique,
  model_id text not null,
  input_tokens bigint not null default 0,
  output_tokens bigint not null default 0,
  cached_tokens bigint not null default 0,
  cost_estimate numeric(14,6) not null default 0,
  currency text not null default 'USD',
  status text not null check (status in ('reserved','completed','failed')),
  created_at timestamptz not null default now()
);
create index ai_usage_tenant_idx on ai.ai_usage_events (tenant_id, created_at desc);

create table ai.knowledge_documents (
  id uuid primary key,
  tenant_id uuid not null,
  owner_user_id uuid not null,
  visibility text not null default 'organization' check (visibility in ('organization','conversation','private')),
  scope_resource_id uuid,
  title text not null,
  content text not null,
  search_vector tsvector generated always as (to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(content,''))) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index knowledge_docs_tenant_idx on ai.knowledge_documents (tenant_id, created_at desc);
create index knowledge_docs_fts_idx on ai.knowledge_documents using gin (search_vector);

create table ai.embeddings (
  id uuid primary key,
  tenant_id uuid not null,
  document_id uuid not null references ai.knowledge_documents(id) on delete cascade,
  chunk_index integer not null,
  chunk_text text not null,
  embedding_json jsonb not null default '[]',
  created_at timestamptz not null default now()
);
create index embeddings_tenant_doc_idx on ai.embeddings (tenant_id, document_id, chunk_index);

-- RLS
alter table notifications.notifications enable row level security;
alter table notifications.notifications force row level security;
create policy notifications_tenant_isolation on notifications.notifications
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table notifications.delivery_attempts enable row level security;
alter table notifications.delivery_attempts force row level security;
create policy delivery_attempts_tenant_isolation on notifications.delivery_attempts
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table ai.ai_quotas enable row level security;
alter table ai.ai_quotas force row level security;
create policy ai_quotas_tenant_isolation on ai.ai_quotas
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table ai.ai_usage_events enable row level security;
alter table ai.ai_usage_events force row level security;
create policy ai_usage_tenant_isolation on ai.ai_usage_events
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table ai.knowledge_documents enable row level security;
alter table ai.knowledge_documents force row level security;
create policy knowledge_docs_tenant_isolation on ai.knowledge_documents
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table ai.embeddings enable row level security;
alter table ai.embeddings force row level security;
create policy embeddings_tenant_isolation on ai.embeddings
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

grant usage on schema notifications, ai to ksocial_app;
grant select, insert, update, delete on all tables in schema notifications to ksocial_app;
grant select, insert, update, delete on all tables in schema ai to ksocial_app;
