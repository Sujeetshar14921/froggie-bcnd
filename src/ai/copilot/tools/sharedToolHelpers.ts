import { env } from '../../../config/env.js';
import { getUserJobById, listUserJobs } from '../../../services/jobRepo.js';
import { getUserResumeById, listUserResumes } from '../../../services/resumeRepo.js';
import {
  MAIN_ENTRY_FILE,
  resolveDocumentKindFromEntryFile,
  type JobApplication,
  type ResumeDocument,
} from '../../../types/domain.js';
import type {
  AiCompletionProvider,
  CopilotCitation,
  CopilotClientAction,
  CopilotPendingConfirmation,
  CopilotUiContext,
} from '../../types.js';

export const ALLOWED_NAV_ROUTES: Record<string, string> = {
  dashboard: '/dashboard',
  templates: '/templates',
  studio: '/resume',
  resume: '/resume',
  ats: '/ats',
  interviewer: '/interviewer',
  jobs: '/jobs',
  settings: '/settings',
  home: '/',
};

export interface CopilotExecutionContext {
  userId: string;
  provider: AiCompletionProvider;
  model?: string;
  uiContext?: CopilotUiContext;
  clientActions: CopilotClientAction[];
  pendingConfirmations: CopilotPendingConfirmation[];
  citations: CopilotCitation[];
  /** Optional overrides for isolated unit testing without live Supabase. */
  repos?: {
    listResumes?: (userId: string) => Promise<ResumeDocument[]>;
    getResumeById?: (userId: string, id: string) => Promise<ResumeDocument>;
    saveResume?: (userId: string, doc: ResumeDocument) => Promise<ResumeDocument>;
    deleteResume?: (userId: string, id: string) => Promise<void>;
    listJobs?: (userId: string) => Promise<JobApplication[]>;
    getJobById?: (userId: string, id: string) => Promise<JobApplication>;
    upsertJob?: (userId: string, job: JobApplication) => Promise<JobApplication>;
    deleteJob?: (userId: string, id: string) => Promise<void>;
  };
}

export async function getResumes(ctx: CopilotExecutionContext): Promise<ResumeDocument[]> {
  if (ctx.repos?.listResumes) return ctx.repos.listResumes(ctx.userId);
  if (!env.isSupabaseConfigured) return [];
  return listUserResumes(ctx.userId);
}

export async function resolveTargetResume(
  ctx: CopilotExecutionContext,
  requestedId?: string,
): Promise<ResumeDocument | null> {
  const id = requestedId?.trim() || ctx.uiContext?.activeDocumentId?.trim();
  if (id) {
    if (ctx.repos?.getResumeById) {
      return ctx.repos.getResumeById(ctx.userId, id).catch(() => null);
    }
    if (env.isSupabaseConfigured) {
      const found = await getUserResumeById(ctx.userId, id).catch(() => null);
      if (found) return found;
    }
  }
  const all = await getResumes(ctx);
  if (all.length === 0) return null;
  const preferredResume = all.find(
    (d) => (d.documentKind || resolveDocumentKindFromEntryFile(d.entryFile ?? MAIN_ENTRY_FILE)) === 'resume',
  );
  return preferredResume ?? all[0];
}

export async function getJobs(ctx: CopilotExecutionContext): Promise<JobApplication[]> {
  if (ctx.repos?.listJobs) return ctx.repos.listJobs(ctx.userId);
  return listUserJobs(ctx.userId);
}

export async function resolveTargetJob(
  ctx: CopilotExecutionContext,
  jobId?: string,
  company?: string,
): Promise<JobApplication | null> {
  if (jobId?.trim()) {
    if (ctx.repos?.getJobById) {
      return ctx.repos.getJobById(ctx.userId, jobId.trim()).catch(() => null);
    }
    const found = await getUserJobById(ctx.userId, jobId.trim()).catch(() => null);
    if (found) return found;
  }
  const all = await getJobs(ctx);
  if (company?.trim()) {
    const q = company.trim().toLowerCase();
    return (
      all.find((j) => j.company.toLowerCase() === q) ??
      all.find((j) => j.company.toLowerCase().includes(q)) ??
      null
    );
  }
  return all[0] ?? null;
}

export function normalizeNavRoute(destination: string, documentId?: string): string {
  const trimmed = destination.trim();
  const withoutLeading = trimmed.replace(/^\/+/, '');
  const lower = withoutLeading.toLowerCase().split('?')[0];

  // Handle legacy "/resume/<id>" paths cleanly into Studio "?id=<id>" URL format
  if (lower.startsWith('resume/') && lower.length > 'resume/'.length) {
    const extractedId = withoutLeading.slice('resume/'.length).split('/')[0];
    return `/resume?id=${encodeURIComponent(extractedId)}`;
  }

  let base = ALLOWED_NAV_ROUTES[lower] ?? (trimmed.startsWith('/') ? trimmed : `/${lower}`);
  if (base === '/resume' && documentId?.trim()) {
    base = `/resume?id=${encodeURIComponent(documentId.trim())}`;
  }

  const basePath = base.split('?')[0];
  const validPrefix = Object.values(ALLOWED_NAV_ROUTES).some(
    (prefix) => basePath === prefix || (prefix !== '/' && basePath.startsWith(`${prefix}/`)),
  );
  return validPrefix ? base : '/dashboard';
}

export function pushCitation(ctx: CopilotExecutionContext, citation: CopilotCitation): void {
  if (!ctx.citations.some((c) => c.id === citation.id)) {
    ctx.citations.push(citation);
  }
}
