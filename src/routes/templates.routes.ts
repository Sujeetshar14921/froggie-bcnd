import crypto from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Router } from 'express';
import { env } from '../config/env.js';
import { getSupabaseAdmin } from '../lib/supabase.js';
import { requireAuth } from '../middleware/auth.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import { compileLatexProject } from '../services/latexCompiler.js';
import {
  type ProjectFile,
  MAIN_ENTRY_FILE,
  resolveBuiltInTemplateDocumentKind,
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
  document_kind?: string | null;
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
const previewCompileInFlight = new Map<string, Promise<Buffer>>();
const MAX_CONCURRENT_PREVIEW_COMPILES = 3;
let activePreviewCompiles = 0;
const previewCompileWaiters: Array<() => void> = [];
const PREVIEW_DISK_CACHE_DIR = path.resolve(
  path.dirname(fileURLToPath(import.meta.url)),
  '../../.tex-cache/preview-pdfs',
);

function getSafeCacheId(templateId: string): string {
  return templateId.replace(/[^a-zA-Z0-9._-]+/g, '_') || 'template';
}

function getPreviewDiskCachePath(templateId: string, versionKey: string): string {
  return path.join(PREVIEW_DISK_CACHE_DIR, `${getSafeCacheId(templateId)}--${versionKey}.pdf`);
}

export function invalidateTemplatePreviewCache(templateId?: string): void {
  if (templateId) {
    templatePdfCache.delete(templateId);
    const prefix = `${getSafeCacheId(templateId)}--`;
    void fs
      .readdir(PREVIEW_DISK_CACHE_DIR)
      .then((entries) =>
        Promise.all(
          entries
            .filter((name) => name.startsWith(prefix))
            .map((name) => fs.unlink(path.join(PREVIEW_DISK_CACHE_DIR, name)).catch(() => {})),
        ),
      )
      .catch(() => {});
    return;
  }
  templatePdfCache.clear();
  void fs.rm(PREVIEW_DISK_CACHE_DIR, { recursive: true, force: true }).catch(() => {});
}

function sanitizeThumbnailUrl(raw: string | null | undefined): string | undefined {
  if (!raw) return undefined;
  const trimmed = raw.trim();
  if (/^https?:\/\//i.test(trimmed) || /^data:image\//i.test(trimmed)) {
    return trimmed;
  }
  return undefined;
}

function computeTemplateVersionKey(
  entryFile: string,
  source: string,
  files: ProjectFile[],
): string {
  return crypto
    .createHash('sha1')
    .update(entryFile)
    .update('\0')
    .update(source)
    .update('\0')
    .update(JSON.stringify(files))
    .digest('hex')
    .slice(0, 12);
}

async function withPreviewCompileSlot<T>(task: () => Promise<T>): Promise<T> {
  if (activePreviewCompiles >= MAX_CONCURRENT_PREVIEW_COMPILES) {
    await new Promise<void>((resolve) => {
      previewCompileWaiters.push(resolve);
    });
  }
  activePreviewCompiles += 1;
  try {
    return await task();
  } finally {
    activePreviewCompiles -= 1;
    const next = previewCompileWaiters.shift();
    if (next) next();
  }
}

function parseJsonArrayField<T>(raw: unknown): T[] | null {
  if (Array.isArray(raw)) return raw as T[];
  if (typeof raw === 'string' && raw.trim()) {
    try {
      const parsed = JSON.parse(raw) as unknown;
      if (Array.isArray(parsed)) return parsed as T[];
    } catch {
      // Ignore malformed JSON string
    }
  }
  return null;
}

function normalizeDbTemplateProject(row: {
  tex_source?: string | null;
  files?: unknown;
  entry_file?: string | null;
  folders?: unknown;
}): {
  entryFile: string;
  source: string;
  files: ProjectFile[];
  folders: string[];
} {
  const source = typeof row.tex_source === 'string' ? row.tex_source : '';
  const rawFiles = parseJsonArrayField<ProjectFile>(row.files) ?? [];
  const files: ProjectFile[] = rawFiles
    .filter((f): f is ProjectFile => Boolean(f && typeof f.path === 'string' && f.path.trim()))
    .map((f) => ({
      path: f.path.trim().replace(/\\/g, '/').replace(/^\/+|\/+$/g, ''),
      content: typeof f.content === 'string' ? f.content : '',
    }));

  let entryFile = (row.entry_file ?? '').trim().replace(/\\/g, '/').replace(/^\/+|\/+$/g, '') || MAIN_ENTRY_FILE;

  if (files.length === 0 && source.trim()) {
    files.push({ path: entryFile, content: source });
  } else if (files.length > 0 && !files.some((f) => f.path.toLowerCase() === entryFile.toLowerCase())) {
    if (source.trim()) {
      files.unshift({ path: entryFile, content: source });
    } else {
      const firstTex = files.find((f) => /\.tex$/i.test(f.path));
      if (firstTex) {
        entryFile = firstTex.path;
      }
    }
  }

  const rawFolders = parseJsonArrayField<string>(row.folders);
  const folders =
    rawFolders && rawFolders.length > 0
      ? rawFolders.map((d) => String(d).trim()).filter(Boolean)
      : Array.from(
          new Set(
            files
              .map((f) => (f.path.includes('/') ? f.path.slice(0, f.path.lastIndexOf('/')) : ''))
              .filter(Boolean),
          ),
        );

  return { entryFile, source, files, folders };
}

export function resolveTemplateDocumentKind(row: {
  id?: string | null;
  category?: string | null;
  entry_file?: string | null;
  document_kind?: string | null;
  tex_source?: string | null;
  files?: ProjectFile[] | null;
}): DocumentKind {
  return resolveBuiltInTemplateDocumentKind({
    id: row.id,
    category: row.category,
    entryFile: row.entry_file,
    documentKind: row.document_kind,
    texSource: row.tex_source,
    files: row.files,
  });
}

export function mapTemplateRow(row: TemplateRow): ServerTemplateItem {
  const normalized = normalizeDbTemplateProject(row);
  const safeThumb = sanitizeThumbnailUrl(row.thumbnail_url);
  return {
    id: row.id,
    name: row.name,
    ...(row.description ? { description: row.description } : {}),
    ...(row.category ? { category: row.category } : {}),
    documentKind: resolveTemplateDocumentKind({
      id: row.id,
      category: row.category,
      entry_file: normalized.entryFile,
      document_kind: row.document_kind,
      tex_source: normalized.source,
      files: normalized.files,
    }),
    ...(safeThumb ? { thumbnailUrl: safeThumb } : {}),
    ...(normalized.source ? { texSource: normalized.source } : {}),
    ...(normalized.files.length > 0 ? { files: normalized.files } : {}),
    entryFile: normalized.entryFile,
    folders: normalized.folders,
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
    res.setHeader('Cache-Control', 'no-store');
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

    if (!env.isSupabaseConfigured) {
      throw new AppError(404, 'TEMPLATE_NOT_FOUND', `Template "${templateId}" was not found.`);
    }

    const supabase = getSupabaseAdmin();
    const { data, error } = await supabase
      .from('templates')
      .select('id, tex_source, files, entry_file')
      .eq('id', templateId)
      .maybeSingle();

    if (error) {
      throw new AppError(500, 'TEMPLATE_LOOKUP_FAILED', error.message);
    }

    if (!data) {
      throw new AppError(404, 'TEMPLATE_NOT_FOUND', `Template "${templateId}" was not found in database.`);
    }

    const normalized = normalizeDbTemplateProject(data as TemplateRow);
    const entryFile = normalized.entryFile;
    const source = normalized.source;
    const files = normalized.files;

    if (!source.trim() && files.length === 0) {
      throw new AppError(
        422,
        'TEMPLATE_SOURCE_EMPTY',
        `Template "${templateId}" does not have LaTeX source or files in the database.`,
      );
    }

    const versionKey = computeTemplateVersionKey(entryFile, source, files);
    const cached = templatePdfCache.get(templateId);
    if (cached && cached.versionKey === versionKey) {
      res.setHeader('Content-Type', 'application/pdf');
      res.setHeader('Cache-Control', 'public, max-age=3600');
      res.send(cached.buffer);
      return;
    }

    const diskPath = getPreviewDiskCachePath(templateId, versionKey);
    if (env.NODE_ENV !== 'test') {
      try {
        const diskBuf = await fs.readFile(diskPath);
        if (diskBuf.subarray(0, 5).toString('latin1') === '%PDF-') {
          templatePdfCache.set(templateId, { versionKey, buffer: diskBuf });
          res.setHeader('Content-Type', 'application/pdf');
          res.setHeader('Cache-Control', 'public, max-age=3600');
          res.send(diskBuf);
          return;
        }
      } catch {
        // Cache miss on disk — compile below
      }
    }

    const inFlightKey = `${templateId}:${versionKey}`;
    let pendingCompile = previewCompileInFlight.get(inFlightKey);
    if (!pendingCompile) {
      pendingCompile = withPreviewCompileSlot(async () => {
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
        if (env.NODE_ENV !== 'test') {
          await fs.mkdir(PREVIEW_DISK_CACHE_DIR, { recursive: true }).catch(() => {});
          await fs.writeFile(diskPath, compiled.pdfBuffer).catch(() => {});
        }
        return compiled.pdfBuffer;
      }).finally(() => {
        previewCompileInFlight.delete(inFlightKey);
      });
      previewCompileInFlight.set(inFlightKey, pendingCompile);
    }

    const pdfBuffer = await pendingCompile;
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Cache-Control', 'public, max-age=3600');
    res.send(pdfBuffer);
  }),
);
