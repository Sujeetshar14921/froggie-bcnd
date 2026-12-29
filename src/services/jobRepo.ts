import crypto from 'node:crypto';
import { getSupabaseAdmin } from '../lib/supabase.js';
import { AppError } from '../middleware/errorHandler.js';
import type {
  JobApplication,
  JobApplicationStatus,
  JobRoundItem,
  JobRoundStatus,
  JobTrackerSummary,
  JobWorkMode,
  NextScheduledRoundHighlight,
} from '../types/domain.js';

export interface JobRow {
  id: string;
  user_id: string;
  company: string;
  role: string;
  job_url: string | null;
  location: string | null;
  work_mode: JobWorkMode | null;
  salary: string | null;
  resume_id: string | null;
  resume_title: string | null;
  status: JobApplicationStatus;
  applied_date: string;
  next_round_at: string | null;
  notes: string;
  rounds: unknown;
  created_at: string;
  updated_at: string;
}

const ACTIVE_IN_PROGRESS_STATUSES = new Set<JobApplicationStatus>([
  'screening',
  'assessment',
  'interviewing',
  'hr',
]);

const CLOSED_STATUSES = new Set<JobApplicationStatus>(['offer', 'rejected', 'withdrawn']);

export function sanitizeHttpUrl(raw: unknown): string | null {
  if (typeof raw !== 'string') return null;
  const trimmed = raw.trim();
  if (!trimmed) return null;
  const withProtocol = /^https?:\/\//i.test(trimmed) ? trimmed : `https://${trimmed}`;
  try {
    const parsed = new URL(withProtocol);
    if (parsed.protocol === 'http:' || parsed.protocol === 'https:') {
      return parsed.toString();
    }
  } catch {
    return null;
  }
  return null;
}

export function normalizeIsoTimestamp(raw: unknown): string | null {
  if (typeof raw !== 'string' || !raw.trim()) return null;
  const ts = Date.parse(raw);
  if (Number.isNaN(ts)) return null;
  return new Date(ts).toISOString();
}

export function normalizeJobRounds(raw: unknown): JobRoundItem[] {
  if (!Array.isArray(raw)) return [];
  const validStatuses = new Set<JobRoundStatus>([
    'scheduled',
    'cleared',
    'pending_result',
    'failed',
    'cancelled',
  ]);
  const nowIso = new Date().toISOString();

  return raw
    .filter((item): item is Record<string, unknown> => Boolean(item && typeof item === 'object'))
    .map((item) => {
      const rawStatus = String(item.status ?? 'scheduled') as JobRoundStatus;
      return {
        id:
          typeof item.id === 'string' && item.id.trim()
            ? item.id.trim()
            : `rnd-${crypto.randomUUID().slice(0, 8)}`,
        name: String(item.name ?? 'Interview Round').trim().slice(0, 100) || 'Interview Round',
        scheduledAt: normalizeIsoTimestamp(item.scheduledAt),
        meetingUrl: sanitizeHttpUrl(item.meetingUrl),
        status: validStatuses.has(rawStatus) ? rawStatus : 'scheduled',
        notes: typeof item.notes === 'string' ? item.notes.slice(0, 1000) : '',
        updatedAt:
          typeof item.updatedAt === 'string' && item.updatedAt.trim() ? item.updatedAt : nowIso,
      };
    });
}

export function computeNextRoundAt(
  rounds: JobRoundItem[],
  status: JobApplicationStatus,
): string | null {
  if (CLOSED_STATUSES.has(status)) return null;
  const scheduledTimes = rounds
    .filter((r) => r.status === 'scheduled' && r.scheduledAt)
    .map((r) => Date.parse(r.scheduledAt!))
    .filter((ms) => !Number.isNaN(ms))
    .sort((a, b) => a - b);

  return scheduledTimes.length > 0 ? new Date(scheduledTimes[0]).toISOString() : null;
}

