import crypto from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import {
  deleteUserSourceChunks,
  indexUserJob,
  scheduleBackgroundIndex,
} from '../ai/index.js';
import { requireAuth } from '../middleware/auth.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import {
  deleteUserJob,
  getUserJobById,
  inferStatusFromRoundName,
  listUserJobs,
  normalizeIsoTimestamp,
  sanitizeHttpUrl,
  summarizeJobApplications,
  upsertUserJob,
} from '../services/jobRepo.js';
import { incrementDailyPractice } from '../services/resumeRepo.js';
import type {
  JobApplication,
  JobApplicationStatus,
  JobRoundItem,
} from '../types/domain.js';

export const jobsRouter = Router();
jobsRouter.use(requireAuth);

const JOB_STATUS_VALUES = [
  'applied',
  'screening',
  'assessment',
  'interviewing',
  'hr',
  'offer',
  'rejected',
  'withdrawn',
] as const;

const ROUND_STATUS_VALUES = [
  'scheduled',
  'cleared',
  'pending_result',
  'failed',
  'cancelled',
] as const;

const WORK_MODE_VALUES = ['remote', 'hybrid', 'onsite'] as const;

const roundPayloadSchema = z.object({
  id: z.string().trim().min(1).max(64).optional(),
  name: z.string().trim().min(1).max(100),
  scheduledAt: z.string().trim().nullish(),
  meetingUrl: z.string().trim().max(500).nullish(),
  status: z.enum(ROUND_STATUS_VALUES).default('scheduled'),
  notes: z.string().max(1000).optional().default(''),
});

const createJobSchema = z.object({
  company: z.string().trim().min(1).max(120),
  role: z.string().trim().min(1).max(140),
  jobUrl: z.string().trim().max(500).nullish(),
  location: z.string().trim().max(120).nullish(),
  workMode: z.enum(WORK_MODE_VALUES).nullish(),
  salary: z.string().trim().max(80).nullish(),
  resumeId: z.string().trim().max(120).nullish(),
  resumeTitle: z.string().trim().max(160).nullish(),
  status: z.enum(JOB_STATUS_VALUES).default('applied'),
  appliedDate: z
    .string()
    .trim()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .optional(),
  notes: z.string().max(2500).optional().default(''),
  initialRound: z
    .object({
      name: z.string().trim().min(1).max(100),
      scheduledAt: z.string().trim().nullish(),
      meetingUrl: z.string().trim().max(500).nullish(),
      notes: z.string().max(1000).optional().default(''),
    })
    .nullish(),
});

const updateJobSchema = z.object({
  company: z.string().trim().min(1).max(120).optional(),
  role: z.string().trim().min(1).max(140).optional(),
  jobUrl: z.string().trim().max(500).nullish(),
  location: z.string().trim().max(120).nullish(),
  workMode: z.enum(WORK_MODE_VALUES).nullish(),
  salary: z.string().trim().max(80).nullish(),
  resumeId: z.string().trim().max(120).nullish(),
  resumeTitle: z.string().trim().max(160).nullish(),
  status: z.enum(JOB_STATUS_VALUES).optional(),
  appliedDate: z
    .string()
    .trim()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .optional(),
  notes: z.string().max(2500).optional(),
  rounds: z.array(roundPayloadSchema).max(25).optional(),
});

const scheduleRoundSchema = z.object({
  name: z.string().trim().min(1).max(100),
  scheduledAt: z.string().trim().nullish(),
  meetingUrl: z.string().trim().max(500).nullish(),
  status: z.enum(ROUND_STATUS_VALUES).default('scheduled'),
  notes: z.string().max(1000).optional().default(''),
  nextJobStatus: z.enum(JOB_STATUS_VALUES).optional(),
});

const updateRoundSchema = z.object({
  name: z.string().trim().min(1).max(100).optional(),
  scheduledAt: z.string().trim().nullish(),
  meetingUrl: z.string().trim().max(500).nullish(),
  status: z.enum(ROUND_STATUS_VALUES).optional(),
  notes: z.string().max(1000).optional(),
  jobStatus: z.enum(JOB_STATUS_VALUES).optional(),
});

jobsRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const userId = req.auth!.user.id;
    const jobs = await listUserJobs(userId);
    res.json({
      jobs,
      summary: summarizeJobApplications(jobs),
    });
  }),
);

jobsRouter.post(
  '/',
  asyncHandler(async (req, res) => {
    const parsed = createJobSchema.parse(req.body);
    const userId = req.auth!.user.id;
    const nowIso = new Date().toISOString();
    const appliedDate = parsed.appliedDate ?? nowIso.slice(0, 10);

    const rounds: JobRoundItem[] = [
      {
        id: `rnd-${crypto.randomUUID().slice(0, 8)}`,
        name: 'Applied',
        scheduledAt: null,
        meetingUrl: null,
        status: 'cleared',
        notes: '',
        updatedAt: nowIso,
      },
    ];

    let initialStatus: JobApplicationStatus = parsed.status;
    if (parsed.initialRound && parsed.initialRound.name.trim()) {
      const rndName = parsed.initialRound.name.trim();
      rounds.push({
        id: `rnd-${crypto.randomUUID().slice(0, 8)}`,
        name: rndName,
        scheduledAt: normalizeIsoTimestamp(parsed.initialRound.scheduledAt),
        meetingUrl: sanitizeHttpUrl(parsed.initialRound.meetingUrl),
        status: 'scheduled',
        notes: parsed.initialRound.notes ?? '',
        updatedAt: nowIso,
      });
      if (initialStatus === 'applied') {
        initialStatus = inferStatusFromRoundName(rndName, initialStatus);
      }
    }

    const newJob: JobApplication = {
      id: `job-${crypto.randomUUID().slice(0, 12)}`,
      userId,
      company: parsed.company,
      role: parsed.role,
      jobUrl: sanitizeHttpUrl(parsed.jobUrl),
      location: parsed.location?.trim() || null,
      workMode: parsed.workMode ?? null,
      salary: parsed.salary?.trim() || null,
      resumeId: parsed.resumeId?.trim() || null,
      resumeTitle: parsed.resumeTitle?.trim() || null,
      status: initialStatus,
      appliedDate,
      notes: parsed.notes,
      rounds,
      createdAt: nowIso,
      updatedAt: nowIso,
    };

    const saved = await upsertUserJob(userId, newJob);
    scheduleBackgroundIndex('job-create', () => indexUserJob(userId, saved));
    await incrementDailyPractice(userId, 'resume').catch(() => {});
    const allJobs = await listUserJobs(userId);
    res.status(201).json({
      job: saved,
      summary: summarizeJobApplications(allJobs),
    });
  }),
);

jobsRouter.patch(
  '/:id',
  asyncHandler(async (req, res) => {
    const parsed = updateJobSchema.parse(req.body);
    const userId = req.auth!.user.id;
    const jobId = String(req.params.id);
    const existing = await getUserJobById(userId, jobId);
    const nowIso = new Date().toISOString();

    const updated: JobApplication = {
      ...existing,
      company: parsed.company ?? existing.company,
      role: parsed.role ?? existing.role,
      jobUrl: parsed.jobUrl !== undefined ? sanitizeHttpUrl(parsed.jobUrl) : existing.jobUrl,
      location: parsed.location !== undefined ? parsed.location?.trim() || null : existing.location,
      workMode: parsed.workMode !== undefined ? parsed.workMode : existing.workMode,
      salary: parsed.salary !== undefined ? parsed.salary?.trim() || null : existing.salary,
      resumeId: parsed.resumeId !== undefined ? parsed.resumeId?.trim() || null : existing.resumeId,
      resumeTitle:
        parsed.resumeTitle !== undefined
          ? parsed.resumeTitle?.trim() || null
          : existing.resumeTitle,
      status: parsed.status ?? existing.status,
      appliedDate: parsed.appliedDate ?? existing.appliedDate,
      notes: parsed.notes ?? existing.notes,
      rounds: parsed.rounds
        ? parsed.rounds.map((r) => ({
            id: r.id || `rnd-${crypto.randomUUID().slice(0, 8)}`,
            name: r.name,
            scheduledAt: normalizeIsoTimestamp(r.scheduledAt),
            meetingUrl: sanitizeHttpUrl(r.meetingUrl),
            status: r.status,
            notes: r.notes ?? '',
            updatedAt: nowIso,
          }))
        : existing.rounds,
      updatedAt: nowIso,
    };

    const saved = await upsertUserJob(userId, updated);
    scheduleBackgroundIndex('job-update', () => indexUserJob(userId, saved));
    const allJobs = await listUserJobs(userId);
    res.json({
      job: saved,
      summary: summarizeJobApplications(allJobs),
    });
  }),
);

