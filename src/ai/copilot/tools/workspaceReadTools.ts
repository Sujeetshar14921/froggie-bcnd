import { env } from '../../../config/env.js';
import { getSupabaseAdmin } from '../../../lib/supabase.js';
import { summarizeJobApplications } from '../../../services/jobRepo.js';
import { MAIN_ENTRY_FILE, resolveDocumentKindFromEntryFile } from '../../../types/domain.js';
import { retrieveHybridContext } from '../../rag/ragStore.js';
import type { AiToolDefinition } from '../../types.js';
import {
  getJobs,
  getResumes,
  pushCitation,
  resolveTargetResume,
  type CopilotExecutionContext,
} from './sharedToolHelpers.js';

export const WORKSPACE_READ_TOOL_DEFINITIONS: AiToolDefinition[] = [
  {
    name: 'search_workspace_rag',
    description:
      'Hybrid semantic + keyword RAG search over the user resumes, cover letters, ATS reports, job applications, interview sessions, and Froggie platform guides.',
    parameters: {
      type: 'object',
      properties: {
        query: { type: 'string', description: 'Search query in English or Hinglish.' },
        sourceTypes: {
          type: 'array',
          items: { type: 'string' },
          description:
            'Optional filter: resume, cover-letter, ats-report, job, interview-session, feature-guide, latex-guide, ats-rubric, interview-guide.',
        },
        limit: { type: 'number', description: 'Max chunks to return (1-12).' },
      },
      required: ['query'],
    },
  },
  {
    name: 'list_documents',
    description: 'Lists all saved resumes, cover letters, and custom LaTeX documents owned by the user.',
    parameters: { type: 'object', properties: {} },
  },
  {
    name: 'get_document_detail',
    description:
      'Reads full structured sections and .tex/.cls files for one specific user resume or cover letter.',
    parameters: {
      type: 'object',
      properties: {
        documentId: { type: 'string', description: 'Document ID (or omit to use active document).' },
      },
    },
  },
  {
    name: 'get_job_tracker_overview',
    description:
      'Fetches the user job applications, pipeline counts, upcoming interview schedule, and per-round details.',
    parameters: {
      type: 'object',
      properties: {
        statusFilter: {
          type: 'string',
          description: 'Optional status filter: applied, screening, assessment, interviewing, hr, offer, rejected, withdrawn.',
        },
      },
    },
  },
  {
    name: 'get_ats_reports_history',
    description: 'Reads recent ATS scan scores, target roles, and missing keywords for the user.',
    parameters: {
      type: 'object',
      properties: {
        limit: { type: 'number', description: 'Max recent reports (default 5).' },
      },
    },
  },
  {
    name: 'get_growth_and_interview_stats',
    description:
      'Returns daily practice streak, active days, recent mock interview scores, integrity scores, and weak topics.',
    parameters: { type: 'object', properties: {} },
  },
];

