import { Router } from 'express';
import { z } from 'zod';
import { optionalAuth } from '../middleware/auth.js';
import { asyncHandler } from '../middleware/errorHandler.js';
import { uploadEndpointLimiter } from '../middleware/rateLimiter.js';
import { compileLatexProject } from '../services/latexCompiler.js';

export const latexRouter = Router();
latexRouter.use(optionalAuth, uploadEndpointLimiter);

const projectFileSchema = z.object({
  path: z.string().trim().min(1).max(200),
  content: z.string(),
});

const compileBodySchema = z
  .object({
    source: z.string().optional(),
    files: z.array(projectFileSchema).max(120).optional(),
    entryFile: z.string().trim().optional(),
    template: z.string().optional(),
    returnPdf: z.boolean().optional().default(true),
  })
  .refine(
    (data) => Boolean((data.source && data.source.trim()) || (data.files && data.files.length > 0)),
    { message: 'LaTeX source or project files are required.' },
  );

latexRouter.post(
  '/compile',
  asyncHandler(async (req, res) => {
    const parsed = compileBodySchema.parse(req.body);
    const result = await compileLatexProject({
      source: parsed.source,
      files: parsed.files,
      entryFile: parsed.entryFile,
      template: parsed.template,
      returnPdf: parsed.returnPdf,
    });

    const { pdfBuffer: _omitBuf, ...jsonPayload } = result;
    res.json(jsonPayload);
  }),
);
