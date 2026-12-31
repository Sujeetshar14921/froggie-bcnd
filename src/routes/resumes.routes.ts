import crypto from 'node:crypto';
import { Router } from 'express';
import multer from 'multer';
import { z } from 'zod';
import { env } from '../config/env.js';
import {
  deleteUserSourceChunks,
  indexUserResume,
  scheduleBackgroundIndex,
} from '../ai/index.js';
import { getSupabaseAdmin } from '../lib/supabase.js';
import { uploadEndpointLimiter } from '../middleware/rateLimiter.js';
import { requireAuth } from '../middleware/auth.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import {
  getUserResumeById,
  incrementDailyPractice,
  listUserResumes,
  mapRowToResumeDocument,
  type ResumeRow,
} from '../services/resumeRepo.js';
import {
  MAIN_ENTRY_FILE,
  resolveDocumentKindFromEntryFile,
  type ResumeDocument,
} from '../types/domain.js';
import { parseLatexZipBuffer, type ParsedLatexZipProject } from '../utils/zipProjectParser.js';

const zipUpload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: env.maxUploadBytes },
});

const DEFAULT_SECTION_ORDER: ResumeDocument['sectionOrder'] = [
  'personal',
  'links',
  'summary',
  'education',
  'experience',
  'projects',
  'skills',
  'certifications',
  'achievements',
];

function toDbDocumentKind(kindOrEntryFile: string): string {
  const trimmed = kindOrEntryFile.trim().toLowerCase();
  if (!trimmed) return 'document';
  if (/\.tex$/i.test(trimmed)) {
    return resolveDocumentKindFromEntryFile(trimmed);
  }
  return trimmed;
}

export const resumesRouter = Router();
resumesRouter.use(requireAuth);

const projectFileSchema = z.object({
  path: z.string().trim().min(1).max(200),
  content: z.string(),
});

const resumeDataSchema = z
  .object({
    personal: z
      .object({
        fullName: z.string().default(''),
        headline: z.string().default(''),
        email: z.string().default(''),
        phone: z.string().default(''),
        location: z.string().default(''),
        photoUrl: z.string().default(''),
      })
      .default({
        fullName: '',
        headline: '',
        email: '',
        phone: '',
        location: '',
        photoUrl: '',
      }),
    links: z.array(z.object({ label: z.string(), url: z.string() })).default([]),
    summary: z.string().default(''),
    education: z
      .array(
        z.object({
          school: z.string().default(''),
          degree: z.string().default(''),
          period: z.string().default(''),
          gpa: z.string().default(''),
        }),
      )
      .default([]),
    experience: z
      .array(
        z.object({
          role: z.string().default(''),
          company: z.string().default(''),
          period: z.string().default(''),
          bullets: z.string().default(''),
        }),
      )
      .default([]),
    projects: z
      .array(
        z.object({
          name: z.string().default(''),
          stack: z.string().default(''),
          link: z.string().default(''),
          bullets: z.string().default(''),
        }),
      )
      .default([]),
    skills: z
      .object({
        languages: z.string().default(''),
        frameworks: z.string().default(''),
        tools: z.string().default(''),
      })
      .default({ languages: '', frameworks: '', tools: '' }),
    certifications: z
      .array(
        z.object({
          name: z.string().default(''),
          issuer: z.string().default(''),
          year: z.string().default(''),
        }),
      )
      .default([]),
    achievements: z
      .array(
        z.object({
          title: z.string().default(''),
          detail: z.string().default(''),
        }),
      )
      .default([]),
    custom: z
      .array(
        z.object({
          id: z.string().default('custom-1'),
          heading: z.string().default('Custom Section'),
          items: z.string().default(''),
        }),
      )
      .default([]),
  })
  .optional();

