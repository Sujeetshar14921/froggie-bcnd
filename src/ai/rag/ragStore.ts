import { env } from '../../config/env.js';
import { getSupabaseAdmin } from '../../lib/supabase.js';
import { listUserJobs } from '../../services/jobRepo.js';
import { listUserResumes } from '../../services/resumeRepo.js';
import type {
  AtsComparisonResult,
  InterviewSessionSummary,
  JobApplication,
  ResumeDocument,
} from '../../types/domain.js';
import type { RagChunkRecord, RagQueryOptions, RagSearchHit } from '../types.js';
import {
  buildAtsReportChunk,
  buildInterviewSessionChunk,
  buildJobChunks,
  buildResumeChunks,
  scoreLocalChunks,
  type IndexedChunkInput,
} from './chunker.js';
import { formatPgVectorLiteral, resolveEmbeddingProvider } from './embeddingProvider.js';
import { FROGGIE_KNOWLEDGE_CHUNKS } from './knowledgeBase.js';

let knowledgeSyncedAt = 0;
const KNOWLEDGE_SYNC_TTL_MS = 10 * 60 * 1000;

/** Fires an async indexing task in the background without blocking HTTP responses or failing tests. */
export function scheduleBackgroundIndex(label: string, fn: () => Promise<unknown>): void {
  if (!env.isSupabaseConfigured || env.NODE_ENV === 'test') {
    return;
  }
  void Promise.resolve()
    .then(fn)
    .catch((err) => {
      if (env.NODE_ENV !== 'test') {
        console.warn(`[RAG background index: ${label}]`, err instanceof Error ? err.message : err);
      }
    });
}

async function computeEmbeddingsIfEnabled(
  chunks: IndexedChunkInput[],
): Promise<Map<string, string | null>> {
  const map = new Map<string, string | null>();
  const embedder = resolveEmbeddingProvider();
  if (!embedder.isConfigured() || chunks.length === 0) {
    return map;
  }
  try {
    const vectors = await embedder.embedTexts(
      chunks.map((c) => `${c.title}\n${c.content}`),
      'retrieval_document',
    );
    chunks.forEach((chunk, idx) => {
      const vec = vectors[idx];
      map.set(chunk.id, vec ? formatPgVectorLiteral(vec) : null);
    });
  } catch {
    // Non-fatal: Postgres FTS index remains active even if embedding API is unavailable
  }
  return map;
}

export async function ensureKnowledgeBaseSynced(force = false): Promise<number> {
  if (!env.isSupabaseConfigured) return 0;
  if (!force && Date.now() - knowledgeSyncedAt < KNOWLEDGE_SYNC_TTL_MS) {
    return 0;
  }

  try {
    const supabase = getSupabaseAdmin();
    const { data: existingRows, error: fetchError } = await supabase
      .from('rag_knowledge_chunks')
      .select('id, content_hash');

    if (fetchError) {
      return 0;
    }

    const existingHashById = new Map<string, string>(
      ((existingRows ?? []) as Array<{ id: string; content_hash: string }>).map((r) => [
        r.id,
        r.content_hash,
      ]),
    );

    const changed = FROGGIE_KNOWLEDGE_CHUNKS.filter(
      (chunk) => existingHashById.get(chunk.id) !== chunk.contentHash,
    );

    knowledgeSyncedAt = Date.now();
    if (changed.length === 0) return 0;

    const embeddingsById = await computeEmbeddingsIfEnabled(changed);
    const nowIso = new Date().toISOString();

    const rows = changed.map((c) => ({
      id: c.id,
      category: c.sourceType,
      title: c.title,
      content: c.content,
      source_ref: c.sourceId,
      metadata: c.metadata ?? {},
      content_hash: c.contentHash,
      updated_at: nowIso,
      ...(embeddingsById.has(c.id) && embeddingsById.get(c.id)
        ? { embedding: embeddingsById.get(c.id) }
        : {}),
    }));

    const { error: upsertError } = await supabase
      .from('rag_knowledge_chunks')
      .upsert(rows, { onConflict: 'id' });

    return upsertError ? 0 : changed.length;
  } catch {
    return 0;
  }
}

