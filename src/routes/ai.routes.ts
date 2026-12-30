import { Router } from 'express';
import { z } from 'zod';
import { aiService } from '../ai/index.js';
import { copilotRouter } from './copilot.routes.js';
import { requireAuth } from '../middleware/auth.js';
import { asyncHandler } from '../middleware/errorHandler.js';
import type { ResumeDocument } from '../types/domain.js';

export const aiRouter = Router();

// Dedicated AI health & capability discovery endpoints (no AI request rate limiter)
aiRouter.get('/health', (_req, res) => {
  res.json({
    status: 'ok',
    ...aiService.getCapabilities(),
    timestamp: new Date().toISOString(),
  });
});

aiRouter.get('/capabilities', (_req, res) => {
  res.json(aiService.getCapabilities());
});

// Protect all generative AI mutations behind authenticated user sessions without artificial throttling
aiRouter.use(requireAuth);

const fixLatexSchema = z.object({
  filePath: z.string().trim().min(1),
  latexSource: z.string().min(1),
  issueTitle: z.string().trim().min(1),
  issueDescription: z.string().default(''),
  targetLine: z.number().int().positive().optional(),
  provider: z.string().trim().min(1).optional(),
  model: z.string().optional(),
});

const optimizeAtsSchema = z.object({
  target: z.enum(['mistake', 'suggestion', 'optimize-all', 'keyword']),
  doc: z.custom<ResumeDocument>((val) => Boolean(val && typeof val === 'object' && 'data' in val)),
  latexSource: z.string().default(''),
  jobDescription: z.string().trim().min(1),
  mistake: z.record(z.unknown()).optional(),
  suggestion: z.record(z.unknown()).optional(),
  targetKeyword: z.string().optional(),
  targetKeywordStatus: z.enum(['missing', 'partial', 'unproven']).optional(),
  missingKeywords: z.array(z.string()).optional(),
  provider: z.string().trim().min(1).optional(),
  model: z.string().optional(),
});

const tailorResumeSchema = z.object({
  sourceDoc: z.custom<ResumeDocument>((val) => Boolean(val && typeof val === 'object' && 'data' in val)),
  jobDescription: z.string().trim().min(20),
  targetRole: z.string().optional(),
  provider: z.string().trim().min(1).optional(),
  model: z.string().optional(),
});

const coverLetterSchema = z.object({
  sourceDoc: z.custom<ResumeDocument>((val) => Boolean(val && typeof val === 'object' && 'data' in val)),
  jobDescription: z.string().trim().min(20),
  targetRole: z.string().optional(),
  companyName: z.string().optional(),
  tone: z.enum(['professional', 'enthusiastic', 'concise']).optional(),
  provider: z.string().trim().min(1).optional(),
  model: z.string().optional(),
});

const generateQuestionsSchema = z.object({
  resumeTitle: z.string().trim().min(1),
  resumeCorpus: z.string().trim().min(20),
  targetRole: z.string().optional(),
  jobDescription: z.string().optional(),
  difficulty: z.enum(['junior', 'mid', 'senior']).default('mid'),
  language: z.string().trim().optional(),
  languageLabel: z.string().trim().optional(),
  voiceCountry: z.string().trim().max(16).optional(),
  voiceGender: z.enum(['female', 'male']).optional(),
  provider: z.string().trim().min(1).optional(),
  model: z.string().optional(),
});

const evaluateTurnSchema = z.object({
  question: z.object({
    id: z.string(),
    index: z.number(),
    category: z.string(),
    topic: z.string(),
    prompt: z.string(),
    idealKeyPoints: z.array(z.string()),
    modelAnswer: z.string(),
  }),
  candidateAnswer: z.string().trim().min(1),
  resumeTitle: z.string().trim().min(1),
  resumeCorpus: z.string().trim().min(1),
  difficulty: z.enum(['junior', 'mid', 'senior']).default('mid'),
  wantsTeachOrSkip: z.boolean().default(false),
  language: z.string().trim().optional(),
  languageLabel: z.string().trim().optional(),
  voiceCountry: z.string().trim().max(16).optional(),
  voiceGender: z.enum(['female', 'male']).optional(),
  conversationHistory: z
    .array(z.object({ speaker: z.string(), text: z.string() }))
    .max(12)
    .optional(),
  nextQuestionPrompt: z.string().optional(),
  provider: z.string().trim().min(1).optional(),
  model: z.string().optional(),
});

aiRouter.post(
  '/fix-latex',
  asyncHandler(async (req, res) => {
    const parsed = fixLatexSchema.parse(req.body);
    const result = await aiService.fixLatex({
      ...parsed,
      userId: req.auth!.user.id,
    });
    res.json(result);
  }),
);

aiRouter.post(
  '/optimize-ats',
  asyncHandler(async (req, res) => {
    const parsed = optimizeAtsSchema.parse(req.body);
    const result = await aiService.optimizeAts({
      ...parsed,
      userId: req.auth!.user.id,
    });
    res.json(result);
  }),
);

aiRouter.post(
  '/tailor-resume',
  asyncHandler(async (req, res) => {
    const parsed = tailorResumeSchema.parse(req.body);
    const result = await aiService.tailorResume({
      ...parsed,
      userId: req.auth!.user.id,
    });
    res.json(result);
  }),
);

aiRouter.post(
  '/generate-cover-letter',
  asyncHandler(async (req, res) => {
    const parsed = coverLetterSchema.parse(req.body);
    const result = await aiService.generateCoverLetter({
      ...parsed,
      userId: req.auth!.user.id,
    });
    res.json(result);
  }),
);

aiRouter.post(
  '/interviewer/questions',
  asyncHandler(async (req, res) => {
    const parsed = generateQuestionsSchema.parse(req.body);
    const result = await aiService.generateInterviewQuestions({
      ...parsed,
      userId: req.auth!.user.id,
    });
    res.json(result);
  }),
);

aiRouter.post(
  '/interviewer/evaluate',
  asyncHandler(async (req, res) => {
    const parsed = evaluateTurnSchema.parse(req.body);
    const result = await aiService.evaluateInterviewTurn({
      ...parsed,
      userId: req.auth!.user.id,
    });
    res.json(result);
  }),
);

aiRouter.use('/', copilotRouter);
