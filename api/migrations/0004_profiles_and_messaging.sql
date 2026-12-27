-- Profiles & Messaging schemas with partitioning, sequencing, and RLS.
create schema if not exists profiles;
create schema if not exists messaging;

create table profiles.user_profiles (
  user_id uuid primary key,
  display_name text not null,
  bio text not null default '',
  title text not null default '',
  avatar_file_id uuid,
  locale text not null default 'vi',
  timezone text not null default 'Asia/Ho_Chi_Minh',
  updated_at timestamptz not null default now()
);

create table profiles.user_preferences (
  user_id uuid primary key,
  theme text not null default 'system' check (theme in ('light','dark','system')),
  email_notifications boolean not null default true,
  push_notifications boolean not null default true,
  sound_enabled boolean not null default true,
  updated_at timestamptz not null default now()
);

-- Messaging schema
create table messaging.conversations (
  id uuid primary key,
  tenant_id uuid not null,
  kind text not null check (kind in ('dm','group','channel')),
  name text not null default '',
  topic text not null default '',
  is_private boolean not null default true,
  created_by uuid not null,
  last_seq bigint not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index conversations_tenant_idx on messaging.conversations (tenant_id, updated_at desc);

create table messaging.conversation_members (
  tenant_id uuid not null,
  conversation_id uuid not null references messaging.conversations(id) on delete cascade,
  user_id uuid not null,
  role text not null default 'member' check (role in ('owner','admin','member')),
  joined_at timestamptz not null default now(),
  primary key (tenant_id, conversation_id, user_id)
);
create index conv_members_user_idx on messaging.conversation_members (tenant_id, user_id);

create table messaging.messages (
  id uuid not null,
  tenant_id uuid not null,
  conversation_id uuid not null,
  seq bigint not null,
  sender_id uuid not null,
  client_message_id text,
  body text not null,
  attachment_file_ids uuid[] not null default '{}',
  edited_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  primary key (id, created_at)
) partition by range (created_at);
create table messaging.messages_default partition of messaging.messages default;
create index messages_tenant_conv_seq_idx on messaging.messages (tenant_id, conversation_id, seq);
create index messages_dedupe_idx on messaging.messages (tenant_id, conversation_id, sender_id, client_message_id)
  where client_message_id is not null;

create table messaging.reactions (
  tenant_id uuid not null,
  conversation_id uuid not null,
  message_id uuid not null,
  user_id uuid not null,
  emoji text not null,
  created_at timestamptz not null default now(),
  primary key (tenant_id, message_id, user_id, emoji)
);
create index reactions_tenant_conv_idx on messaging.reactions (tenant_id, conversation_id, message_id);

create table messaging.read_markers (
  tenant_id uuid not null,
  conversation_id uuid not null references messaging.conversations(id) on delete cascade,
  user_id uuid not null,
  last_read_seq bigint not null default 0,
  updated_at timestamptz not null default now(),
  primary key (tenant_id, conversation_id, user_id)
);

-- RLS policies
alter table messaging.conversations enable row level security;
alter table messaging.conversations force row level security;
create policy conversations_tenant_isolation on messaging.conversations
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table messaging.conversation_members enable row level security;
alter table messaging.conversation_members force row level security;
create policy conv_members_tenant_isolation on messaging.conversation_members
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table messaging.messages enable row level security;
alter table messaging.messages force row level security;
create policy messages_tenant_isolation on messaging.messages
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table messaging.reactions enable row level security;
alter table messaging.reactions force row level security;
create policy reactions_tenant_isolation on messaging.reactions
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table messaging.read_markers enable row level security;
alter table messaging.read_markers force row level security;
create policy read_markers_tenant_isolation on messaging.read_markers
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

grant usage on schema profiles to ksocial_app;
grant select, insert, update, delete on all tables in schema profiles to ksocial_app;
grant usage on schema messaging to ksocial_app;
grant select, insert, update, delete on all tables in schema messaging to ksocial_app;