async function upsertUserSourceChunks(
  userId: string,
  sourceType: string,
  sourceId: string,
  chunks: IndexedChunkInput[],
): Promise<number> {
  if (!env.isSupabaseConfigured || !userId) return 0;
  try {
    const supabase = getSupabaseAdmin();
    const { data: existingRows, error: fetchError } = await supabase
      .from('rag_user_chunks')
      .select('id, content_hash')
      .eq('user_id', userId)
      .eq('source_type', sourceType)
      .eq('source_id', sourceId);

    if (fetchError) return 0;

    const existingList = (existingRows ?? []) as Array<{ id: string; content_hash: string }>;
    const existingHashById = new Map(existingList.map((r) => [r.id, r.content_hash]));
    const prefixedChunks = chunks.map((chunk) => ({
      chunk,
      rowId: `${userId}:${chunk.id}`,
    }));
    const newRowIds = new Set(prefixedChunks.map((item) => item.rowId));
    const staleIds = existingList.map((r) => r.id).filter((id) => !newRowIds.has(id));

    if (staleIds.length > 0) {
      await supabase
        .from('rag_user_chunks')
        .delete()
        .eq('user_id', userId)
        .in('id', staleIds);
    }

    const changed = prefixedChunks.filter(
      ({ chunk, rowId }) => existingHashById.get(rowId) !== chunk.contentHash,
    );
    if (changed.length === 0) return 0;

    const embeddingsById = await computeEmbeddingsIfEnabled(changed.map((item) => item.chunk));
    const nowIso = new Date().toISOString();

    const rows = changed.map(({ chunk, rowId }) => ({
      id: rowId,
      user_id: userId,
      source_type: chunk.sourceType,
      source_id: chunk.sourceId,
      title: chunk.title,
      content: chunk.content,
      metadata: chunk.metadata ?? {},
      content_hash: chunk.contentHash,
      updated_at: nowIso,
      ...(embeddingsById.has(chunk.id) && embeddingsById.get(chunk.id)
        ? { embedding: embeddingsById.get(chunk.id) }
        : {}),
    }));

    const { error } = await supabase
      .from('rag_user_chunks')
      .upsert(rows, { onConflict: 'id' });

    return error ? 0 : rows.length;
  } catch {
    return 0;
  }
}

export async function indexUserResume(userId: string, doc: ResumeDocument): Promise<number> {
  const chunks = buildResumeChunks(doc);
  const sourceType = chunks[0]?.sourceType ?? 'resume';
  return upsertUserSourceChunks(userId, sourceType, doc.id, chunks);
}

export async function indexUserJob(userId: string, job: JobApplication): Promise<number> {
  const chunks = buildJobChunks(job);
  return upsertUserSourceChunks(userId, 'job', job.id, chunks);
}

export async function indexUserAtsReport(
  userId: string,
  reportKey: string,
  report: AtsComparisonResult,
  resumeTitle?: string,
): Promise<number> {
  const chunk = buildAtsReportChunk(reportKey, report, resumeTitle);
  return upsertUserSourceChunks(userId, 'ats-report', reportKey, [chunk]);
}

export async function indexUserInterviewSession(
  userId: string,
  session: InterviewSessionSummary,
): Promise<number> {
  const chunk = buildInterviewSessionChunk(session);
  return upsertUserSourceChunks(userId, 'interview-session', session.id, [chunk]);
}

export async function deleteUserSourceChunks(
  userId: string,
  sourceType: string,
  sourceId: string,
): Promise<void> {
  if (!env.isSupabaseConfigured || !userId) return;
  try {
    const supabase = getSupabaseAdmin();
    await supabase
      .from('rag_user_chunks')
      .delete()
      .eq('user_id', userId)
      .eq('source_type', sourceType)
      .eq('source_id', sourceId);
  } catch {
    // Non-fatal cleanup error
  }
}

/** Reindexes all documents, jobs, ATS reports, interview sessions, and platform docs for userId. */
export async function reindexUserWorkspace(userId: string): Promise<{
  indexedChunks: number;
  knowledgeSynced: number;
  resumesCount: number;
  jobsCount: number;
}> {
  if (!env.isSupabaseConfigured) {
    return { indexedChunks: 0, knowledgeSynced: 0, resumesCount: 0, jobsCount: 0 };
  }

  const knowledgeSynced = await ensureKnowledgeBaseSynced(true);
  const supabase = getSupabaseAdmin();

  const [resumes, jobs, atsRes, sessionsRes] = await Promise.all([
    listUserResumes(userId).catch(() => [] as ResumeDocument[]),
    listUserJobs(userId).catch(() => [] as JobApplication[]),
    supabase
      .from('ats_reports')
      .select('id, target_role, resume_id, report_payload')
      .eq('user_id', userId)
      .order('created_at', { ascending: false })
      .limit(15),
    supabase
      .from('interview_sessions')
      .select('*')
      .eq('user_id', userId)
      .order('completed_at', { ascending: false })
      .limit(15),
  ]);

  let indexedChunks = 0;

  for (const doc of resumes) {
    indexedChunks += await indexUserResume(userId, doc);
  }
  for (const job of jobs) {
    indexedChunks += await indexUserJob(userId, job);
  }

  const resumeTitleById = new Map(resumes.map((r) => [r.id, r.title]));
  const atsRows = (atsRes.data ?? []) as Array<{
    id: string;
    resume_id: string | null;
    report_payload: AtsComparisonResult;
  }>;
  for (const row of atsRows) {
    if (row.report_payload) {
      indexedChunks += await indexUserAtsReport(
        userId,
        String(row.id),
        row.report_payload,
        row.resume_id ? resumeTitleById.get(row.resume_id) : undefined,
      );
    }
  }

  const sessionRows = (sessionsRes.data ?? []) as Array<{
    id: string;
    resume_title: string;
    target_role: string;
    difficulty: 'junior' | 'mid' | 'senior';
    completed_at: string;
    overall_score_pct: number;
    integrity_score_pct: number;
    answered_count: number;
    coached_count: number;
    weak_topics: unknown;
    transcript: unknown;
    proctor_events: unknown;
  }>;
  for (const s of sessionRows) {
    indexedChunks += await indexUserInterviewSession(userId, {
      id: s.id,
      resumeTitle: s.resume_title,
      targetRole: s.target_role,
      difficulty: s.difficulty,
      completedAt: s.completed_at,
      overallScorePct: Number(s.overall_score_pct),
      integrityScorePct: Number(s.integrity_score_pct),
      answeredCount: Number(s.answered_count),
      coachedCount: Number(s.coached_count),
      weakTopics: Array.isArray(s.weak_topics) ? (s.weak_topics as string[]) : [],
      transcript: Array.isArray(s.transcript)
        ? (s.transcript as InterviewSessionSummary['transcript'])
        : [],
      proctorEvents: [],
    });
  }

  return {
    indexedChunks,
    knowledgeSynced,
    resumesCount: resumes.length,
    jobsCount: jobs.length,
  };
}

