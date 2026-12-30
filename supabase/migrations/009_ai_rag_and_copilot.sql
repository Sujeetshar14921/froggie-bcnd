-- Froggie Platform — Unified Hybrid RAG (pgvector + FTS), Knowledge Base & Copilot Sessions
-- Note: Standardized 768-dimension embeddings support both Gemini (outputDimensionality=768)
-- and OpenAI text-embedding-3-small (dimensions=768), with Postgres tsvector FTS fallback.

create extension if not exists pgcrypto;
create extension if not exists vector;

-- 1. Public Froggie Platform & Domain Knowledge Base (App Routes, LaTeX Fixes, ATS & Interview Guides)
create table if not exists public.rag_knowledge_chunks (
  id text primary key,
  category text not null,
  title text not null,
  content text not null,
  source_ref text null,
  metadata jsonb not null default '{}'::jsonb,
  embedding vector(768) null,
  fts tsvector generated always as (
    to_tsvector('english', coalesce(title, '') || ' ' || coalesce(content, ''))
  ) stored,
  content_hash text not null,
  updated_at timestamptz not null default now()
);

create index if not exists idx_rag_knowledge_category
  on public.rag_knowledge_chunks (category);

create index if not exists idx_rag_knowledge_fts
  on public.rag_knowledge_chunks using gin (fts);

create index if not exists idx_rag_knowledge_embedding_hnsw
  on public.rag_knowledge_chunks using hnsw (embedding vector_cosine_ops)
  where embedding is not null;

-- 2. Strictly User-Scoped Workspace RAG Chunks (Resumes, Cover Letters, ATS Reports, Jobs, Interviews)
create table if not exists public.rag_user_chunks (
  id text primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  source_type text not null check (
    source_type in ('resume', 'cover-letter', 'custom-doc', 'ats-report', 'job', 'interview-session')
  ),
  source_id text not null,
  title text not null,
  content text not null,
  metadata jsonb not null default '{}'::jsonb,
  embedding vector(768) null,
  fts tsvector generated always as (
    to_tsvector('english', coalesce(title, '') || ' ' || coalesce(content, ''))
  ) stored,
  content_hash text not null,
  updated_at timestamptz not null default now()
);

create index if not exists idx_rag_user_scope_source
  on public.rag_user_chunks (user_id, source_type, source_id);

create index if not exists idx_rag_user_fts
  on public.rag_user_chunks using gin (fts);

create index if not exists idx_rag_user_embedding_hnsw
  on public.rag_user_chunks using hnsw (embedding vector_cosine_ops)
  where embedding is not null;