export async function executeWorkspaceReadTool(
  ctx: CopilotExecutionContext,
  toolName: string,
  rawArgs: Record<string, unknown>,
): Promise<Record<string, unknown> | null> {
  switch (toolName) {
    case 'search_workspace_rag': {
      const query = String(rawArgs.query ?? '').trim();
      const sourceTypes = Array.isArray(rawArgs.sourceTypes)
        ? rawArgs.sourceTypes.map(String)
        : undefined;
      const limit = typeof rawArgs.limit === 'number' ? rawArgs.limit : 6;
      const [fallbackDocs, fallbackJobs] = await Promise.all([
        getResumes(ctx).catch(() => []),
        getJobs(ctx).catch(() => []),
      ]);
      const result = await retrieveHybridContext(ctx.userId, query, {
        sourceTypes,
        limit,
        fallbackDocs,
        fallbackJobs,
      });
      for (const hit of result.hits) {
        pushCitation(ctx, {
          id: hit.id,
          scope: hit.scope,
          sourceType: hit.sourceType,
          sourceId: hit.sourceId,
          title: hit.title,
          snippet: hit.content.slice(0, 220),
          score: hit.score,
        });
      }
      return {
        mode: result.mode,
        hits: result.hits.map((h) => ({
          title: h.title,
          scope: h.scope,
          sourceType: h.sourceType,
          sourceId: h.sourceId,
          score: h.score,
          excerpt: h.content.slice(0, 750),
        })),
      };
    }

    case 'list_documents': {
      const docs = await getResumes(ctx);
      return {
        count: docs.length,
        documents: docs.map((d) => ({
          id: d.id,
          title: d.title,
          documentKind: d.documentKind || resolveDocumentKindFromEntryFile(d.entryFile),
          entryFile: d.entryFile ?? MAIN_ENTRY_FILE,
          template: d.template,
          tailoredForRole: d.tailoredForRole ?? null,
          filesCount: (d.files ?? []).length,
          updatedAt: d.updatedAt,
        })),
      };
    }

    case 'get_document_detail': {
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.documentId === 'string' ? rawArgs.documentId : undefined,
      );
      if (!doc) {
        return { found: false, message: 'No saved resume or document found in your workspace.' };
      }
      const docKind = doc.documentKind || resolveDocumentKindFromEntryFile(doc.entryFile);
      pushCitation(ctx, {
        id: `doc:${doc.id}`,
        scope: 'user',
        sourceType: docKind,
        sourceId: doc.id,
        title: doc.title,
        snippet: doc.data.summary.slice(0, 200) || `Entry file: ${doc.entryFile ?? MAIN_ENTRY_FILE}`,
      });
      return {
        found: true,
        id: doc.id,
        title: doc.title,
        documentKind: docKind,
        entryFile: doc.entryFile ?? MAIN_ENTRY_FILE,
        template: doc.template,
        data: doc.data,
        files: (doc.files ?? []).map((f) => ({
          path: f.path,
          contentPreview: f.content.slice(0, 2800),
          totalLength: f.content.length,
        })),
        updatedAt: doc.updatedAt,
      };
    }

    case 'get_job_tracker_overview': {
      const jobs = await getJobs(ctx);
      const statusFilter =
        typeof rawArgs.statusFilter === 'string' ? rawArgs.statusFilter.trim().toLowerCase() : '';
      const filtered = statusFilter
        ? jobs.filter((j) => j.status.toLowerCase() === statusFilter)
        : jobs;
      return {
        summary: summarizeJobApplications(jobs),
        count: filtered.length,
        jobs: filtered.slice(0, 25).map((j) => ({
          id: j.id,
          company: j.company,
          role: j.role,
          status: j.status,
          appliedDate: j.appliedDate,
          nextRoundAt: j.nextRoundAt,
          resumeTitle: j.resumeTitle,
          rounds: j.rounds,
          notes: j.notes,
        })),
      };
    }

    case 'get_ats_reports_history': {
      if (!env.isSupabaseConfigured) {
        return { count: 0, reports: [], note: 'No saved ATS history in offline mode.' };
      }
      const limit = typeof rawArgs.limit === 'number' ? Math.min(15, Math.max(1, rawArgs.limit)) : 5;
      const supabase = getSupabaseAdmin();
      const { data } = await supabase
        .from('ats_reports')
        .select('id, resume_id, overall_score, target_role, created_at, report_payload')
        .eq('user_id', ctx.userId)
        .order('created_at', { ascending: false })
        .limit(limit);

      const rows = (data ?? []) as Array<{
        id: string;
        resume_id: string | null;
        overall_score: number;
        target_role: string;
        created_at: string;
        report_payload?: {
          keywordDetails?: Array<{ term: string; status: string }>;
          benchmark?: { aiExecutiveSummary?: string };
        };
      }>;
      return {
        count: rows.length,
        reports: rows.map((r) => ({
          id: r.id,
          resumeId: r.resume_id,
          overallScore: Number(r.overall_score),
          targetRole: r.target_role,
          createdAt: r.created_at,
          executiveSummary: r.report_payload?.benchmark?.aiExecutiveSummary ?? '',
          missingKeywords: (r.report_payload?.keywordDetails ?? [])
            .filter((k) => k.status === 'missing')
            .map((k) => k.term)
            .slice(0, 12),
        })),
      };
    }

    case 'get_growth_and_interview_stats': {
      if (!env.isSupabaseConfigured) {
        const docs = await getResumes(ctx);
        return {
          resumesCount: docs.length,
          currentStreakDays: 0,
          interviewSessionsCount: 0,
          recentSessions: [],
        };
      }
      const supabase = getSupabaseAdmin();
      const [sessionsRes, practiceRes, atsRes, jobs] = await Promise.all([
        supabase
          .from('interview_sessions')
          .select('*')
          .eq('user_id', ctx.userId)
          .order('completed_at', { ascending: false })
          .limit(10),
        supabase
          .from('daily_practice_logs')
          .select('*')
          .eq('user_id', ctx.userId)
          .order('practice_date', { ascending: false })
          .limit(30),
        supabase
          .from('ats_reports')
          .select('overall_score, target_role, created_at')
          .eq('user_id', ctx.userId)
          .order('created_at', { ascending: false })
          .limit(5),
        getJobs(ctx).catch(() => []),
      ]);

      const sessions = (sessionsRes.data ?? []) as Array<{
        id: string;
        target_role: string;
        difficulty: string;
        overall_score_pct: number;
        integrity_score_pct: number;
        weak_topics: unknown;
        completed_at: string;
      }>;
      const practice = (practiceRes.data ?? []) as Array<{
        practice_date: string;
        actions_count: number;
      }>;
      const avgInterviewPct =
        sessions.length > 0
          ? Math.round(sessions.reduce((s, r) => s + Number(r.overall_score_pct), 0) / sessions.length)
          : 0;
      const weakTopicFreq = new Map<string, number>();
      for (const s of sessions) {
        if (Array.isArray(s.weak_topics)) {
          for (const t of s.weak_topics) {
            const k = String(t).trim();
            if (k) weakTopicFreq.set(k, (weakTopicFreq.get(k) ?? 0) + 1);
          }
        }
      }

      return {
        interviewSessionsCount: sessions.length,
        averageInterviewScorePct: avgInterviewPct,
        recentSessions: sessions.slice(0, 5),
        topWeakTopics: Array.from(weakTopicFreq.entries())
          .sort((a, b) => b[1] - a[1])
          .slice(0, 8)
          .map(([topic, count]) => ({ topic, count })),
        activePracticeDaysLast30: practice.filter((p) => Number(p.actions_count) > 0).length,
        recentAtsScores: atsRes.data ?? [],
        jobSummary: summarizeJobApplications(jobs),
      };
    }

    default:
      return null;
  }
}
