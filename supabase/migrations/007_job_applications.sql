-- Froggie Platform — Job Applications & Interview Rounds Tracker
-- Stores job applications linked to resumes alongside per-round schedules and outcomes.

create table if not exists public.job_applications (
  id text primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  company text not null,
  role text not null,
  job_url text null,
  location text null,
  work_mode text null check (work_mode in ('remote', 'hybrid', 'onsite')),
  salary text null,
  resume_id text null,
  resume_title text null,
  status text not null default 'applied'
    check (status in ('applied', 'screening', 'assessment', 'interviewing', 'hr', 'offer', 'rejected', 'withdrawn')),
  applied_date date not null default current_date,
  next_round_at timestamptz null,
  notes text not null default '',
  rounds jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_job_applications_user_updated
  on public.job_applications (user_id, updated_at desc);

create index if not exists idx_job_applications_user_next_round
  on public.job_applications (user_id, next_round_at asc nulls last);

alter table public.job_applications enable row level security;

drop policy if exists "job_applications_owner_all" on public.job_applications;
create policy "job_applications_owner_all"
  on public.job_applications for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update, delete on public.job_applications to authenticated;
