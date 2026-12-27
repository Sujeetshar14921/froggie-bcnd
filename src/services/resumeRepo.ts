import { getSupabaseAdmin } from '../lib/supabase.js';
import { AppError } from '../middleware/errorHandler.js';
import {
  inferDocumentKind,
  type ProjectFile,
  RESUME_ENTRY_FILE,
  type ResumeDocument,
  type ResumeFormValues,
  type SectionId,
} from '../types/domain.js';

export interface ResumeRow {
  id: string;
  user_id: string;
  title: string;
  document_kind: string;
  linked_resume_id: string | null;
  parent_resume_id: string | null;
  tailored_for_role: string | null;
  template: string;
  entry_file: string;
  folders: unknown;
  files: unknown;
  section_order: unknown;
  section_labels: unknown;
  data: unknown;
  updated_at: string;
}

const DEFAULT_SECTION_ORDER: SectionId[] = [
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

const EMPTY_DATA: ResumeFormValues = {
  personal: {
    fullName: '',
    headline: '',
    email: '',
    phone: '',
    location: '',
    photoUrl: '',
  },
  links: [],
  summary: '',
  education: [],
  experience: [],
  projects: [],
  skills: {
    languages: '',
    frameworks: '',
    tools: '',
  },
  certifications: [],
  achievements: [],
  custom: [],
};

export function mapRowToResumeDocument(row: ResumeRow): ResumeDocument {
  const rawData = (row.data && typeof row.data === 'object' ? row.data : {}) as Partial<ResumeFormValues>;
  const entryFile = row.entry_file || RESUME_ENTRY_FILE;
  const rawFiles = Array.isArray(row.files) ? (row.files as ProjectFile[]) : [];
  const sampleLatex = rawFiles.map((f) => f.content ?? '').join('\n');
  return {
    id: row.id,
    title: row.title,
    documentKind: inferDocumentKind({
      entryFile,
      title: row.title,
      latexContent: sampleLatex,
      storedKind: row.document_kind,
    }),
    ...(row.linked_resume_id ? { linkedResumeId: row.linked_resume_id } : {}),
    ...(row.parent_resume_id ? { parentResumeId: row.parent_resume_id } : {}),
    ...(row.tailored_for_role ? { tailoredForRole: row.tailored_for_role } : {}),
    template: row.template || 'classic',
    entryFile,
    folders: Array.isArray(row.folders) ? (row.folders as string[]) : ['sections'],
    files: Array.isArray(row.files) ? (row.files as ResumeDocument['files']) : [],
    sectionOrder:
      Array.isArray(row.section_order) && row.section_order.length > 0
        ? (row.section_order as SectionId[])
        : [...DEFAULT_SECTION_ORDER],
    sectionLabels:
      row.section_labels && typeof row.section_labels === 'object'
        ? (row.section_labels as ResumeDocument['sectionLabels'])
        : {},
    data: {
      personal: {
        ...EMPTY_DATA.personal,
        ...(rawData.personal ?? {}),
      },
      links: Array.isArray(rawData.links) ? rawData.links : [],
      summary: typeof rawData.summary === 'string' ? rawData.summary : '',
      education: Array.isArray(rawData.education) ? rawData.education : [],
      experience: Array.isArray(rawData.experience) ? rawData.experience : [],
      projects: Array.isArray(rawData.projects) ? rawData.projects : [],
      skills: {
        ...EMPTY_DATA.skills,
        ...(rawData.skills ?? {}),
      },
      certifications: Array.isArray(rawData.certifications) ? rawData.certifications : [],
      achievements: Array.isArray(rawData.achievements) ? rawData.achievements : [],
      custom: Array.isArray(rawData.custom) ? rawData.custom : [],
    },
    updatedAt: row.updated_at,
  };
}

export async function listUserResumes(userId: string): Promise<ResumeDocument[]> {
  const supabase = getSupabaseAdmin();
  const { data, error } = await supabase
    .from('resume_projects')
    .select('*')
    .eq('user_id', userId)
    .order('updated_at', { ascending: false });

  if (error) {
    throw new AppError(500, 'RESUME_LIST_FAILED', error.message);
  }
  return (data ?? []).map((row) => mapRowToResumeDocument(row as ResumeRow));
}

export async function getUserResumeById(userId: string, resumeId: string): Promise<ResumeDocument> {
  const supabase = getSupabaseAdmin();
  const { data, error } = await supabase
    .from('resume_projects')
    .select('*')
    .eq('user_id', userId)
    .eq('id', resumeId)
    .maybeSingle();

  if (error) {
    throw new AppError(500, 'RESUME_FETCH_FAILED', error.message);
  }
  if (!data) {
    throw new AppError(404, 'RESUME_NOT_FOUND', 'Resume project was not found.');
  }
  return mapRowToResumeDocument(data as ResumeRow);
}

export async function incrementDailyPractice(
  userId: string,
  kind: 'resume' | 'interview' | 'ats',
): Promise<void> {
  const supabase = getSupabaseAdmin();
  const todayIso = new Date().toISOString().slice(0, 10);

  const { data: existing } = await supabase
    .from('daily_practice_logs')
    .select('id, actions_count, interviews_count, resume_updates_count')
    .eq('user_id', userId)
    .eq('practice_date', todayIso)
    .maybeSingle();

  const actionsCount = Number(existing?.actions_count ?? 0) + 1;
  const interviewsCount =
    Number(existing?.interviews_count ?? 0) + (kind === 'interview' ? 1 : 0);
  const resumeUpdatesCount =
    Number(existing?.resume_updates_count ?? 0) + (kind !== 'interview' ? 1 : 0);

  await supabase.from('daily_practice_logs').upsert(
    {
      ...(existing?.id ? { id: existing.id } : {}),
      user_id: userId,
      practice_date: todayIso,
      actions_count: actionsCount,
      interviews_count: interviewsCount,
      resume_updates_count: resumeUpdatesCount,
      updated_at: new Date().toISOString(),
    },
    { onConflict: 'user_id,practice_date' },
  );
}