export function inferStatusFromRoundName(
  roundName: string,
  currentStatus: JobApplicationStatus,
): JobApplicationStatus {
  if (CLOSED_STATUSES.has(currentStatus)) return currentStatus;
  if (/offer/i.test(roundName)) return 'interviewing';
  if (/\b(?:hr|culture|managerial|executive|final)\b/i.test(roundName)) return 'hr';
  if (/\b(?:oa|online\s*assessment|assessment|assignment|coding\s*test|test)\b/i.test(roundName)) {
    return 'assessment';
  }
  if (/\b(?:screen|recruiter|intro|phone)\b/i.test(roundName)) {
    return currentStatus === 'applied' ? 'screening' : currentStatus;
  }
  return 'interviewing';
}

export function summarizeJobApplications(jobs: JobApplication[]): JobTrackerSummary {
  let appliedCount = 0;
  let inProgressCount = 0;
  let offersCount = 0;
  let rejectedCount = 0;
  let scheduledCount = 0;

  let nextScheduledJob: NextScheduledRoundHighlight | null = null;
  let earliestMs = Number.POSITIVE_INFINITY;

  for (const job of jobs) {
    if (job.status === 'applied') appliedCount += 1;
    else if (ACTIVE_IN_PROGRESS_STATUSES.has(job.status)) inProgressCount += 1;
    else if (job.status === 'offer') offersCount += 1;
    else if (job.status === 'rejected' || job.status === 'withdrawn') rejectedCount += 1;

    if (!CLOSED_STATUSES.has(job.status)) {
      const upcomingRounds = job.rounds.filter((r) => r.status === 'scheduled' && r.scheduledAt);
      if (upcomingRounds.length > 0) {
        scheduledCount += 1;
      }
      for (const rnd of upcomingRounds) {
        const ms = Date.parse(rnd.scheduledAt!);
        if (!Number.isNaN(ms) && ms < earliestMs) {
          earliestMs = ms;
          nextScheduledJob = {
            jobId: job.id,
            company: job.company,
            role: job.role,
            roundName: rnd.name,
            scheduledAt: rnd.scheduledAt!,
            meetingUrl: rnd.meetingUrl ?? null,
          };
        }
      }
    }
  }

  return {
    totalApplications: jobs.length,
    appliedCount,
    inProgressCount,
    offersCount,
    rejectedCount,
    scheduledCount,
    nextScheduledJob,
  };
}

