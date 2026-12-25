-- Froggie Platform — Complete Supabase PostgreSQL Schema, RLS Policies & Storage Buckets
-- Execute inside Supabase SQL Editor or via `supabase db push`.

create extension if not exists pgcrypto;
create extension if not exists vector;

-- 1. User Profiles (synced 1:1 with auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text not null unique,
  auth_provider text not null default 'email' check (auth_provider in ('email', 'google')),
  role text not null default 'user' check (role in ('user', 'admin')),
  preferences jsonb not null default '{"theme":"light","emailNotifications":true}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_provider text;
  v_name text;
begin
  v_provider := coalesce(new.raw_app_meta_data ->> 'provider', 'email');
  if v_provider <> 'google' then
    v_provider := 'email';
  end if;

  v_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
    nullif(trim(new.raw_user_meta_data ->> 'name'), ''),
    split_part(coalesce(new.email, 'user@froggie.site'), '@', 1)
  );

  insert into public.profiles (id, full_name, email, auth_provider)
  values (new.id, v_name, lower(coalesce(new.email, '')), v_provider)
  on conflict (id) do update
    set email = excluded.email,
        full_name = case when public.profiles.full_name = '' then excluded.full_name else public.profiles.full_name end,
        updated_at = now();

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_auth_user();

-- 2. Resume & Cover Letter Projects (Matches ResumeDocument 1:1)
create table if not exists public.resume_projects (
  id text primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  document_kind text not null default 'resume' check (document_kind in ('resume', 'cover-letter')),
  linked_resume_id text null,
  parent_resume_id text null,
  tailored_for_role text null,
  template text not null default 'classic',
  entry_file text not null default 'main.tex',
  folders jsonb not null default '[]'::jsonb,
  files jsonb not null default '[]'::jsonb,
  section_order jsonb not null default '[]'::jsonb,
  section_labels jsonb not null default '{}'::jsonb,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_resume_projects_user_updated
  on public.resume_projects (user_id, updated_at desc);

-- 3. Server Templates Catalog (Managed via admin.froggie.site)
create table if not exists public.templates (
  id text primary key,
  name text not null,
  description text not null default '',
  category text not null default 'Engineering',
  thumbnail_url text null,
  tex_source text null,
  files jsonb null,
  entry_file text not null default 'main.tex',
  folders jsonb not null default '[]'::jsonb,
  accent_hex text not null default '#059669',
  supports_photo boolean not null default false,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_templates_published_updated
  on public.templates (is_published, updated_at desc);

-- 4. ATS Reports Cache (Deduplicates expensive Groq/NLP runs per user+content hash)
create table if not exists public.ats_reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  resume_id text null,
  resume_hash text not null,
  jd_hash text not null,
  overall_score smallint not null check (overall_score between 0 and 100),
  target_role text not null default '',
  report_payload jsonb not null,
  created_at timestamptz not null default now()
);

create unique index if not exists idx_ats_reports_user_hashes
  on public.ats_reports (user_id, resume_hash, jd_hash);

-- 5. AI Usage & Token Quota Audit Logs
create table if not exists public.ai_usage_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  endpoint text not null,
  model text not null,
  prompt_hash text not null,
  tokens_used integer not null default 0,
  latency_ms integer not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists idx_ai_usage_logs_user_created
  on public.ai_usage_logs (user_id, created_at desc);

-- 6. AI Interviewer Sessions & Proctoring Telemetry
create table if not exists public.interview_sessions (
  id text primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  resume_title text not null,
  target_role text not null,
  difficulty text not null check (difficulty in ('junior', 'mid', 'senior')),
  overall_score_pct smallint not null check (overall_score_pct between 0 and 100),
  integrity_score_pct smallint not null check (integrity_score_pct between 0 and 100),
  answered_count smallint not null default 0,
  coached_count smallint not null default 0,
  weak_topics jsonb not null default '[]'::jsonb,
  transcript jsonb not null default '[]'::jsonb,
  proctor_events jsonb not null default '[]'::jsonb,
  completed_at timestamptz not null default now()
);

create index if not exists idx_interview_sessions_user_completed
  on public.interview_sessions (user_id, completed_at desc);

-- 7. Daily Practice Habit & Streak Logs
create table if not exists public.daily_practice_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  practice_date date not null,
  actions_count smallint not null default 0,
  interviews_count smallint not null default 0,
  resume_updates_count smallint not null default 0,
  updated_at timestamptz not null default now()
);