/**
 * Hybrid Retrieval (pgvector semantic similarity + Postgres tsvector FTS via RRF).
 * Falls back transparently to live workspace + static knowledge lexical scoring
 * when Supabase/pgvector migration is unavailable or offline.
 */
export async function retrieveHybridContext(
  userId: string,
  query: string,
  options?: RagQueryOptions & {
    fallbackDocs?: ResumeDocument[];
    fallbackJobs?: JobApplication[];
  },
): Promise<{
  mode: 'hybrid-pgvector-fts' | 'fts-lexical-fallback';
  hits: RagSearchHit[];
}> {
  const limit = Math.max(1, Math.min(options?.limit ?? 8, 25));
  const includeKnowledge = options?.includeKnowledge ?? true;

  if (env.isSupabaseConfigured && userId) {
    try {
      void ensureKnowledgeBaseSynced(false);
      const embedder = resolveEmbeddingProvider();
      let queryVectorLiteral: string | null = null;

      if (embedder.isConfigured() && query.trim()) {
        try {
          const [vec] = await embedder.embedTexts([query], 'retrieval_query');
          queryVectorLiteral = vec ? formatPgVectorLiteral(vec) : null;
        } catch {
          queryVectorLiteral = null;
        }
      }

      const supabase = getSupabaseAdmin();
      const { data, error } = await supabase.rpc('match_rag_chunks', {
        p_user_id: userId,
        p_query_text: query,
        p_query_embedding: queryVectorLiteral,
        p_source_types: options?.sourceTypes ?? null,
        p_include_knowledge: includeKnowledge,
        p_limit: limit,
      });

      if (!error && Array.isArray(data) && data.length > 0) {
        const hits: RagSearchHit[] = data.map((row: Record<string, unknown>) => ({
          id: String(row.id ?? ''),
          scope: row.scope === 'knowledge' ? 'knowledge' : 'user',
          sourceType: String(row.source_type ?? 'resume'),
          sourceId: String(row.source_id ?? ''),
          title: String(row.title ?? ''),
          content: String(row.content ?? ''),
          metadata:
            row.metadata && typeof row.metadata === 'object'
              ? (row.metadata as Record<string, unknown>)
              : {},
          score: Number(row.score ?? 0),
        }));
        return {
          mode: queryVectorLiteral ? 'hybrid-pgvector-fts' : 'fts-lexical-fallback',
          hits,
        };
      }
    } catch {
      // Fall through cleanly to local workspace + knowledge scoring
    }
  }

  const localPool: RagChunkRecord[] = [];
  if (includeKnowledge) {
    localPool.push(...FROGGIE_KNOWLEDGE_CHUNKS);
  }

  let docs = options?.fallbackDocs;
  let jobs = options?.fallbackJobs;

  if (env.isSupabaseConfigured && userId) {
    if (!docs) {
      docs = await listUserResumes(userId).catch(() => []);
    }
    if (!jobs) {
      jobs = await listUserJobs(userId).catch(() => []);
    }
  }

  for (const doc of docs ?? []) {
    localPool.push(...buildResumeChunks(doc));
  }
  for (const job of jobs ?? []) {
    localPool.push(...buildJobChunks(job));
  }

  return {
    mode: 'fts-lexical-fallback',
    hits: scoreLocalChunks(query, localPool, {
      sourceTypes: options?.sourceTypes,
      limit,
    }),
  };
}
