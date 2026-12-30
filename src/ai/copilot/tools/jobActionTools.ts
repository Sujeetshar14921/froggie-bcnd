import crypto from 'node:crypto';
import { env } from '../../../config/env.js';
import {
  deleteUserJob,
  inferStatusFromRoundName,
  normalizeIsoTimestamp,
  sanitizeHttpUrl,
  upsertUserJob,
} from '../../../services/jobRepo.js';
import { incrementDailyPractice } from '../../../services/resumeRepo.js';
import type {
  JobApplication,
  JobApplicationStatus,
  JobRoundItem,
  JobRoundStatus,
} from '../../../types/domain.js';
import { deleteUserSourceChunks, indexUserJob, scheduleBackgroundIndex } from '../../rag/ragStore.js';
import type { AiToolDefinition } from '../../types.js';
import {
  resolveTargetJob,
  resolveTargetResume,
  type CopilotExecutionContext,
} from './sharedToolHelpers.js';

export const JOB_ACTION_TOOL_DEFINITIONS: AiToolDefinition[] = [
  {
    name: 'create_job_application',
    description: 'Creates a new job application entry in Job Tracker, optionally scheduling an initial interview round.',
    parameters: {
      type: 'object',
      properties: {
        company: { type: 'string' },
        role: { type: 'string' },
        status: {
          type: 'string',
          enum: ['applied', 'screening', 'assessment', 'interviewing', 'hr', 'offer', 'rejected', 'withdrawn'],
        },
        location: { type: 'string' },
        workMode: { type: 'string', enum: ['remote', 'hybrid', 'onsite'] },
        salary: { type: 'string' },
        jobUrl: { type: 'string' },
        resumeId: { type: 'string' },
        notes: { type: 'string' },
        initialRoundName: { type: 'string', description: 'e.g. Technical Round 1 or Online Assessment' },
        initialRoundScheduledAt: {
          type: 'string',
          description: 'ISO-8601 date/time string if user mentioned a date/time.',
        },
      },
      required: ['company', 'role'],
    },
  },
  {
    name: 'schedule_job_round',
    description: 'Adds and schedules a new interview round on an existing tracked job application.',
    parameters: {
      type: 'object',
      properties: {
        jobId: { type: 'string', description: 'Job ID or omit if specifying company.' },
        company: { type: 'string', description: 'Company name lookup fallback if jobId not known.' },
        roundName: { type: 'string' },
        scheduledAt: { type: 'string', description: 'ISO-8601 date/time string.' },
        meetingUrl: { type: 'string' },
        notes: { type: 'string' },
      },
      required: ['roundName'],
    },
  },
  {
    name: 'update_job_or_round_status',
    description: 'Updates a job application status or marks a specific round cleared/failed/cancelled.',
    parameters: {
      type: 'object',
      properties: {
        jobId: { type: 'string' },
        company: { type: 'string' },
        status: {
          type: 'string',
          enum: ['applied', 'screening', 'assessment', 'interviewing', 'hr', 'offer', 'rejected', 'withdrawn'],
        },
        roundId: { type: 'string' },
        roundName: { type: 'string' },
        roundStatus: {
          type: 'string',
          enum: ['scheduled', 'cleared', 'pending_result', 'failed', 'cancelled'],
        },
        notes: { type: 'string' },
      },
    },
  },
  {
    name: 'delete_job_application',
    description:
      'Deletes a tracked job application. Always triggers an explicit user confirmation card before deleting.',
    parameters: {
      type: 'object',
      properties: {
        jobId: { type: 'string' },
        company: { type: 'string' },
        confirmed: { type: 'boolean' },
      },
    },
  },
];