jobsRouter.post(
  '/:id/rounds',
  asyncHandler(async (req, res) => {
    const parsed = scheduleRoundSchema.parse(req.body);
    const userId = req.auth!.user.id;
    const jobId = String(req.params.id);
    const existing = await getUserJobById(userId, jobId);
    const nowIso = new Date().toISOString();

    const newRound: JobRoundItem = {
      id: `rnd-${crypto.randomUUID().slice(0, 8)}`,
      name: parsed.name,
      scheduledAt: normalizeIsoTimestamp(parsed.scheduledAt),
      meetingUrl: sanitizeHttpUrl(parsed.meetingUrl),
      status: parsed.status,
      notes: parsed.notes,
      updatedAt: nowIso,
    };

    const nextStatus =
      parsed.nextJobStatus ?? inferStatusFromRoundName(parsed.name, existing.status);

    const saved = await upsertUserJob(userId, {
      ...existing,
      status: nextStatus,
      rounds: [...existing.rounds, newRound],
      updatedAt: nowIso,
    });
    scheduleBackgroundIndex('job-round-create', () => indexUserJob(userId, saved));
    await incrementDailyPractice(userId, 'resume').catch(() => {});
    const allJobs = await listUserJobs(userId);
    res.status(201).json({
      job: saved,
      summary: summarizeJobApplications(allJobs),
    });
  }),
);

jobsRouter.patch(
  '/:id/rounds/:roundId',
  asyncHandler(async (req, res) => {
    const parsed = updateRoundSchema.parse(req.body);
    const userId = req.auth!.user.id;
    const jobId = String(req.params.id);
    const roundId = String(req.params.roundId);
    const existing = await getUserJobById(userId, jobId);
    const idx = existing.rounds.findIndex((r) => r.id === roundId);
    if (idx < 0) {
      throw new AppError(404, 'ROUND_NOT_FOUND', 'Interview round was not found.');
    }

    const nowIso = new Date().toISOString();
    const cur = existing.rounds[idx];
    const nextRound: JobRoundItem = {
      ...cur,
      name: parsed.name ?? cur.name,
      scheduledAt:
        parsed.scheduledAt !== undefined
          ? normalizeIsoTimestamp(parsed.scheduledAt)
          : cur.scheduledAt,
      meetingUrl:
        parsed.meetingUrl !== undefined ? sanitizeHttpUrl(parsed.meetingUrl) : cur.meetingUrl,
      status: parsed.status ?? cur.status,
      notes: parsed.notes !== undefined ? parsed.notes : cur.notes,
      updatedAt: nowIso,
    };

    const nextRounds = [...existing.rounds];
    nextRounds[idx] = nextRound;

    let nextJobStatus = parsed.jobStatus ?? existing.status;
    if (!parsed.jobStatus && nextRound.status === 'cleared' && existing.status === 'applied') {
      nextJobStatus = inferStatusFromRoundName(nextRound.name, existing.status);
    }

    const saved = await upsertUserJob(userId, {
      ...existing,
      status: nextJobStatus,
      rounds: nextRounds,
      updatedAt: nowIso,
    });
    scheduleBackgroundIndex('job-round-update', () => indexUserJob(userId, saved));
    const allJobs = await listUserJobs(userId);
    res.json({
      job: saved,
      summary: summarizeJobApplications(allJobs),
    });
  }),
);

jobsRouter.delete(
  '/:id',
  asyncHandler(async (req, res) => {
    const userId = req.auth!.user.id;
    const jobId = String(req.params.id);
    await deleteUserJob(userId, jobId);
    scheduleBackgroundIndex('job-delete', () => deleteUserSourceChunks(userId, 'job', jobId));
    const allJobs = await listUserJobs(userId);
    res.json({
      deletedId: jobId,
      summary: summarizeJobApplications(allJobs),
    });
  }),
);
