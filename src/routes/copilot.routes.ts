import { Router } from 'express';
import multer from 'multer';
import { z } from 'zod';
import { aiService } from '../ai/index.js';
import { env } from '../config/env.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';

export const copilotRouter = Router();

const audioUpload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: Math.min(Math.max(env.maxUploadBytes, 10 * 1024 * 1024), 20 * 1024 * 1024),
  },
});

const uiContextSchema = z
  .object({
    currentRoute: z.string().max(200).optional(),
    activeDocumentId: z.string().max(120).optional(),
    activeDocumentTitle: z.string().max(160).optional(),
    activeDocumentKind: z.string().max(60).optional(),
    activeFilePath: z.string().max(200).optional(),
    activeCompileError: z.string().max(600).nullable().optional(),
    activeJobDescriptionPreview: z.string().max(2000).optional(),
    activeAtsScore: z.number().min(0).max(100).nullable().optional(),
    aiLanguage: z.string().max(40).optional(),
    aiVoiceCountry: z.string().max(16).optional(),
    aiVoiceGender: z.enum(['female', 'male']).optional(),
  })
  .optional();

const copilotChatSchema = z.object({
  sessionId: z.string().trim().min(1).max(120).optional(),
  message: z.string().trim().min(1, 'Message cannot be empty.').max(6000),
  voiceMode: z.boolean().optional().default(false),
  uiContext: uiContextSchema,
  model: z.string().trim().optional(),
  provider: z.string().trim().optional(),
});

const copilotConfirmSchema = z.object({
  sessionId: z.string().trim().min(1).max(120).optional(),
  toolName: z.enum(['delete_job_application', 'delete_document']),
  arguments: z.record(z.unknown()),
  provider: z.string().trim().optional(),
});

const ragSearchSchema = z.object({
  query: z.string().trim().min(1, 'Search query is required.').max(1000),
  sourceTypes: z.array(z.string().trim().max(50)).max(12).optional(),
  includeKnowledge: z.boolean().optional().default(true),
  limit: z.number().int().min(1).max(20).optional().default(8),
});

copilotRouter.post(
  '/copilot',
  asyncHandler(async (req, res) => {
    const parsed = copilotChatSchema.parse(req.body);
    const result = await aiService.copilotChat({
      ...parsed,
      userId: req.auth!.user.id,
    });
    res.json(result);
  }),
);

copilotRouter.post(
  '/copilot/stream',
  asyncHandler(async (req, res) => {
    const parsed = copilotChatSchema.parse(req.body);

    res.setHeader('Content-Type', 'text/event-stream; charset=utf-8');
    res.setHeader('Cache-Control', 'no-cache, no-transform');
    res.setHeader('Connection', 'keep-alive');
    res.flushHeaders?.();

    let closed = false;
    req.on('close', () => {
      closed = true;
    });

    const writeEvent = (eventName: string, data: unknown) => {
      if (closed || res.writableEnded) return;
      res.write(`event: ${eventName}\n`);
      res.write(`data: ${JSON.stringify(data)}\n\n`);
    };

    try {
      await aiService.copilotChat(
        {
          ...parsed,
          userId: req.auth!.user.id,
        },
        {
          onEvent: (ev) => {
            writeEvent(ev.type, ev);
          },
        },
      );
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Copilot stream failed.';
      writeEvent('error', { type: 'error', message });
    } finally {
      if (!res.writableEnded) {
        res.end();
      }
    }
  }),
);

copilotRouter.post(
  '/copilot/confirm',
  asyncHandler(async (req, res) => {
    const parsed = copilotConfirmSchema.parse(req.body);
    const result = await aiService.confirmCopilotAction({
      userId: req.auth!.user.id,
      sessionId: parsed.sessionId,
      toolName: parsed.toolName,
      arguments: parsed.arguments,
      provider: parsed.provider,
    });
    res.json(result);
  }),
);

copilotRouter.get(
  '/copilot/sessions',
  asyncHandler(async (req, res) => {
    const sessions = await aiService.listCopilotSessions(req.auth!.user.id);
    res.json({ sessions });
  }),
);

copilotRouter.get(
  '/copilot/sessions/:sessionId/messages',
  asyncHandler(async (req, res) => {
    const sessionId = String(req.params.sessionId);
    const messages = await aiService.getCopilotSessionMessages(req.auth!.user.id, sessionId);
    res.json({ sessionId, messages });
  }),
);

copilotRouter.post(
  '/transcribe',
  audioUpload.fields([
    { name: 'audio', maxCount: 1 },
    { name: 'file', maxCount: 1 },
  ]),
  asyncHandler(async (req, res) => {
    const filesMap = req.files as Record<string, Express.Multer.File[]> | undefined;
    const file = filesMap?.audio?.[0] ?? filesMap?.file?.[0];
    if (!file || !file.buffer?.length) {
      throw new AppError(400, 'AUDIO_REQUIRED', 'Upload a recorded audio clip under field "audio".');
    }

    const rawLang =
      typeof req.body?.language === 'string' && req.body.language.trim()
        ? req.body.language.trim().toLowerCase().slice(0, 16)
        : undefined;
    // Allow Whisper auto-detection for Hinglish/auto/regional English so Hindi+English mixed speech works seamlessly
    const language =
      rawLang && rawLang !== 'auto' && rawLang !== 'hinglish'
        ? rawLang.split('-')[0]
        : undefined;
    const prompt =
      typeof req.body?.prompt === 'string' && req.body.prompt.trim()
        ? req.body.prompt.trim().slice(0, 300)
        : 'Froggie AI Smart Studio, resume, cover letter, LaTeX, ATS score, mock interview, job tracker, Naukri, LinkedIn, Razorpay, Swiggy, Google, batao, dikhao, karo, add job, open dashboard.';

    const result = await aiService.transcribeVoice({
      buffer: file.buffer,
      fileName: file.originalname || 'voice-command.wav',
      mimeType: file.mimetype || 'audio/wav',
      language,
      prompt,
      userId: req.auth!.user.id,
    });

    res.json(result);
  }),
);

copilotRouter.post(
  '/rag/search',
  asyncHandler(async (req, res) => {
    const parsed = ragSearchSchema.parse(req.body);
    const result = await aiService.searchRag(req.auth!.user.id, parsed.query, {
      sourceTypes: parsed.sourceTypes,
      includeKnowledge: parsed.includeKnowledge,
      limit: parsed.limit,
    });
    res.json(result);
  }),
);

copilotRouter.post(
  '/rag/reindex',
  asyncHandler(async (req, res) => {
    const stats = await aiService.reindexUserRag(req.auth!.user.id);
    res.json(stats);
  }),
);
