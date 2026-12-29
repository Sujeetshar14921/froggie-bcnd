-- Froggie Platform — Account Deletion Feedback Log
-- Stores user-submitted exit reasons when an account is permanently deleted.
-- Intentionally omits a foreign key to auth.users so feedback persists after cascade deletion.

create table if not exists public.account_deletion_feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  email text not null,
  auth_provider text not null default 'email',
  reason text not null,
  details text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists idx_account_deletion_feedback_created
  on public.account_deletion_feedback (created_at desc);

alter table public.account_deletion_feedback enable row level security;

grant all on public.account_deletion_feedback to service_role;