const createResumeSchema = z.object({
  id: z.string().trim().min(1).max(160).optional(),
  title: z.string().trim().min(1).max(160),
  documentKind: z.string().trim().min(1).max(60).optional(),
  linkedResumeId: z.string().trim().optional(),
  parentResumeId: z.string().trim().optional(),
  tailoredForRole: z.string().trim().optional(),
  template: z.string().trim().min(1).max(160).default('blank'),
  entryFile: z.string().trim().min(1).max(160).default(MAIN_ENTRY_FILE),
  folders: z.array(z.string()).default([]),
  files: z.array(projectFileSchema).default([]),
  sectionOrder: z.array(z.string()).default([
    'personal',
    'links',
    'summary',
    'education',
    'experience',
    'projects',
    'skills',
    'certifications',
    'achievements',
  ]),
  sectionLabels: z.record(z.string()).default({}),
  data: resumeDataSchema,
});

const patchResumeSchema = z.object({
  title: z.string().trim().min(1).max(160).optional(),
  documentKind: z.string().trim().min(1).max(60).optional(),
  linkedResumeId: z.string().trim().nullable().optional(),
  parentResumeId: z.string().trim().nullable().optional(),
  tailoredForRole: z.string().trim().nullable().optional(),
  template: z.string().trim().min(1).max(80).optional(),
  entryFile: z.string().trim().min(1).max(160).optional(),
  folders: z.array(z.string()).optional(),
  files: z.array(projectFileSchema).optional(),
  sectionOrder: z.array(z.string()).optional(),
  sectionLabels: z.record(z.string()).optional(),
  data: resumeDataSchema,
});