-- 3. Persistent Copilot Sessions & Messages
create table if not exists public.copilot_sessions (
  id text primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null default 'New Froggie Copilot Chat',
  last_route text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_copilot_sessions_user_updated
  on public.copilot_sessions (user_id, updated_at desc);

create table if not exists public.copilot_messages (
  id text primary key,
  session_id text not null references public.copilot_sessions(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null check (role in ('user', 'assistant', 'tool')),
  content text not null default '',
  tool_calls jsonb null,
  citations jsonb not null default '[]'::jsonb,
  client_actions jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_copilot_messages_session_created
  on public.copilot_messages (session_id, created_at asc);

-- 4. Hybrid RRF Retrieval RPC (Dense Cosine Vector + English tsvector FTS, strictly user-scoped)
create or replace function public.match_rag_chunks(
  p_user_id uuid,
  p_query_text text,
  p_query_embedding vector(768) default null,
  p_source_types text[] default null,
  p_include_knowledge boolean default true,
  p_limit int default 8
)
returns table (
  id text,
  scope text,
  source_type text,
  source_id text,
  title text,
  content text,
  metadata jsonb,
  score double precision
)
language sql
stable
security definer
set search_path = public
as $$
  with clean_query as (
    select
      nullif(trim(coalesce(p_query_text, '')), '') as q_text,
      greatest(1, least(coalesce(p_limit, 8), 25)) as lim
  ),
  tsq as (
    select
      case
        when q_text is null then null::tsquery
        else coalesce(
          nullif(websearch_to_tsquery('english', q_text), ''::tsquery),
          nullif(plainto_tsquery('english', q_text), ''::tsquery)
        )
      end as parsed_tsq,
      q_text
    from clean_query
  ),
  candidate_pool as (
    select
      u.id,
      'user'::text as scope,
      u.source_type,
      u.source_id,
      u.title,
      u.content,
      u.metadata,
      u.embedding,
      u.fts
    from public.rag_user_chunks u
    where u.user_id = p_user_id
      and (p_source_types is null or u.source_type = any(p_source_types))
    union all
    select
      k.id,
      'knowledge'::text as scope,
      k.category as source_type,
      coalesce(k.source_ref, k.id) as source_id,
      k.title,
      k.content,
      k.metadata,
      k.embedding,
      k.fts
    from public.rag_knowledge_chunks k
    where coalesce(p_include_knowledge, true) = true
      and (p_source_types is null or k.category = any(p_source_types))
  ),
  semantic_hits as (
    select
      c.id,
      row_number() over (order by (c.embedding <=> p_query_embedding) asc) as sem_rank,
      (1.0 - (c.embedding <=> p_query_embedding)) as cosine_sim
    from candidate_pool c
    where p_query_embedding is not null
      and c.embedding is not null
    order by (c.embedding <=> p_query_embedding) asc
    limit 40
  ),
  fts_hits as (
    select
      c.id,
      row_number() over (
        order by ts_rank_cd(c.fts, t.parsed_tsq) desc, length(c.content) asc
      ) as fts_rank,
      ts_rank_cd(c.fts, t.parsed_tsq) as fts_score
    from candidate_pool c
    cross join tsq t
    where t.parsed_tsq is not null
      and c.fts @@ t.parsed_tsq
    order by ts_rank_cd(c.fts, t.parsed_tsq) desc
    limit 40
  ),
  combined as (
    select
      c.id,
      c.scope,
      c.source_type,
      c.source_id,
      c.title,
      c.content,
      c.metadata,
      (
        coalesce(1.0 / (60.0 + s.sem_rank), 0.0) +
        coalesce(1.2 / (60.0 + f.fts_rank), 0.0) +
        coalesce(greatest(s.cosine_sim, 0.0) * 0.25, 0.0)
      )::double precision as rrf_score
    from candidate_pool c
    left join semantic_hits s on s.id = c.id
    left join fts_hits f on f.id = c.id
    where s.id is not null or f.id is not null
  )
  select
    id,
    scope,
    source_type,
    source_id,
    title,
    content,
    metadata,
    rrf_score as score
  from combined
  order by rrf_score desc
  limit (select lim from clean_query);
$$;

-- 5. Row-Level Security & Role Grants
alter table public.rag_knowledge_chunks enable row level security;
alter table public.rag_user_chunks enable row level security;
alter table public.copilot_sessions enable row level security;
alter table public.copilot_messages enable row level security;

drop policy if exists "rag_knowledge_authenticated_read" on public.rag_knowledge_chunks;
create policy "rag_knowledge_authenticated_read"
  on public.rag_knowledge_chunks for select
  using (auth.role() = 'authenticated' or auth.role() = 'service_role');

drop policy if exists "rag_user_chunks_owner_all" on public.rag_user_chunks;
create policy "rag_user_chunks_owner_all"
  on public.rag_user_chunks for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "copilot_sessions_owner_all" on public.copilot_sessions;
create policy "copilot_sessions_owner_all"
  on public.copilot_sessions for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "copilot_messages_owner_all" on public.copilot_messages;
create policy "copilot_messages_owner_all"
  on public.copilot_messages for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select on public.rag_knowledge_chunks to authenticated;
grant select, insert, update, delete on public.rag_user_chunks, public.copilot_sessions, public.copilot_messages to authenticated;
grant all on public.rag_knowledge_chunks, public.rag_user_chunks, public.copilot_sessions, public.copilot_messages to service_role;
grant execute on function public.match_rag_chunks(uuid, text, vector, text[], boolean, int) to authenticated, service_role;