create unique index if not exists idx_daily_practice_user_date
  on public.daily_practice_logs (user_id, practice_date);

-- 8. Server-Side Login Brute-Force Rate Limiting (>7 failed attempts -> 3h lockout)
create table if not exists public.auth_rate_limits (
  bucket_key text primary key,
  email text null,
  ip_address text null,
  failed_attempts integer not null default 0,
  first_failed_at timestamptz not null default now(),
  locked_until timestamptz null,
  updated_at timestamptz not null default now()
);

create index if not exists idx_auth_rate_limits_locked_until
  on public.auth_rate_limits (locked_until);

-- 9. Authentication Security Audit Logs
create table if not exists public.auth_audit_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid null,
  email text null,
  ip_address text not null default '',
  user_agent text not null default '',
  event_type text not null,
  detail text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists idx_auth_audit_logs_created
  on public.auth_audit_logs (created_at desc);

-- 10. Automatic Row-Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.resume_projects enable row level security;
alter table public.templates enable row level security;
alter table public.ats_reports enable row level security;
alter table public.ai_usage_logs enable row level security;
alter table public.interview_sessions enable row level security;
alter table public.daily_practice_logs enable row level security;
alter table public.auth_rate_limits enable row level security;
alter table public.auth_audit_logs enable row level security;

-- Helper function checking admin role safely without infinite RLS recursion
create or replace function public.is_admin_user()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

-- Profiles policies
drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own"
  on public.profiles for select
  using (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Resume projects policies
drop policy if exists "resume_projects_owner_all" on public.resume_projects;
create policy "resume_projects_owner_all"
  on public.resume_projects for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Templates policies (Public read for published templates; admin write)
drop policy if exists "templates_read_published" on public.templates;
create policy "templates_read_published"
  on public.templates for select
  using (is_published = true or public.is_admin_user());

drop policy if exists "templates_admin_write" on public.templates;
create policy "templates_admin_write"
  on public.templates for all
  using (public.is_admin_user())
  with check (public.is_admin_user());

-- ATS reports policies
drop policy if exists "ats_reports_owner_all" on public.ats_reports;
create policy "ats_reports_owner_all"
  on public.ats_reports for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- AI usage logs policies (User can read own usage; inserts performed server-side)
drop policy if exists "ai_usage_logs_select_own" on public.ai_usage_logs;
create policy "ai_usage_logs_select_own"
  on public.ai_usage_logs for select
  using (auth.uid() = user_id);

-- Interview sessions policies
drop policy if exists "interview_sessions_owner_all" on public.interview_sessions;
create policy "interview_sessions_owner_all"
  on public.interview_sessions for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Daily practice logs policies
drop policy if exists "daily_practice_logs_owner_all" on public.daily_practice_logs;
create policy "daily_practice_logs_owner_all"
  on public.daily_practice_logs for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Storage Buckets & Policies
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('template-thumbnails', 'template-thumbnails', true, 5242880, array['image/png', 'image/webp', 'image/jpeg']),
  ('user-uploads', 'user-uploads', false, 5242880, array['application/pdf', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'text/plain', 'application/x-tex']),
  ('compiled-pdfs', 'compiled-pdfs', false, 10485760, array['application/pdf'])
on conflict (id) do nothing;

drop policy if exists "storage_thumbnails_public_read" on storage.objects;
create policy "storage_thumbnails_public_read"
  on storage.objects for select
  using (bucket_id = 'template-thumbnails');

drop policy if exists "storage_thumbnails_admin_write" on storage.objects;
create policy "storage_thumbnails_admin_write"
  on storage.objects for all
  using (bucket_id = 'template-thumbnails' and public.is_admin_user())
  with check (bucket_id = 'template-thumbnails' and public.is_admin_user());

drop policy if exists "storage_user_uploads_owner" on storage.objects;
create policy "storage_user_uploads_owner"
  on storage.objects for all
  using (bucket_id in ('user-uploads', 'compiled-pdfs') and auth.uid()::text = (storage.foldername(name))[1])
  with check (bucket_id in ('user-uploads', 'compiled-pdfs') and auth.uid()::text = (storage.foldername(name))[1]);

-- 11. Explicit Role Grants (prevents 42501 permission denied errors in Supabase REST API)
grant usage on schema public to anon, authenticated, service_role;
grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant execute on all functions in schema public to anon, authenticated, service_role;
grant select on public.templates to anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.resume_projects, public.ats_reports, public.interview_sessions, public.daily_practice_logs to authenticated;
