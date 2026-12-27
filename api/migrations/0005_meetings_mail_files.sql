-- Meetings, Mail Integration, and Files schemas with RLS.
create schema if not exists meetings;
create schema if not exists mail;
create schema if not exists files;

-- Meetings & Calendar
create table meetings.meetings (
  id uuid primary key,
  tenant_id uuid not null,
  title text not null,
  description text not null default '',
  host_user_id uuid not null,
  room_name text not null unique,
  status text not null default 'scheduled' check (status in ('scheduled','live','ended','canceled')),
  scheduled_start_at timestamptz not null,
  scheduled_end_at timestamptz not null,
  started_at timestamptz,
  ended_at timestamptz,
  recording_consent_required boolean not null default true,
  allow_screen_share boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index meetings_tenant_idx on meetings.meetings (tenant_id, scheduled_start_at desc);

create table meetings.calendar_events (
  id uuid primary key,
  tenant_id uuid not null,
  organizer_user_id uuid not null,
  meeting_id uuid references meetings.meetings(id) on delete set null,
  title text not null,
  description text not null default '',
  location text not null default '',
  start_at timestamptz not null,
  end_at timestamptz not null,
  external_sync_id text,
  status text not null default 'confirmed' check (status in ('confirmed','tentative','canceled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index calendar_events_tenant_idx on meetings.calendar_events (tenant_id, start_at);

create table meetings.attendees (
  tenant_id uuid not null,
  meeting_id uuid not null references meetings.meetings(id) on delete cascade,
  user_id uuid not null,
  role text not null default 'participant' check (role in ('host','cohost','participant')),
  rsvp text not null default 'pending' check (rsvp in ('pending','accepted','declined','tentative')),
  joined_at timestamptz,
  left_at timestamptz,
  primary key (tenant_id, meeting_id, user_id)
);

-- Mail integration (external mailbox sync; separate consent from sign-in)
create table mail.mail_accounts (
  id uuid primary key,
  tenant_id uuid not null,
  user_id uuid not null,
  provider text not null check (provider in ('gmail','microsoft365','imap')),
  email citext not null,
  credentials_enc bytea not null,
  scopes text[] not null default '{}',
  sync_cursor text not null default '',
  status text not null default 'active' check (status in ('active','revoked','error')),
  last_synced_at timestamptz,
  created_at timestamptz not null default now()
);
create index mail_accounts_tenant_user_idx on mail.mail_accounts (tenant_id, user_id, status);

create table mail.mail_messages (
  id uuid primary key,
  tenant_id uuid not null,
  account_id uuid not null references mail.mail_accounts(id) on delete cascade,
  user_id uuid not null,
  external_id text not null,
  folder text not null default 'inbox',
  from_address text not null,
  to_addresses text[] not null default '{}',
  subject text not null default '',
  snippet text not null default '',
  body_text text not null default '',
  is_read boolean not null default false,
  received_at timestamptz not null default now(),
  constraint mail_msg_ext_uq unique (account_id, external_id)
);
create index mail_messages_tenant_idx on mail.mail_messages (tenant_id, user_id, received_at desc);

create table mail.mail_drafts (
  id uuid primary key,
  tenant_id uuid not null,
  account_id uuid not null references mail.mail_accounts(id) on delete cascade,
  user_id uuid not null,
  to_addresses text[] not null default '{}',
  subject text not null default '',
  body_text text not null default '',
  status text not null default 'draft' check (status in ('draft','sent')),
  sent_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index mail_drafts_tenant_idx on mail.mail_drafts (tenant_id, user_id, updated_at desc);

-- Files & document metadata
create table files.files (
  id uuid primary key,
  tenant_id uuid not null,
  uploader_id uuid not null,
  storage_key text not null unique,
  filename text not null,
  content_type text not null,
  size_bytes bigint not null check (size_bytes >= 0),
  sha256_hex text not null default '',
  upload_status text not null default 'pending' check (upload_status in ('pending','ready','deleted')),
  scan_status text not null default 'pending' check (scan_status in ('pending','clean','infected')),
  created_at timestamptz not null default now()
);
create index files_tenant_idx on files.files (tenant_id, created_at desc);

create table files.file_links (
  id uuid primary key,
  tenant_id uuid not null,
  file_id uuid not null references files.files(id) on delete cascade,
  resource_type text not null check (resource_type in ('conversation','message','meeting','profile','knowledge')),
  resource_id uuid not null,
  created_at timestamptz not null default now()
);
create index file_links_tenant_idx on files.file_links (tenant_id, resource_type, resource_id);

-- RLS policies
alter table meetings.meetings enable row level security;
alter table meetings.meetings force row level security;
create policy meetings_tenant_isolation on meetings.meetings
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table meetings.calendar_events enable row level security;
alter table meetings.calendar_events force row level security;
create policy calendar_tenant_isolation on meetings.calendar_events
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table meetings.attendees enable row level security;
alter table meetings.attendees force row level security;
create policy attendees_tenant_isolation on meetings.attendees
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table mail.mail_accounts enable row level security;
alter table mail.mail_accounts force row level security;
create policy mail_accounts_tenant_isolation on mail.mail_accounts
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table mail.mail_messages enable row level security;
alter table mail.mail_messages force row level security;
create policy mail_messages_tenant_isolation on mail.mail_messages
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table mail.mail_drafts enable row level security;
alter table mail.mail_drafts force row level security;
create policy mail_drafts_tenant_isolation on mail.mail_drafts
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table files.files enable row level security;
alter table files.files force row level security;
create policy files_tenant_isolation on files.files
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

alter table files.file_links enable row level security;
alter table files.file_links force row level security;
create policy file_links_tenant_isolation on files.file_links
  using (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid)
  with check (tenant_id = nullif(current_setting('app.tenant_id', true), '')::uuid);

grant usage on schema meetings, mail, files to ksocial_app;
grant select, insert, update, delete on all tables in schema meetings to ksocial_app;
grant select, insert, update, delete on all tables in schema mail to ksocial_app;
grant select, insert, update, delete on all tables in schema files to ksocial_app;
