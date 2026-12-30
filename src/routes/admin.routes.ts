import crypto from 'node:crypto';
import { Router } from 'express';
import multer from 'multer';
import { z } from 'zod';
import { env } from '../config/env.js';
import { getSupabaseAdmin } from '../lib/supabase.js';
import { requireAuth, requireRole } from '../middleware/auth.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import { invalidateTemplatePreviewCache, mapTemplateRow } from './templates.routes.js';
import { MAIN_ENTRY_FILE } from '../types/domain.js';

export const adminRouter = Router();
adminRouter.use(requireAuth, requireRole('admin'));

const thumbnailUpload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: env.maxUploadBytes },
});

const fileEntrySchema = z.object({
  path: z.string().trim().min(1),
  content: z.string(),
});

const upsertTemplateSchema = z.object({
  id: z.string().trim().min(2).max(80).optional(),
  name: z.string().trim().min(2).max(120),
  description: z.string().max(600).default(''),
  category: z.string().trim().min(1).max(60).default('Engineering'),
  thumbnailUrl: z.string().trim().url().optional().or(z.literal('')),
  texSource: z.string().optional(),
  files: z.array(fileEntrySchema).optional(),
  entryFile: z.string().trim().default(MAIN_ENTRY_FILE),
  folders: z.array(z.string()).default([]),
  accentHex: z.string().regex(/^#[0-9a-fA-F]{6}$/).default('#059669'),
  secondaryHex: z.string().regex(/^#[0-9a-fA-F]{6}$/).optional(),
  supportsPhoto: z.coerce.boolean().default(false),
  isPublished: z.coerce.boolean().default(false),
});

const patchTemplateSchema = upsertTemplateSchema.partial();

async function uploadThumbnailToStorage(
  templateId: string,
  file: Express.Multer.File,
): Promise<string> {
  const allowedMimes = new Set(['image/png', 'image/webp', 'image/jpeg']);
  if (!allowedMimes.has(file.mimetype)) {
    throw new AppError(400, 'INVALID_THUMBNAIL', 'Thumbnail must be PNG, WebP, or JPEG.');
  }
  const ext = file.mimetype === 'image/png' ? 'png' : file.mimetype === 'image/webp' ? 'webp' : 'jpg';
  const objectPath = `${templateId}/${Date.now()}.${ext}`;

  const supabase = getSupabaseAdmin();
  const { error } = await supabase.storage
    .from('template-thumbnails')
    .upload(objectPath, file.buffer, {
      contentType: file.mimetype,
      upsert: true,
    });

  if (error) {
    throw new AppError(500, 'THUMBNAIL_UPLOAD_FAILED', error.message);
  }

  const { data } = supabase.storage.from('template-thumbnails').getPublicUrl(objectPath);
  return data.publicUrl;
}

function parseTemplateRequestBody(rawBody: Record<string, unknown>) {
  const normalized: Record<string, unknown> = { ...rawBody };
  if (typeof normalized.files === 'string') {
    normalized.files = JSON.parse(normalized.files);
  }
  if (typeof normalized.folders === 'string') {
    normalized.folders = JSON.parse(normalized.folders);
  }
  return normalized;
}

adminRouter.get(
  '/templates',
  asyncHandler(async (_req, res) => {
    const supabase = getSupabaseAdmin();
    const { data, error } = await supabase
      .from('templates')
      .select('*')
      .order('updated_at', { ascending: false });

    if (error) {
      throw new AppError(500, 'ADMIN_TEMPLATES_LIST_FAILED', error.message);
    }

    res.json((data ?? []).map((row) => mapTemplateRow(row as never)));
  }),
);

adminRouter.post(
  '/templates',
  thumbnailUpload.single('thumbnail'),
  asyncHandler(async (req, res) => {
    const parsed = upsertTemplateSchema.parse(
      parseTemplateRequestBody((req.body ?? {}) as Record<string, unknown>),
    );
    const id =
      parsed.id ??
      `${parsed.name
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, '-')
        .replace(/^-+|-+$/g, '')
        .slice(0, 40)}-${crypto.randomUUID().slice(0, 6)}`;

    let thumbnailUrl = parsed.thumbnailUrl || null;
    if (req.file) {
      thumbnailUrl = await uploadThumbnailToStorage(id, req.file);
    }

    const supabase = getSupabaseAdmin();
    const { data, error } = await supabase
      .from('templates')
      .insert({
        id,
        name: parsed.name,
        description: parsed.description,
        category: parsed.category,
        thumbnail_url: thumbnailUrl,
        tex_source: parsed.texSource ?? null,
        files: parsed.files ?? null,
        entry_file: parsed.entryFile,
        folders: parsed.folders,
        accent_hex: parsed.accentHex,
        ...(parsed.secondaryHex ? { secondary_hex: parsed.secondaryHex } : {}),
        supports_photo: parsed.supportsPhoto,
        is_published: parsed.isPublished,
        updated_at: new Date().toISOString(),
      })
      .select('*')
      .single();

    if (error || !data) {
      throw new AppError(500, 'ADMIN_TEMPLATE_CREATE_FAILED', error?.message ?? 'Unable to create template.');
    }

    invalidateTemplatePreviewCache(id);
    res.status(201).json(mapTemplateRow(data as never));
  }),
);

adminRouter.patch(
  '/templates/:id',
  thumbnailUpload.single('thumbnail'),
  asyncHandler(async (req, res) => {
    const templateId = String(req.params.id);
    const parsed = patchTemplateSchema.parse(
      parseTemplateRequestBody((req.body ?? {}) as Record<string, unknown>),
    );

    const patch: Record<string, unknown> = {
      updated_at: new Date().toISOString(),
    };
    if (parsed.name !== undefined) patch.name = parsed.name;
    if (parsed.description !== undefined) patch.description = parsed.description;
    if (parsed.category !== undefined) patch.category = parsed.category;
    if (parsed.thumbnailUrl !== undefined) patch.thumbnail_url = parsed.thumbnailUrl || null;
    if (parsed.texSource !== undefined) patch.tex_source = parsed.texSource;
    if (parsed.files !== undefined) patch.files = parsed.files;
    if (parsed.entryFile !== undefined) patch.entry_file = parsed.entryFile;
    if (parsed.folders !== undefined) patch.folders = parsed.folders;
    if (parsed.accentHex !== undefined) patch.accent_hex = parsed.accentHex;
    if (parsed.secondaryHex !== undefined) patch.secondary_hex = parsed.secondaryHex;
    if (parsed.supportsPhoto !== undefined) patch.supports_photo = parsed.supportsPhoto;
    if (parsed.isPublished !== undefined) patch.is_published = parsed.isPublished;

    if (req.file) {
      patch.thumbnail_url = await uploadThumbnailToStorage(templateId, req.file);
    }

    const supabase = getSupabaseAdmin();
    const { data, error } = await supabase
      .from('templates')
      .update(patch)
      .eq('id', templateId)
      .select('*')
      .maybeSingle();

    if (error) {
      throw new AppError(500, 'ADMIN_TEMPLATE_UPDATE_FAILED', error.message);
    }
    if (!data) {
      throw new AppError(404, 'TEMPLATE_NOT_FOUND', 'Template not found.');
    }

    invalidateTemplatePreviewCache(templateId);
    res.json(mapTemplateRow(data as never));
  }),
);

adminRouter.delete(
  '/templates/:id',
  asyncHandler(async (req, res) => {
    const templateId = String(req.params.id);
    const supabase = getSupabaseAdmin();
    const { error } = await supabase.from('templates').delete().eq('id', templateId);
    if (error) {
      throw new AppError(500, 'ADMIN_TEMPLATE_DELETE_FAILED', error.message);
    }
    invalidateTemplatePreviewCache(templateId);
    res.json({ deletedId: templateId });
  }),
);
