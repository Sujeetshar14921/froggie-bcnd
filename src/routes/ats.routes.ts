import { Router } from 'express';
import mammoth from 'mammoth';
import multer from 'multer';
import pdfParse from 'pdf-parse';
import { z } from 'zod';
import { env } from '../config/env.js';
import { indexUserAtsReport, scheduleBackgroundIndex } from '../ai/index.js';
import { getSupabaseAdmin } from '../lib/supabase.js';
import { requireAuth } from '../middleware/auth.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import { uploadEndpointLimiter } from '../middleware/rateLimiter.js';
import {
  extractPlainTextFromResume,
  hashString,
  runAtsAnalysisEngine,
} from '../services/atsEngine.js';
import type { AtsComparisonResult, ResumeDocument } from '../types/domain.js';

export const atsRouter = Router();
atsRouter.use(requireAuth);

const resumeUpload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: env.maxUploadBytes },
});

function hasPdfMagicBytes(buf: Buffer): boolean {
  return buf.subarray(0, 16).toString('latin1').includes('%PDF-');
}

function hasZipMagicBytes(buf: Buffer): boolean {
  return buf.length >= 4 && buf[0] === 0x50 && buf[1] === 0x4b && buf[2] === 0x03 && buf[3] === 0x04;
}

function looksLikePlainText(buf: Buffer): boolean {
  const sample = buf.subarray(0, Math.min(buf.length, 4096));
  for (let i = 0; i < sample.length; i += 1) {
    if (sample[i] === 0) return false;
  }
  return true;
}

atsRouter.post(
  '/parse-upload',
  uploadEndpointLimiter,
  resumeUpload.single('file'),
  asyncHandler(async (req, res) => {
    const file = req.file;
    if (!file) {
      throw new AppError(400, 'FILE_REQUIRED', 'Upload a .pdf, .docx, .tex, or .txt resume file.');
    }

    const lowerName = file.originalname.toLowerCase();
    const isPdf = lowerName.endsWith('.pdf');
    const isDocx = lowerName.endsWith('.docx');
    const isText = lowerName.endsWith('.tex') || lowerName.endsWith('.txt');

    if (!isPdf && !isDocx && !isText) {
      throw new AppError(
        400,
        'UNSUPPORTED_FORMAT',
        'Unsupported format. Upload a .pdf, .docx, .tex, or .txt resume (max 5 MB).',
      );
    }

    if (file.size === 0) {
      throw new AppError(422, 'EMPTY_FILE', 'Uploaded file is empty.');
    }

    let extractedText = '';
    const parseWarnings: string[] = [];

    if (isPdf) {
      if (!hasPdfMagicBytes(file.buffer)) {
        throw new AppError(422, 'INVALID_PDF_MAGIC', 'File does not appear to be a valid PDF binary.');
      }
      try {
        const parsed = await pdfParse(file.buffer);
        extractedText = (parsed.text ?? '').trim();
        if (parsed.numpages > 2) {
          parseWarnings.push(`PDF has ${parsed.numpages} pages; consider condensing to 1–2 pages.`);
        }
      } catch {
        throw new AppError(
          422,
          'UNREADABLE_PDF',
          'Could not extract text from this PDF (it may be password-protected or corrupted).',
        );
      }
    } else if (isDocx) {
      if (!hasZipMagicBytes(file.buffer)) {
        throw new AppError(422, 'INVALID_DOCX_MAGIC', 'File is not a valid .docx archive.');
      }
      try {
        const result = await mammoth.extractRawText({ buffer: file.buffer });
        extractedText = (result.value ?? '').trim();
      } catch {
        throw new AppError(422, 'UNREADABLE_DOCX', 'Could not extract text from this .docx file.');
      }
    } else {
      if (!looksLikePlainText(file.buffer)) {
        throw new AppError(422, 'INVALID_TEXT_FILE', 'Uploaded .tex/.txt file contains binary data.');
      }
      extractedText = file.buffer.toString('utf8').trim();
    }

    if (extractedText.replace(/\s+/g, '').length < 25) {
      throw new AppError(
        422,
        'SCANNED_OR_EMPTY_RESUME',
        'We could not extract selectable text from this file (likely an image-only scan). Upload a text-based PDF/DOCX/LaTeX or pick an existing Froggie resume.',
      );
    }

    // Store raw upload privately in Supabase Storage if bucket exists (best-effort)
    if (env.isSupabaseConfigured) {
      try {
        const supabase = getSupabaseAdmin();
        const safeName = file.originalname.replace(/[^a-zA-Z0-9._-]+/g, '_');
        await supabase.storage
          .from('user-uploads')
          .upload(`${req.auth!.user.id}/${Date.now()}_${safeName}`, file.buffer, {
            contentType: file.mimetype || 'application/octet-stream',
            upsert: false,
          });
      } catch {
        // Storage bucket optional during local setup
      }
    }

    res.json({
      fileName: file.originalname,
      fileSizeBytes: file.size,
      extractedText,
      parseWarnings,
    });
  }),
);

const analyzeBodySchema = z.object({
  doc: z.custom<ResumeDocument>((val) => Boolean(val && typeof val === 'object' && 'data' in val)),
  jobDescription: z.string().trim().min(20, 'Paste a job description (at least 20 characters).'),
  acceptedIds: z.array(z.string()).default([]),
  uploadedResume: z
    .object({
      fileName: z.string(),
      extractedText: z.string(),
    })
    .nullable()
    .optional(),
});

atsRouter.post(
  '/analyze',
  asyncHandler(async (req, res) => {
    const parsed = analyzeBodySchema.parse(req.body);
    const userId = req.auth!.user.id;
    const supabase = getSupabaseAdmin();

    const resumeCorpus = parsed.uploadedResume?.extractedText?.trim()
      ? parsed.uploadedResume.extractedText.trim()
      : extractPlainTextFromResume(parsed.doc);
    const resumeHash = hashString(`${resumeCorpus}::${parsed.acceptedIds.join(',')}`);
    const jdHash = hashString(parsed.jobDescription);

    // Cache lookup in Supabase ats_reports
    const { data: cached } = await supabase
      .from('ats_reports')
      .select('report_payload')
      .eq('user_id', userId)
      .eq('resume_hash', resumeHash)
      .eq('jd_hash', jdHash)
      .maybeSingle();

    const cachedPayload = cached?.report_payload as AtsComparisonResult | undefined;
    const isFreshAiCached =
      Boolean(cachedPayload?.engineMeta?.label?.includes('Groq AI ATS Analyzer')) &&
      Boolean(cachedPayload?.suggestions?.some((s) => s.id.startsWith('ai-sug-')));

    if (cachedPayload && (!env.isGroqConfigured || isFreshAiCached)) {
      res.json(cachedPayload);
      return;
    }

    const report = await runAtsAnalysisEngine({
      userId,
      doc: parsed.doc,
      jobDescription: parsed.jobDescription,
      acceptedIds: parsed.acceptedIds,
      uploadedResume: parsed.uploadedResume,
    });

    await supabase.from('ats_reports').upsert(
      {
        user_id: userId,
        resume_id: parsed.doc.id || null,
        resume_hash: resumeHash,
        jd_hash: jdHash,
        overall_score: report.overallScore,
        target_role: report.benchmark.detectedTargetRole,
        report_payload: report,
      },
      { onConflict: 'user_id,resume_hash,jd_hash' },
    );

    scheduleBackgroundIndex('ats-report', () =>
      indexUserAtsReport(userId, `${resumeHash}:${jdHash}`, report, parsed.doc.title),
    );

    res.json(report);
  }),
);
