import { Router } from 'express';
import { env } from '../config/env.js';
import { getSeedTemplates } from '../data/defaultTemplates.js';
import { getSupabaseAdmin } from '../lib/supabase.js';
import { requireAuth } from '../middleware/auth.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import { compileLatexProject } from '../services/latexCompiler.js';
import {
  type ProjectFile,
  RESUME_ENTRY_FILE,
  resolveDocumentKindFromEntryFile,
  type DocumentKind,
  type ServerTemplateItem,
} from '../types/domain.js';

export const templatesRouter = Router();
templatesRouter.use(requireAuth);

interface TemplateRow {
  id: string;
  name: string;
  description: string | null;
  category: string | null;
  thumbnail_url: string | null;
  tex_source: string | null;
  files: unknown;
  entry_file: string | null;
  folders: unknown;
  accent_hex: string | null;
  secondary_hex?: string | null;
  supports_photo: boolean | null;
  is_published: boolean | null;
  updated_at: string | null;
}

const templatePdfCache = new Map<string, { versionKey: string; buffer: Buffer }>();

export function resolveTemplateDocumentKind(row: {
  entry_file?: string | null;
}): DocumentKind {
  return resolveDocumentKindFromEntryFile(row.entry_file);
}

export function mapTemplateRow(row: TemplateRow): ServerTemplateItem {
  const entryFile = row.entry_file || RESUME_ENTRY_FILE;
  return {
    id: row.id,
    name: row.name,
    ...(row.description ? { description: row.description } : {}),
    ...(row.category ? { category: row.category } : {}),
    documentKind: resolveTemplateDocumentKind({ entry_file: entryFile }),
    ...(row.thumbnail_url ? { thumbnailUrl: row.thumbnail_url } : {}),
    ...(row.tex_source ? { texSource: row.tex_source } : {}),
    ...(Array.isArray(row.files) ? { files: row.files as ServerTemplateItem['files'] } : {}),
    entryFile,
    folders: Array.isArray(row.folders) ? (row.folders as string[]) : [],
    accentHex: row.accent_hex || '#059669',
    ...(row.secondary_hex ? { secondaryHex: row.secondary_hex } : {}),
    supportsPhoto: Boolean(row.supports_photo),
    isPublished: Boolean(row.is_published),
    ...(row.updated_at ? { updatedAt: row.updated_at } : {}),
  };
}

templatesRouter.get(
  '/',
  asyncHandler(async (_req, res) => {
    if (!env.isSupabaseConfigured) {
      res.json([]);
      return;
    }

    const supabase = getSupabaseAdmin();
    const { data, error } = await supabase
      .from('templates')
      .select('*')
      .eq('is_published', true)
      .order('updated_at', { ascending: false });

    if (error) {
      throw new AppError(500, 'TEMPLATES_FETCH_FAILED', error.message);
    }

    res.json((data ?? []).map((row) => mapTemplateRow(row as TemplateRow)));
  }),
);

templatesRouter.get(
  '/:id/preview.pdf',
  asyncHandler(async (req, res) => {
    const templateId = String(req.params.id ?? '').trim();
    if (!templateId) {
      throw new AppError(400, 'INVALID_TEMPLATE_ID', 'Template ID is required.');
    }

    let entryFile = RESUME_ENTRY_FILE;
    let source = '';
    let files: ProjectFile[] = [];
    let versionKey = 'seed';

    if (env.isSupabaseConfigured) {
      const supabase = getSupabaseAdmin();
      const { data } = await supabase
        .from('templates')
        .select('id, tex_source, files, entry_file, updated_at')
        .eq('id', templateId)
        .maybeSingle();

      if (data) {
        entryFile = (data.entry_file as string | null) || RESUME_ENTRY_FILE;
        source = (data.tex_source as string | null) || '';
        files = Array.isArray(data.files) ? (data.files as ProjectFile[]) : [];
        versionKey = (data.updated_at as string | null) || 'db';
      }
    }

    if (!source && files.length === 0) {
      const seed = getSeedTemplates().find((t) => t.id === templateId);
      if (!seed) {
        throw new AppError(404, 'TEMPLATE_NOT_FOUND', `Template "${templateId}" was not found.`);
      }
      entryFile = seed.entry_file;
      source = seed.tex_source;
      files = seed.files;
    }

    const cached = templatePdfCache.get(templateId);
    if (cached && cached.versionKey === versionKey) {
      res.setHeader('Content-Type', 'application/pdf');
      res.setHeader('Cache-Control', 'public, max-age=3600');
      res.send(cached.buffer);
      return;
    }

    const compiled = await compileLatexProject({
      source,
      files,
      entryFile,
      returnPdf: true,
    });

    if (!compiled.success || !compiled.pdfBuffer) {
      throw new AppError(
        500,
        'TEMPLATE_PREVIEW_COMPILE_FAILED',
        compiled.diagnostic?.title ?? 'Failed to compile template preview PDF.',
      );
    }

    templatePdfCache.set(templateId, { versionKey, buffer: compiled.pdfBuffer });
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Cache-Control', 'public, max-age=3600');
    res.send(compiled.pdfBuffer);
  }),
);