function buildNeutralMainTex(title: string): string {
  const cleanTitle = title.trim().replace(/([&%$#_{}])/g, '\\$1') || 'Untitled Document';
  return [
    `% Froggie Studio Document: ${title.trim() || 'Untitled Document'}`,
    '\\documentclass[10pt,a4paper]{article}',
    '\\usepackage[margin=0.8in]{geometry}',
    '\\usepackage{xcolor}',
    '\\usepackage[hidelinks]{hyperref}',
    '\\setlength{\\parindent}{0pt}',
    '',
    '\\begin{document}',
    '',
    `{\\fontsize{17}{21}\\selectfont\\sffamily ${cleanTitle}}`,
    '',
    '\\vspace{6pt}',
    'Write your LaTeX content here...',
    '',
    '\\end{document}',
    '',
  ].join('\n');
}

function buildNeutralProjectFiles(
  title: string,
  entryFile = MAIN_ENTRY_FILE,
): ResumeDocument['files'] {
  return [{ path: entryFile || MAIN_ENTRY_FILE, content: buildNeutralMainTex(title) }];
}

resumesRouter.get(
  '/',
  asyncHandler(async (req, res) => {
    const docs = await listUserResumes(req.auth!.user.id);
    res.json(docs);
  }),
);

resumesRouter.get(
  '/:id',
  asyncHandler(async (req, res) => {
    const doc = await getUserResumeById(req.auth!.user.id, String(req.params.id));
    res.json(doc);
  }),
);

resumesRouter.post(
  '/import-zip',
  uploadEndpointLimiter,
  zipUpload.fields([
    { name: 'file', maxCount: 1 },
    { name: 'zip', maxCount: 1 },
  ]),
  asyncHandler(async (req, res) => {
    const filesMap = req.files as Record<string, Express.Multer.File[]> | undefined;
    const uploaded = filesMap?.file?.[0] ?? filesMap?.zip?.[0] ?? req.file;
    if (!uploaded) {
      throw new AppError(400, 'FILE_REQUIRED', 'Upload a .zip LaTeX project archive.');
    }

    if (uploaded.size === 0 || uploaded.buffer.length === 0) {
      throw new AppError(422, 'EMPTY_ZIP', 'Uploaded .zip archive is empty.');
    }

    const isZipMagic =
      uploaded.buffer.length >= 4 &&
      uploaded.buffer[0] === 0x50 &&
      uploaded.buffer[1] === 0x4b;
    if (!isZipMagic && !uploaded.originalname.toLowerCase().endsWith('.zip')) {
      throw new AppError(400, 'UNSUPPORTED_FORMAT', 'Only .zip LaTeX archives are supported.');
    }

    let parsed: ParsedLatexZipProject;
    try {
      parsed = parseLatexZipBuffer(uploaded.buffer, uploaded.originalname);
    } catch (err) {
      const msg =
        err instanceof Error ? err.message : 'Unable to extract LaTeX files from the uploaded .zip archive.';
      throw new AppError(422, 'INVALID_ZIP_ARCHIVE', msg);
    }

    const userId = req.auth!.user.id;
    const supabase = getSupabaseAdmin();
    const idPrefix =
      parsed.documentKind === 'cover-letter' ? 'cover' : parsed.documentKind || 'resume';
    const id = `${idPrefix}-${crypto.randomUUID().slice(0, 12)}`;
    const defaultTemplate =
      parsed.documentKind === 'cover-letter' ? 'custom-cover-letter' : 'custom-latex';

    const initialData = {
      personal: {
        fullName: req.auth!.user.name,
        headline: '',
        email: req.auth!.user.email,
        phone: '',
        location: '',
        photoUrl: parsed.photoDataUrl ?? '',
      },
      links: [],
      summary: '',
      education: [],
      experience: [],
      projects: [],
      skills: { languages: '', frameworks: '', tools: '' },
      certifications: [],
      achievements: [],
      custom: [],
    };

    const nowIso = new Date().toISOString();
    const { data, error } = await supabase
      .from('resume_projects')
      .upsert(
        {
          id,
          user_id: userId,
          title: parsed.title,
          document_kind: toDbDocumentKind(
            parsed.documentKind === 'cover-letter' || parsed.documentKind
              ? parsed.documentKind
              : parsed.entryFile,
          ),
          linked_resume_id: null,
          parent_resume_id: null,
          tailored_for_role: null,
          template: defaultTemplate,
          entry_file: parsed.entryFile,
          folders: parsed.folders,
          files: parsed.files,
          section_order: DEFAULT_SECTION_ORDER,
          section_labels: {},
          data: initialData,
          updated_at: nowIso,
        },
        { onConflict: 'id' },
      )
      .select('*')
      .single();

    if (error || !data) {
      throw new AppError(500, 'RESUME_IMPORT_FAILED', error?.message ?? 'Unable to save imported project.');
    }

    await incrementDailyPractice(userId, 'resume');
    const importedDoc = mapRowToResumeDocument(data as ResumeRow);
    scheduleBackgroundIndex('resume-zip', () => indexUserResume(userId, importedDoc));
    res.status(201).json(importedDoc);
  }),
);

resumesRouter.post(
  '/',
  asyncHandler(async (req, res) => {
    const parsed = createResumeSchema.parse(req.body);
    const userId = req.auth!.user.id;
    const supabase = getSupabaseAdmin();

    const resolvedKind = toDbDocumentKind(
      parsed.documentKind || resolveDocumentKindFromEntryFile(parsed.entryFile),
    );
    const idPrefix =
      resolvedKind === 'cover-letter'
        ? 'cover'
        : resolvedKind === 'main' || resolvedKind === 'document'
          ? 'doc'
          : resolvedKind;
    const id =
      parsed.id && !parsed.id.includes('..')
        ? parsed.id
        : `${idPrefix}-${crypto.randomUUID().slice(0, 12)}`;

    const initialData = parsed.data ?? {
      personal: {
        fullName: req.auth!.user.name,
        headline: '',
        email: req.auth!.user.email,
        phone: '',
        location: '',
        photoUrl: '',
      },
      links: [],
      summary: '',
      education: [],
      experience: [],
      projects: [],
      skills: { languages: '', frameworks: '', tools: '' },
      certifications: [],
      achievements: [],
      custom: [],
    };

    const files =
      parsed.files.length > 0
        ? parsed.files
        : buildNeutralProjectFiles(parsed.title, parsed.entryFile || MAIN_ENTRY_FILE);

    const folders =
      parsed.files.length > 0
        ? parsed.folders
        : [];

    const nowIso = new Date().toISOString();
    const { data, error } = await supabase
      .from('resume_projects')
      .upsert(
        {
          id,
          user_id: userId,
          title: parsed.title,
          document_kind: resolvedKind,
          linked_resume_id: parsed.linkedResumeId ?? null,
          parent_resume_id: parsed.parentResumeId ?? null,
          tailored_for_role: parsed.tailoredForRole ?? null,
          template: parsed.template,
          entry_file: parsed.entryFile,
          folders,
          files,
          section_order: parsed.sectionOrder,
          section_labels: parsed.sectionLabels,
          data: initialData,
          updated_at: nowIso,
        },
        { onConflict: 'id' },
      )
      .select('*')
      .single();

    if (error || !data) {
      throw new AppError(500, 'RESUME_CREATE_FAILED', error?.message ?? 'Unable to create resume.');
    }

    await incrementDailyPractice(userId, 'resume');
    const createdDoc = mapRowToResumeDocument(data as ResumeRow);
    scheduleBackgroundIndex('resume-create', () => indexUserResume(userId, createdDoc));
    res.status(201).json(createdDoc);
  }),
);

resumesRouter.patch(
  '/:id',
  asyncHandler(async (req, res) => {
    const parsed = patchResumeSchema.parse(req.body);
    const userId = req.auth!.user.id;
    const resumeId = String(req.params.id);
    const supabase = getSupabaseAdmin();

    // Ensure ownership
    await getUserResumeById(userId, resumeId);

    const patchPayload: Record<string, unknown> = {
      updated_at: new Date().toISOString(),
    };
    if (parsed.title !== undefined) patchPayload.title = parsed.title;
    if (parsed.documentKind !== undefined) {
      patchPayload.document_kind = toDbDocumentKind(parsed.documentKind);
    }
    if (parsed.entryFile !== undefined) {
      patchPayload.entry_file = parsed.entryFile;
      const entryKind = resolveDocumentKindFromEntryFile(parsed.entryFile);
      if (parsed.documentKind === undefined && entryKind !== 'main' && entryKind !== 'document') {
        patchPayload.document_kind = toDbDocumentKind(parsed.entryFile);
      }
    }
    if (parsed.linkedResumeId !== undefined) patchPayload.linked_resume_id = parsed.linkedResumeId;
    if (parsed.parentResumeId !== undefined) patchPayload.parent_resume_id = parsed.parentResumeId;
    if (parsed.tailoredForRole !== undefined) patchPayload.tailored_for_role = parsed.tailoredForRole;
    if (parsed.template !== undefined) patchPayload.template = parsed.template;
    if (parsed.folders !== undefined) patchPayload.folders = parsed.folders;
    if (parsed.files !== undefined) patchPayload.files = parsed.files;
    if (parsed.sectionOrder !== undefined) patchPayload.section_order = parsed.sectionOrder;
    if (parsed.sectionLabels !== undefined) patchPayload.section_labels = parsed.sectionLabels;
    if (parsed.data !== undefined) patchPayload.data = parsed.data;

    const { data, error } = await supabase
      .from('resume_projects')
      .update(patchPayload)
      .eq('id', resumeId)
      .eq('user_id', userId)
      .select('*')
      .single();

    if (error || !data) {
      throw new AppError(500, 'RESUME_UPDATE_FAILED', error?.message ?? 'Unable to update resume.');
    }

    await incrementDailyPractice(userId, 'resume');
    const updatedDoc = mapRowToResumeDocument(data as ResumeRow);
    scheduleBackgroundIndex('resume-update', () => indexUserResume(userId, updatedDoc));
    res.json(updatedDoc);
  }),
);

resumesRouter.post(
  '/:id/duplicate',
  asyncHandler(async (req, res) => {
    const userId = req.auth!.user.id;
    const source = await getUserResumeById(userId, String(req.params.id));
    const supabase = getSupabaseAdmin();

    const sourceEntry = source.entryFile || MAIN_ENTRY_FILE;
    const sourceKind = toDbDocumentKind(source.documentKind || sourceEntry);
    const copyId = `${sourceKind === 'cover-letter' ? 'cover' : sourceKind}-${crypto.randomUUID().slice(0, 12)}`;
    const nowIso = new Date().toISOString();

    const { data, error } = await supabase
      .from('resume_projects')
      .insert({
        id: copyId,
        user_id: userId,
        title: `${source.title}_Copy`,
        document_kind: sourceKind,
        linked_resume_id: source.linkedResumeId ?? null,
        parent_resume_id: source.id,
        tailored_for_role: source.tailoredForRole ?? null,
        template: source.template,
        entry_file: sourceEntry,
        folders: source.folders ?? [],
        files: source.files ?? [],
        section_order: source.sectionOrder,
        section_labels: source.sectionLabels ?? {},
        data: source.data,
        updated_at: nowIso,
      })
      .select('*')
      .single();

    if (error || !data) {
      throw new AppError(500, 'RESUME_DUPLICATE_FAILED', error?.message ?? 'Unable to duplicate resume.');
    }

    res.status(201).json(mapRowToResumeDocument(data as ResumeRow));
  }),
);

resumesRouter.post(
  '/:id/save-version',
  asyncHandler(async (req, res) => {
    const userId = req.auth!.user.id;
    const source = await getUserResumeById(userId, String(req.params.id));
    const supabase = getSupabaseAdmin();

    const existingAll = await listUserResumes(userId);
    const versionCount =
      existingAll.filter((d) => d.parentResumeId === source.id).length + 2;

    const sourceEntry = source.entryFile || MAIN_ENTRY_FILE;
    const sourceKind = toDbDocumentKind(source.documentKind || sourceEntry);
    const versionId = `${sourceKind === 'cover-letter' ? 'cover' : sourceKind}-${crypto.randomUUID().slice(0, 12)}`;
    const nowIso = new Date().toISOString();

    const { data, error } = await supabase
      .from('resume_projects')
      .insert({
        id: versionId,
        user_id: userId,
        title: `${source.title}_v${versionCount}`,
        document_kind: sourceKind,
        linked_resume_id: source.linkedResumeId ?? null,
        parent_resume_id: source.id,
        tailored_for_role: source.tailoredForRole ?? null,
        template: source.template,
        entry_file: sourceEntry,
        folders: source.folders ?? [],
        files: source.files ?? [],
        section_order: source.sectionOrder,
        section_labels: source.sectionLabels ?? {},
        data: source.data,
        updated_at: nowIso,
      })
      .select('*')
      .single();

    if (error || !data) {
      throw new AppError(500, 'SAVE_VERSION_FAILED', error?.message ?? 'Unable to save version snapshot.');
    }

    res.status(201).json(mapRowToResumeDocument(data as ResumeRow));
  }),
);

resumesRouter.delete(
  '/:id',
  asyncHandler(async (req, res) => {
    const userId = req.auth!.user.id;
    const resumeId = String(req.params.id);
    const supabase = getSupabaseAdmin();

    const existing = await listUserResumes(userId);
    if (!existing.some((r) => r.id === resumeId)) {
      throw new AppError(404, 'RESUME_NOT_FOUND', 'Resume project not found.');
    }

    const { error } = await supabase
      .from('resume_projects')
      .delete()
      .eq('id', resumeId)
      .eq('user_id', userId);

    if (error) {
      throw new AppError(500, 'RESUME_DELETE_FAILED', error.message);
    }

    await supabase
      .from('ats_reports')
      .delete()
      .eq('user_id', userId)
      .eq('resume_id', resumeId);

    const deletedDoc = existing.find((r) => r.id === resumeId);
    const deletedKind = toDbDocumentKind(
      deletedDoc?.documentKind || deletedDoc?.entryFile || MAIN_ENTRY_FILE,
    );
    scheduleBackgroundIndex('resume-delete', () =>
      deleteUserSourceChunks(userId, deletedKind, resumeId),
    );
    res.json(existing.filter((r) => r.id !== resumeId).map((r) => r.id));
  }),
);
