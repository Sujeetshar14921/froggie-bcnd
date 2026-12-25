import { Router } from 'express';
import { env } from '../config/env.js';
import { getSupabaseAdmin } from '../lib/supabase.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import {
  RESUME_ENTRY_FILE,
  resolveDocumentKindFromEntryFile,
  type DocumentKind,
  type ServerTemplateItem,
} from '../types/domain.js';

export const templatesRouter = Router();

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
