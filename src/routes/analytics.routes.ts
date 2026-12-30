import { Router } from 'express';
import { z } from 'zod';
import { indexUserInterviewSession, scheduleBackgroundIndex } from '../ai/index.js';
import { getSupabaseAdmin } from '../lib/supabase.js';
import { requireAuth } from '../middleware/auth.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import { incrementDailyPractice, listUserResumes } from '../services/resumeRepo.js';
import {
  resolveDocumentKindFromEntryFile,
  type DailyPracticeDay,
  type GrowthAnalyticsSnapshot,
  type InterviewSessionSummary,
  type ResumeFormValues,
} from '../types/domain.js';

export const analyticsRouter = Router();
analyticsRouter.use(requireAuth);

function formatIsoDay(date: Date): string {
  const y = date.getUTCFullYear();
  const m = String(date.getUTCMonth() + 1).padStart(2, '0');
  const d = String(date.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

function getShortDayName(date: Date): string {
  return date.toLocaleDateString('en-US', { weekday: 'short', timeZone: 'UTC' });
}

function computeBasicResumeScore(data: ResumeFormValues): number {
  let score = 0;
  if (
    data.personal.fullName.trim().length > 1 &&
    data.personal.email.includes('@') &&
    data.personal.phone.trim().length >= 7
  ) {
    score += 30;
  } else if (data.personal.fullName.trim()) {
    score += 12;
  }
  const hasMetrics = data.experience.some((ex) => /\d+(%|x|k|\+|ms|s)?/i.test(ex.bullets));
  score += hasMetrics ? 25 : data.experience.length > 0 ? 10 : 0;

  const hasCore =
    data.summary.trim().length >= 30 &&
    data.skills.languages.trim().length > 0 &&
    data.education.some((e) => e.school.trim().length > 0);
  score += hasCore ? 20 : 8;

  const hasImpact = data.achievements.length > 0 && data.links.length > 0;
  score += hasImpact ? 11 : data.links.length > 0 ? 5 : 0;

  if (data.certifications.length > 0) score += 6;
  if (
    data.projects.length > 0 &&
    data.projects.every((p) => p.link.trim().startsWith('http://') || p.link.trim().startsWith('https://'))
  ) {
    score += 8;
  }
  return Math.min(100, score);
}

async function computeUserGrowthSnapshot(userId: string): Promise<GrowthAnalyticsSnapshot> {
  const supabase = getSupabaseAdmin();

  const [resumes, sessionsRes, practiceRes, atsRes] = await Promise.all([
    listUserResumes(userId),
    supabase
      .from('interview_sessions')
      .select('*')
      .eq('user_id', userId)
      .order('completed_at', { ascending: false }),
    supabase
      .from('daily_practice_logs')
      .select('*')
      .eq('user_id', userId)
      .order('practice_date', { ascending: true }),
    supabase
      .from('ats_reports')
      .select('overall_score, created_at')
      .eq('user_id', userId)
      .order('created_at', { ascending: true }),
  ]);

  const practiceRows = (practiceRes.data ?? []) as Array<{
    practice_date: string;
    actions_count: number;
    interviews_count: number;
    resume_updates_count: number;
  }>;
  const practiceByDate = new Map(practiceRows.map((r) => [r.practice_date, r]));

  const today = new Date();
  const last7Days: DailyPracticeDay[] = [];
  for (let offset = 6; offset >= 0; offset -= 1) {
    const dt = new Date(today);
    dt.setUTCDate(today.getUTCDate() - offset);
    const iso = formatIsoDay(dt);
    const row = practiceByDate.get(iso);
    const actionsCount = Number(row?.actions_count ?? 0);
    last7Days.push({
      dateIso: iso,
      dayShort: getShortDayName(dt),
      practiced: actionsCount > 0,
      actionsCount,
      interviewsCount: Number(row?.interviews_count ?? 0),
      resumeUpdatesCount: Number(row?.resume_updates_count ?? 0),
    });
  }

  const activeDateSet = new Set(
    practiceRows.filter((r) => Number(r.actions_count) > 0).map((r) => r.practice_date),
  );
  let currentStreakDays = 0;
  const streakCursor = new Date(
    Date.UTC(today.getUTCFullYear(), today.getUTCMonth(), today.getUTCDate()),
  );
  if (!activeDateSet.has(formatIsoDay(streakCursor))) {
    streakCursor.setUTCDate(streakCursor.getUTCDate() - 1);
  }
  while (activeDateSet.has(formatIsoDay(streakCursor))) {
    currentStreakDays += 1;
    streakCursor.setUTCDate(streakCursor.getUTCDate() - 1);
  }

  let longestStreakDays = currentStreakDays;
  let running = 0;
  let prevTime: number | null = null;
  for (const row of practiceRows) {
    if (Number(row.actions_count) <= 0) continue;
    const t = new Date(`${row.practice_date}T00:00:00Z`).getTime();
    if (prevTime !== null && t - prevTime === 86400000) {
      running += 1;
    } else {
      running = 1;
    }
    if (running > longestStreakDays) longestStreakDays = running;
    prevTime = t;
  }

  const yearAgo = new Date(today);
  yearAgo.setUTCDate(today.getUTCDate() - 365);
  const yearCutoffIso = formatIsoDay(yearAgo);
  const activityHistory: DailyPracticeDay[] = practiceRows
    .filter((r) => Number(r.actions_count) > 0 && r.practice_date >= yearCutoffIso)
    .map((r) => {
      const dt = new Date(`${r.practice_date}T00:00:00Z`);
      const actionsCount = Number(r.actions_count ?? 0);
      return {
        dateIso: r.practice_date,
        dayShort: getShortDayName(dt),
        practiced: actionsCount > 0,
        actionsCount,
        interviewsCount: Number(r.interviews_count ?? 0),
        resumeUpdatesCount: Number(r.resume_updates_count ?? 0),
      };
    });

  const totalActiveDays = activeDateSet.size;
  const totalActionsCount = practiceRows.reduce(
    (sum, r) => sum + Number(r.actions_count ?? 0),
    0,
  );

  const todayEntry = last7Days[last7Days.length - 1];
  const resumeFixesAppliedCount = practiceRows.reduce(
    (sum, r) => sum + Number(r.resume_updates_count ?? 0),
    0,
  );

  const resumeDocs = resumes.filter(
    (r) => resolveDocumentKindFromEntryFile(r.entryFile) === 'resume',
  );
  const currentResumeScores = resumeDocs.map((r) => computeBasicResumeScore(r.data));
  const resumeCurrentAvgScore =
    currentResumeScores.length > 0
      ? Math.round(currentResumeScores.reduce((a, b) => a + b, 0) / currentResumeScores.length)
      : 0;

  const atsReports = (atsRes.data ?? []) as Array<{ overall_score: number }>;
  const resumeInitialAvgScore =
    atsReports.length > 0 ? Number(atsReports[0].overall_score) : resumeCurrentAvgScore;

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

  const allSessions: InterviewSessionSummary[] = sessionRows.map((row) => ({
    id: row.id,
    resumeTitle: row.resume_title,
    targetRole: row.target_role,
    difficulty: row.difficulty,
    completedAt: row.completed_at,
    overallScorePct: Number(row.overall_score_pct),
    integrityScorePct: Number(row.integrity_score_pct),
    answeredCount: Number(row.answered_count),
    coachedCount: Number(row.coached_count),
    weakTopics: Array.isArray(row.weak_topics) ? (row.weak_topics as string[]) : [],
    transcript: Array.isArray(row.transcript)
      ? (row.transcript as InterviewSessionSummary['transcript'])
      : [],
    proctorEvents: Array.isArray(row.proctor_events)
      ? (row.proctor_events as InterviewSessionSummary['proctorEvents'])
      : [],
  }));

  const interviewSessionsCount = allSessions.length;
  const interviewInitialScorePct =
    interviewSessionsCount > 0
      ? allSessions[allSessions.length - 1].overallScorePct
      : 0;
  const interviewCurrentAvgPct =
    interviewSessionsCount > 0
      ? Math.round(
          allSessions.reduce((acc, s) => acc + s.overallScorePct, 0) / interviewSessionsCount,
        )
      : 0;
  const averageIntegrityPct =
    interviewSessionsCount > 0
      ? Math.round(
          allSessions.reduce((acc, s) => acc + s.integrityScorePct, 0) / interviewSessionsCount,
        )
      : 100;

  return {
    updatedAt: new Date().toISOString(),
    currentStreakDays,
    longestStreakDays,
    practicedToday: todayEntry.practiced,
    todayActionsCount: todayEntry.actionsCount,
    dailyGoalActions: 2,
    totalActiveDays,
    totalActionsCount,
    resumeInitialAvgScore,
    resumeCurrentAvgScore,
    resumeFixesAppliedCount,
    interviewSessionsCount,
    interviewInitialScorePct,
    interviewCurrentAvgPct,
    averageIntegrityPct,
    last7Days,
    activityHistory,
    recentSessions: allSessions.slice(0, 10),
  };
}

const practiceSchema = z.object({
  kind: z.enum(['resume-edit', 'ats-fix']),
});

const createSessionSchema = z.object({
  id: z.string().min(1),
  resumeTitle: z.string().min(1),
  targetRole: z.string().min(1),
  difficulty: z.enum(['junior', 'mid', 'senior']),
  completedAt: z.string().optional(),
  overallScorePct: z.number().min(0).max(100),
  integrityScorePct: z.number().min(0).max(100),
  answeredCount: z.number().int().min(0),
  coachedCount: z.number().int().min(0),
  weakTopics: z.array(z.string()).default([]),
  transcript: z.array(z.record(z.unknown())).default([]),
  proctorEvents: z.array(z.record(z.unknown())).default([]),
});

analyticsRouter.get(
  '/growth',
  asyncHandler(async (req, res) => {
    const snapshot = await computeUserGrowthSnapshot(req.auth!.user.id);
    res.json(snapshot);
  }),
);

analyticsRouter.post(
  '/practice',
  asyncHandler(async (req, res) => {
    const parsed = practiceSchema.parse(req.body);
    await incrementDailyPractice(
      req.auth!.user.id,
      parsed.kind === 'ats-fix' ? 'ats' : 'resume',
    );
    const snapshot = await computeUserGrowthSnapshot(req.auth!.user.id);
    res.json(snapshot);
  }),
);

analyticsRouter.post(
  '/sessions',
  asyncHandler(async (req, res) => {
    const parsed = createSessionSchema.parse(req.body);
    const userId = req.auth!.user.id;
    const supabase = getSupabaseAdmin();

    const completedAt = parsed.completedAt ?? new Date().toISOString();
    const { error } = await supabase.from('interview_sessions').upsert(
      {
        id: parsed.id,
        user_id: userId,
        resume_title: parsed.resumeTitle,
        target_role: parsed.targetRole,
        difficulty: parsed.difficulty,
        overall_score_pct: Math.round(parsed.overallScorePct),
        integrity_score_pct: Math.round(parsed.integrityScorePct),
        answered_count: parsed.answeredCount,
        coached_count: parsed.coachedCount,
        weak_topics: parsed.weakTopics,
        transcript: parsed.transcript,
        proctor_events: parsed.proctorEvents,
        completed_at: completedAt,
      },
      { onConflict: 'id' },
    );

    if (error) {
      throw new AppError(500, 'INTERVIEW_SAVE_FAILED', error.message);
    }

    scheduleBackgroundIndex('interview-session', () =>
      indexUserInterviewSession(userId, {
        id: parsed.id,
        resumeTitle: parsed.resumeTitle,
        targetRole: parsed.targetRole,
        difficulty: parsed.difficulty,
        completedAt,
        overallScorePct: Math.round(parsed.overallScorePct),
        integrityScorePct: Math.round(parsed.integrityScorePct),
        answeredCount: parsed.answeredCount,
        coachedCount: parsed.coachedCount,
        weakTopics: parsed.weakTopics,
        transcript: parsed.transcript as unknown as InterviewSessionSummary['transcript'],
        proctorEvents:
          parsed.proctorEvents as unknown as InterviewSessionSummary['proctorEvents'],
      }),
    );

    await incrementDailyPractice(userId, 'interview');
    const snapshot = await computeUserGrowthSnapshot(userId);
    res.status(201).json(snapshot);
  }),
);
