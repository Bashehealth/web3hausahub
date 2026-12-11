create extension if not exists pgcrypto;

create type public.platform_provider as enum ('telegram', 'youtube', 'facebook', 'x');
create type public.content_format as enum ('text', 'image', 'multiple_images', 'video', 'mixed_media');
create type public.job_status as enum ('draft', 'scheduled', 'queued', 'processing', 'published', 'failed', 'cancelled', 'needs_review');

create table public.workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);

create table public.workspace_members (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner', 'admin', 'editor', 'viewer')),
  created_at timestamptz not null default now(),
  primary key (workspace_id, user_id)
);

create table public.connected_accounts (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  provider public.platform_provider not null,
  provider_account_id text not null,
  display_name text not null,
  credential_reference text,
  connected_at timestamptz not null default now(),
  disconnected_at timestamptz,
  created_at timestamptz not null default now(),
  unique (workspace_id, provider, provider_account_id),
  unique (workspace_id, id)
);

create table public.content_items (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  title text not null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (workspace_id, id)
);

create table public.media_assets (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  content_item_id uuid not null references public.content_items(id) on delete cascade,
  storage_path text not null,
  media_type text not null check (media_type in ('image', 'video', 'document')),
  mime_type text not null,
  byte_size bigint not null check (byte_size > 0),
  position integer not null check (position >= 0),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (content_item_id, position),
  unique (workspace_id, storage_path),
  foreign key (workspace_id, content_item_id)
    references public.content_items(workspace_id, id) on delete cascade
);

create table public.publishing_jobs (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  content_item_id uuid not null references public.content_items(id) on delete cascade,
  connected_account_id uuid not null,
  format public.content_format not null,
  caption text,
  metadata jsonb not null default '{}'::jsonb,
  scheduled_at timestamptz,
  timezone text not null default 'Africa/Lagos',
  status public.job_status not null default 'draft',
  idempotency_key uuid not null default gen_random_uuid(),
  attempt_count integer not null default 0 check (attempt_count >= 0),
  max_attempts integer not null default 5 check (max_attempts > 0),
  available_at timestamptz,
  lease_owner text,
  lease_expires_at timestamptz,
  provider_post_id text,
  last_error_code text,
  last_error_message text,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (idempotency_key),
  foreign key (workspace_id, content_item_id)
    references public.content_items(workspace_id, id) on delete cascade,
  foreign key (workspace_id, connected_account_id)
    references public.connected_accounts(workspace_id, id) on delete restrict
);

create index publishing_jobs_due_idx on public.publishing_jobs (available_at, scheduled_at)
  where status in ('scheduled', 'queued', 'processing');
create index publishing_jobs_workspace_idx on public.publishing_jobs (workspace_id, created_at desc);
create index media_assets_content_order_idx on public.media_assets (content_item_id, position);

create function public.is_workspace_member(target_workspace uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.workspace_members membership
    where membership.workspace_id = target_workspace and membership.user_id = (select auth.uid())
  );
$$;

alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.connected_accounts enable row level security;
alter table public.content_items enable row level security;
alter table public.media_assets enable row level security;
alter table public.publishing_jobs enable row level security;

create policy "Members can read their workspaces" on public.workspaces
  for select using (public.is_workspace_member(id));
create policy "Members can read workspace membership" on public.workspace_members
  for select using (public.is_workspace_member(workspace_id));
create policy "Members can read connected accounts" on public.connected_accounts
  for select using (public.is_workspace_member(workspace_id));
create policy "Members can read content items" on public.content_items
  for select using (public.is_workspace_member(workspace_id));
create policy "Members can create content items" on public.content_items
  for insert with check (public.is_workspace_member(workspace_id));
create policy "Members can update content items" on public.content_items
  for update using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id));
create policy "Members can read media assets" on public.media_assets
  for select using (public.is_workspace_member(workspace_id));
create policy "Members can read publishing jobs" on public.publishing_jobs
  for select using (public.is_workspace_member(workspace_id));

comment on column public.connected_accounts.credential_reference is
  'Opaque reference to a server-side credential vault entry; never store access tokens here.';
comment on column public.publishing_jobs.idempotency_key is
  'Stable key for this destination attempt; provider adapters should reuse it where supported.';
comment on table public.publishing_jobs is
  'One row per content destination. Provider confirmation is required before marking published.';