export async function executeJobActionTool(
  ctx: CopilotExecutionContext,
  toolName: string,
  rawArgs: Record<string, unknown>,
  options?: { allowDestructiveWithConfirmFlag?: boolean },
): Promise<Record<string, unknown> | null> {
  switch (toolName) {
    case 'create_job_application': {
      const company = String(rawArgs.company ?? '').trim();
      const role = String(rawArgs.role ?? '').trim();
      if (!company || !role) {
        return { created: false, error: 'Company and role are required.' };
      }

      const nowIso = new Date().toISOString();
      const validStatuses = new Set<JobApplicationStatus>([
        'applied',
        'screening',
        'assessment',
        'interviewing',
        'hr',
        'offer',
        'rejected',
        'withdrawn',
      ]);
      const requestedStatus = String(rawArgs.status ?? 'applied') as JobApplicationStatus;
      const rounds: JobRoundItem[] = [];
      let status: JobApplicationStatus = validStatuses.has(requestedStatus)
        ? requestedStatus
        : 'applied';

      if (typeof rawArgs.initialRoundName === 'string' && rawArgs.initialRoundName.trim()) {
        const roundName = rawArgs.initialRoundName.trim();
        rounds.push({
          id: `rnd-${crypto.randomUUID().slice(0, 8)}`,
          name: roundName,
          scheduledAt: normalizeIsoTimestamp(rawArgs.initialRoundScheduledAt),
          meetingUrl: null,
          status: 'scheduled',
          notes: '',
          updatedAt: nowIso,
        });
        if (status === 'applied') {
          status = inferStatusFromRoundName(roundName, status);
        }
      }

      const linkedResume =
        typeof rawArgs.resumeId === 'string'
          ? await resolveTargetResume(ctx, rawArgs.resumeId)
          : null;

      const job: JobApplication = {
        id: `job-${crypto.randomUUID().slice(0, 12)}`,
        userId: ctx.userId,
        company: company.slice(0, 120),
        role: role.slice(0, 140),
        jobUrl: sanitizeHttpUrl(rawArgs.jobUrl),
        location: typeof rawArgs.location === 'string' ? rawArgs.location.trim().slice(0, 120) : null,
        workMode:
          rawArgs.workMode === 'remote' ||
          rawArgs.workMode === 'hybrid' ||
          rawArgs.workMode === 'onsite'
            ? rawArgs.workMode
            : null,
        salary: typeof rawArgs.salary === 'string' ? rawArgs.salary.trim().slice(0, 80) : null,
        resumeId: linkedResume?.id ?? null,
        resumeTitle: linkedResume?.title ?? null,
        status,
        appliedDate: nowIso.slice(0, 10),
        nextRoundAt: null,
        notes: typeof rawArgs.notes === 'string' ? rawArgs.notes.slice(0, 2500) : '',
        rounds,
        createdAt: nowIso,
        updatedAt: nowIso,
      };

      const saved = ctx.repos?.upsertJob
        ? await ctx.repos.upsertJob(ctx.userId, job)
        : await upsertUserJob(ctx.userId, job);

      scheduleBackgroundIndex('copilot-job', () => indexUserJob(ctx.userId, saved));
      if (env.isSupabaseConfigured) {
        await incrementDailyPractice(ctx.userId, 'resume').catch(() => {});
      }

      ctx.clientActions.push({
        type: 'invalidate_tags',
        tags: ['Jobs', 'GrowthAnalytics'],
      });
      ctx.clientActions.push({
        type: 'show_toast',
        message: `Added ${saved.company} — ${saved.role} to Job Tracker`,
        tone: 'success',
      });

      return { created: true, job: saved };
    }

    case 'schedule_job_round': {
      const roundName = String(rawArgs.roundName ?? '').trim();
      if (!roundName) return { scheduled: false, error: 'roundName is required.' };

      const targetJob = await resolveTargetJob(
        ctx,
        typeof rawArgs.jobId === 'string' ? rawArgs.jobId : undefined,
        typeof rawArgs.company === 'string' ? rawArgs.company : undefined,
      );
      if (!targetJob) {
        return { scheduled: false, error: 'Matching job application not found.' };
      }

      const nowIso = new Date().toISOString();
      const newRound: JobRoundItem = {
        id: `rnd-${crypto.randomUUID().slice(0, 8)}`,
        name: roundName.slice(0, 100),
        scheduledAt: normalizeIsoTimestamp(rawArgs.scheduledAt),
        meetingUrl: sanitizeHttpUrl(rawArgs.meetingUrl),
        status: 'scheduled',
        notes: typeof rawArgs.notes === 'string' ? rawArgs.notes.slice(0, 1000) : '',
        updatedAt: nowIso,
      };

      const updated: JobApplication = {
        ...targetJob,
        status: inferStatusFromRoundName(roundName, targetJob.status),
        rounds: [...targetJob.rounds, newRound],
        updatedAt: nowIso,
      };

      const saved = ctx.repos?.upsertJob
        ? await ctx.repos.upsertJob(ctx.userId, updated)
        : await upsertUserJob(ctx.userId, updated);

      scheduleBackgroundIndex('copilot-round', () => indexUserJob(ctx.userId, saved));
      ctx.clientActions.push({
        type: 'invalidate_tags',
        tags: ['Jobs', 'GrowthAnalytics'],
      });
      ctx.clientActions.push({
        type: 'show_toast',
        message: `Scheduled "${newRound.name}" for ${saved.company}`,
        tone: 'success',
      });

      return { scheduled: true, job: saved, addedRound: newRound };
    }

    case 'update_job_or_round_status': {
      const targetJob = await resolveTargetJob(
        ctx,
        typeof rawArgs.jobId === 'string' ? rawArgs.jobId : undefined,
        typeof rawArgs.company === 'string' ? rawArgs.company : undefined,
      );
      if (!targetJob) {
        return { updated: false, error: 'Matching job application not found.' };
      }

      const nowIso = new Date().toISOString();
      let nextRounds = [...targetJob.rounds];
      const roundId = typeof rawArgs.roundId === 'string' ? rawArgs.roundId.trim() : '';
      const roundName = typeof rawArgs.roundName === 'string' ? rawArgs.roundName.trim().toLowerCase() : '';
      const validRoundStatuses = new Set<JobRoundStatus>([
        'scheduled',
        'cleared',
        'pending_result',
        'failed',
        'cancelled',
      ]);
      const nextRoundStatus =
        typeof rawArgs.roundStatus === 'string' &&
        validRoundStatuses.has(rawArgs.roundStatus as JobRoundStatus)
          ? (rawArgs.roundStatus as JobRoundStatus)
          : undefined;

      if ((roundId || roundName) && nextRoundStatus) {
        nextRounds = nextRounds.map((r) => {
          const isMatch =
            (roundId && r.id === roundId) ||
            (roundName && r.name.toLowerCase().includes(roundName));
          return isMatch
            ? {
                ...r,
                status: nextRoundStatus,
                ...(typeof rawArgs.notes === 'string' ? { notes: rawArgs.notes.slice(0, 1000) } : {}),
                updatedAt: nowIso,
              }
            : r;
        });
      }

      const validStatuses = new Set<JobApplicationStatus>([
        'applied',
        'screening',
        'assessment',
        'interviewing',
        'hr',
        'offer',
        'rejected',
        'withdrawn',
      ]);
      const nextStatus =
        typeof rawArgs.status === 'string' && validStatuses.has(rawArgs.status as JobApplicationStatus)
          ? (rawArgs.status as JobApplicationStatus)
          : targetJob.status;

      const saved = ctx.repos?.upsertJob
        ? await ctx.repos.upsertJob(ctx.userId, {
            ...targetJob,
            status: nextStatus,
            rounds: nextRounds,
            updatedAt: nowIso,
          })
        : await upsertUserJob(ctx.userId, {
            ...targetJob,
            status: nextStatus,
            rounds: nextRounds,
            updatedAt: nowIso,
          });

      scheduleBackgroundIndex('copilot-job-update', () => indexUserJob(ctx.userId, saved));
      ctx.clientActions.push({
        type: 'invalidate_tags',
        tags: ['Jobs', 'GrowthAnalytics'],
      });
      return { updated: true, job: saved };
    }

    case 'delete_job_application': {
      const targetJob = await resolveTargetJob(
        ctx,
        typeof rawArgs.jobId === 'string' ? rawArgs.jobId : undefined,
        typeof rawArgs.company === 'string' ? rawArgs.company : undefined,
      );
      if (!targetJob) {
        return { deleted: false, error: 'Matching job application not found.' };
      }

      const isConfirmed =
        Boolean(options?.allowDestructiveWithConfirmFlag) && rawArgs.confirmed === true;

      if (!isConfirmed) {
        const confirmationId = `conf-${crypto.randomUUID().slice(0, 10)}`;
        ctx.pendingConfirmations.push({
          confirmationId,
          toolName: 'delete_job_application',
          title: `Delete job application at ${targetJob.company}?`,
          description: `This permanently deletes "${targetJob.company} — ${targetJob.role}" and all its scheduled rounds.`,
          dangerLevel: 'high',
          arguments: {
            jobId: targetJob.id,
            company: targetJob.company,
            confirmed: true,
          },
        });
        return {
          requiresConfirmation: true,
          confirmationId,
          message: `Waiting for explicit user confirmation to delete job "${targetJob.company} — ${targetJob.role}".`,
        };
      }

      if (ctx.repos?.deleteJob) {
        await ctx.repos.deleteJob(ctx.userId, targetJob.id);
      } else {
        await deleteUserJob(ctx.userId, targetJob.id);
      }
      scheduleBackgroundIndex('copilot-job-delete', () =>
        deleteUserSourceChunks(ctx.userId, 'job', targetJob.id),
      );
      ctx.clientActions.push({ type: 'invalidate_tags', tags: ['Jobs', 'GrowthAnalytics'] });
      ctx.clientActions.push({
        type: 'show_toast',
        message: `Deleted ${targetJob.company} from Job Tracker`,
        tone: 'info',
      });
      return { deleted: true, deletedId: targetJob.id, company: targetJob.company };
    }

    default:
      return null;
  }
}