function mapRowToJob(row: JobRow): JobApplication {
  const rounds = normalizeJobRounds(row.rounds);
  const nextRoundAt = row.next_round_at ?? computeNextRoundAt(rounds, row.status);
  return {
    id: row.id,
    userId: row.user_id,
    company: row.company,
    role: row.role,
    jobUrl: row.job_url,
    location: row.location,
    workMode: row.work_mode,
    salary: row.salary,
    resumeId: row.resume_id,
    resumeTitle: row.resume_title,
    status: row.status,
    appliedDate: row.applied_date,
    nextRoundAt,
    notes: row.notes ?? '',
    rounds,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

function isMissingJobsTableError(error: { code?: string; message?: string } | null): boolean {
  if (!error) return false;
  const code = (error.code ?? '').toUpperCase();
  const msg = (error.message ?? '').toLowerCase();
  return (
    code === '42P01' ||
    code === 'PGRST205' ||
    (msg.includes('job_applications') &&
      (msg.includes('does not exist') || msg.includes('schema cache') || msg.includes('not find')))
  );
}

async function readFallbackJobs(userId: string): Promise<JobApplication[]> {
  const supabase = getSupabaseAdmin();
  const { data, error } = await supabase
    .from('profiles')
    .select('preferences')
    .eq('id', userId)
    .maybeSingle();

  if (error) {
    throw new AppError(500, 'JOBS_FETCH_FAILED', error.message);
  }
  const prefs = (data?.preferences ?? {}) as Record<string, unknown>;
  const list = Array.isArray(prefs.jobApplications) ? prefs.jobApplications : [];
  return (list as JobApplication[]).map((j) => {
    const rounds = normalizeJobRounds(j.rounds);
    return {
      ...j,
      rounds,
      nextRoundAt: computeNextRoundAt(rounds, j.status),
    };
  });
}

async function writeFallbackJobs(userId: string, jobs: JobApplication[]): Promise<void> {
  const supabase = getSupabaseAdmin();
  const { data } = await supabase
    .from('profiles')
    .select('preferences')
    .eq('id', userId)
    .maybeSingle();

  const prefs = (data?.preferences && typeof data.preferences === 'object'
    ? data.preferences
    : {}) as Record<string, unknown>;

  const { error } = await supabase
    .from('profiles')
    .update({
      preferences: {
        ...prefs,
        jobApplications: jobs,
      },
      updated_at: new Date().toISOString(),
    })
    .eq('id', userId);

  if (error) {
    throw new AppError(500, 'JOBS_SAVE_FAILED', error.message);
  }
}

export async function listUserJobs(userId: string): Promise<JobApplication[]> {
  const supabase = getSupabaseAdmin();
  const { data, error } = await supabase
    .from('job_applications')
    .select('*')
    .eq('user_id', userId)
    .order('updated_at', { ascending: false });

  if (error) {
    if (isMissingJobsTableError(error)) {
      const fallback = await readFallbackJobs(userId);
      return fallback.sort(
        (a, b) => new Date(b.updatedAt).getTime() - new Date(a.updatedAt).getTime(),
      );
    }
    throw new AppError(500, 'JOBS_FETCH_FAILED', error.message);
  }

  return ((data ?? []) as JobRow[]).map(mapRowToJob);
}

export async function upsertUserJob(userId: string, job: JobApplication): Promise<JobApplication> {
  const supabase = getSupabaseAdmin();
  const normalizedRounds = normalizeJobRounds(job.rounds);
  const nextRoundAt = computeNextRoundAt(normalizedRounds, job.status);
  const cleanJob: JobApplication = {
    ...job,
    userId,
    rounds: normalizedRounds,
    nextRoundAt,
  };

  const { data, error } = await supabase
    .from('job_applications')
    .upsert(
      {
        id: cleanJob.id,
        user_id: userId,
        company: cleanJob.company,
        role: cleanJob.role,
        job_url: cleanJob.jobUrl ?? null,
        location: cleanJob.location ?? null,
        work_mode: cleanJob.workMode ?? null,
        salary: cleanJob.salary ?? null,
        resume_id: cleanJob.resumeId ?? null,
        resume_title: cleanJob.resumeTitle ?? null,
        status: cleanJob.status,
        applied_date: cleanJob.appliedDate,
        next_round_at: nextRoundAt,
        notes: cleanJob.notes,
        rounds: normalizedRounds,
        created_at: cleanJob.createdAt,
        updated_at: cleanJob.updatedAt,
      },
      { onConflict: 'id' },
    )
    .select('*')
    .single();

  if (error) {
    if (isMissingJobsTableError(error)) {
      const list = await readFallbackJobs(userId);
      const next = [cleanJob, ...list.filter((item) => item.id !== cleanJob.id)];
      await writeFallbackJobs(userId, next);
      return cleanJob;
    }
    throw new AppError(500, 'JOB_SAVE_FAILED', error.message);
  }

  return mapRowToJob(data as JobRow);
}

export async function getUserJobById(userId: string, jobId: string): Promise<JobApplication> {
  const jobs = await listUserJobs(userId);
  const match = jobs.find((j) => j.id === jobId);
  if (!match) {
    throw new AppError(404, 'JOB_NOT_FOUND', 'Job application was not found.');
  }
  return match;
}

export async function deleteUserJob(userId: string, jobId: string): Promise<void> {
  const supabase = getSupabaseAdmin();
  const { error } = await supabase
    .from('job_applications')
    .delete()
    .eq('user_id', userId)
    .eq('id', jobId);

  if (error) {
    if (isMissingJobsTableError(error)) {
      const list = await readFallbackJobs(userId);
      await writeFallbackJobs(
        userId,
        list.filter((item) => item.id !== jobId),
      );
      return;
    }
    throw new AppError(500, 'JOB_DELETE_FAILED', error.message);
  }
}
