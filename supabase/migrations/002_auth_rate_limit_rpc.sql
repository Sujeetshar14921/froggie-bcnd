-- Froggie Platform — Atomic Auth Rate Limit RPCs & Template Enhancement Migration

alter table public.templates
  add column if not exists secondary_hex text null;

-- Allow authenticated user profile upsert fallback if trigger didn't run on an older account
drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own"
  on public.profiles for insert
  with check (auth.uid() = id);

-- Atomically checks/enforces lockout (> max_attempts -> lockout_ms) on a bucket key
create or replace function public.froggie_check_auth_rate_limit(
  p_bucket_key text,
  p_max_attempts integer default 7,
  p_lockout_ms bigint default 10800000
)
returns table (
  is_blocked boolean,
  failed_attempts integer,
  remaining_attempts integer,
  locked_until timestamptz,
  remaining_ms bigint
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row public.auth_rate_limits%rowtype;
  v_now timestamptz := now();
  v_window interval := (p_lockout_ms::text || ' milliseconds')::interval;
  v_rem_ms bigint;
begin
  select * into v_row
  from public.auth_rate_limits
  where bucket_key = p_bucket_key
  for update;

  if not found then
    return query select false, 0, p_max_attempts, null::timestamptz, 0::bigint;
    return;
  end if;

  if v_row.locked_until is not null and v_now >= v_row.locked_until then
    delete from public.auth_rate_limits where bucket_key = p_bucket_key;
    return query select false, 0, p_max_attempts, null::timestamptz, 0::bigint;
    return;
  end if;

  if v_row.locked_until is null and (v_now - v_row.first_failed_at) >= v_window then
    delete from public.auth_rate_limits where bucket_key = p_bucket_key;
    return query select false, 0, p_max_attempts, null::timestamptz, 0::bigint;
    return;
  end if;

  if v_row.locked_until is not null and v_now < v_row.locked_until then
    v_rem_ms := greatest(1, floor(extract(epoch from (v_row.locked_until - v_now)) * 1000)::bigint);
    return query select true, v_row.failed_attempts, 0, v_row.locked_until, v_rem_ms;
    return;
  end if;

  if v_row.failed_attempts >= p_max_attempts then
    update public.auth_rate_limits
    set failed_attempts = v_row.failed_attempts + 1,
        locked_until = v_now + v_window,
        updated_at = v_now
    where bucket_key = p_bucket_key
    returning * into v_row;

    return query select true, v_row.failed_attempts, 0, v_row.locked_until, p_lockout_ms;
    return;
  end if;

  return query select
    false,
    v_row.failed_attempts,
    greatest(0, p_max_attempts - v_row.failed_attempts),
    null::timestamptz,
    0::bigint;
end;
$$;

-- Atomically records a failed login attempt on a bucket key
create or replace function public.froggie_record_failed_auth(
  p_bucket_key text,
  p_email text default null,
  p_ip text default null,
  p_max_attempts integer default 7,
  p_lockout_ms bigint default 10800000
)
returns table (
  is_blocked boolean,
  failed_attempts integer,
  remaining_attempts integer,
  locked_until timestamptz,
  remaining_ms bigint
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row public.auth_rate_limits%rowtype;
  v_now timestamptz := now();
  v_window interval := (p_lockout_ms::text || ' milliseconds')::interval;
  v_next integer;
  v_lock timestamptz;
  v_rem_ms bigint;
begin
  select * into v_row
  from public.auth_rate_limits
  where bucket_key = p_bucket_key
  for update;

  if not found
     or (v_row.locked_until is not null and v_now >= v_row.locked_until)
     or (v_row.locked_until is null and (v_now - v_row.first_failed_at) >= v_window)
  then
    v_next := 1;
    v_lock := case when v_next > p_max_attempts then v_now + v_window else null end;

    insert into public.auth_rate_limits (
      bucket_key, email, ip_address, failed_attempts, first_failed_at, locked_until, updated_at
    )
    values (p_bucket_key, p_email, p_ip, v_next, v_now, v_lock, v_now)
    on conflict (bucket_key) do update set
      email = excluded.email,
      ip_address = excluded.ip_address,
      failed_attempts = excluded.failed_attempts,
      first_failed_at = excluded.first_failed_at,
      locked_until = excluded.locked_until,
      updated_at = excluded.updated_at;

    return query select
      (v_lock is not null),
      v_next,
      greatest(0, p_max_attempts - v_next),
      v_lock,
      case when v_lock is not null then p_lockout_ms else 0::bigint end;
    return;
  end if;

  if v_row.locked_until is not null and v_now < v_row.locked_until then
    v_rem_ms := greatest(1, floor(extract(epoch from (v_row.locked_until - v_now)) * 1000)::bigint);
    return query select true, v_row.failed_attempts, 0, v_row.locked_until, v_rem_ms;
    return;
  end if;

  v_next := v_row.failed_attempts + 1;
  v_lock := case when v_next > p_max_attempts then v_now + v_window else null end;

  update public.auth_rate_limits
  set email = coalesce(p_email, email),
      ip_address = coalesce(p_ip, ip_address),
      failed_attempts = v_next,
      locked_until = v_lock,
      updated_at = v_now
  where bucket_key = p_bucket_key;

  return query select
    (v_lock is not null),
    v_next,
    greatest(0, p_max_attempts - v_next),
    v_lock,
    case when v_lock is not null then p_lockout_ms else 0::bigint end;
end;
$$;
