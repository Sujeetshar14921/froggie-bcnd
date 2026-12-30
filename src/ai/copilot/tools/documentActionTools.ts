import crypto from 'node:crypto';
import { env } from '../../../config/env.js';
import { getSupabaseAdmin } from '../../../lib/supabase.js';
import { MAIN_ENTRY_FILE, resolveDocumentKindFromEntryFile, type ResumeDocument } from '../../../types/domain.js';
import { deleteUserSourceChunks, indexUserAtsReport, indexUserResume, scheduleBackgroundIndex } from '../../rag/ragStore.js';
import { generateCoverLetterWithAi, rebuildResumeLatexFiles, tailorResumeWithAi } from '../../services/atsAiService.js';
import { fixLatexWithAi } from '../../services/latexAiService.js';
import type { AiToolDefinition } from '../../types.js';
import {
  normalizeNavRoute,
  resolveTargetResume,
  type CopilotExecutionContext,
} from './sharedToolHelpers.js';

export const DOCUMENT_ACTION_TOOL_DEFINITIONS: AiToolDefinition[] = [
  {
    name: 'navigate_app',
    description:
      'Navigates the Froggie UI to a specific page (/dashboard, /templates, /resume, /resume?id=..., /ats, /interviewer, /jobs, /settings).',
    parameters: {
      type: 'object',
      properties: {
        destination: {
          type: 'string',
          description: 'Route path (e.g., /jobs, /ats, /resume) or page name (dashboard, templates, studio, ats, interviewer, jobs, settings).',
        },
        documentId: { type: 'string', description: 'Optional resume/document ID when opening studio.' },
        label: { type: 'string', description: 'Short button label for the navigation.' },
      },
      required: ['destination'],
    },
  },
  {
    name: 'set_app_theme',
    description: 'Switches the Froggie Studio UI theme between light and dark mode.',
    parameters: {
      type: 'object',
      properties: {
        theme: { type: 'string', enum: ['light', 'dark'] },
      },
      required: ['theme'],
    },
  },
  {
    name: 'update_resume_section',
    description:
      'Directly edits and saves fields on an existing resume or cover letter (title, headline, summary, skills) and syncs Studio immediately.',
    parameters: {
      type: 'object',
      properties: {
        documentId: { type: 'string', description: 'Target document ID (or active resume).' },
        title: { type: 'string' },
        headline: { type: 'string' },
        summary: { type: 'string' },
        skillsLanguages: { type: 'string' },
        skillsFrameworks: { type: 'string' },
        skillsTools: { type: 'string' },
      },
    },
  },
  {
    name: 'manage_studio_files',
    description:
      'Opens, creates, renames, or deletes files and folders inside LaTeX Studio, updates file content, or renames the document title, and syncs immediately.',
    parameters: {
      type: 'object',
      properties: {
        documentId: { type: 'string', description: 'Target document ID (or active Studio doc).' },
        op: {
          type: 'string',
          enum: [
            'open_file',
            'open_folder',
            'create_file',
            'create_folder',
            'rename_file',
            'rename_folder',
            'delete_file',
            'delete_folder',
            'update_file_content',
            'rename_title',
          ],
        },
        path: { type: 'string', description: 'Target file/folder path (or new title for rename_title).' },
        newPath: { type: 'string', description: 'New file/folder path when renaming.' },
        content: { type: 'string', description: 'Optional LaTeX content when creating/updating a file.' },
        includeInMain: { type: 'boolean', description: 'Auto-add \\input{...} in entry .tex file.' },
      },
      required: ['op'],
    },
  },
  {
    name: 'compile_resume',
    description: 'Triggers live Tectonic LaTeX compilation and PDF preview refresh inside Studio.',
    parameters: {
      type: 'object',
      properties: {
        documentId: { type: 'string' },
      },
    },
  },
  {
    name: 'control_app_feature',
    description:
      'Controls any interactive UI feature across Dashboard, Templates, ATS Checker, Job Tracker, AI Interviewer, Studio Export, or Settings by navigating to that page and executing the targeted page command.',
    parameters: {
      type: 'object',
      properties: {
        scope: {
          type: 'string',
          enum: ['dashboard', 'templates', 'studio', 'ats', 'jobs', 'interviewer', 'settings'],
        },
        action: {
          type: 'string',
          description:
            'Page action name, e.g. set_filter_tab, search, create_blank, set_kind, use_template, export, run_check, optimize_all, tailor_copy, generate_cover_letter, set_view, set_filter, next_question, teach_me, finish, enable_camera, stop_camera, set_language, set_country, set_gender, test_voice.',
        },
        payload: {
          type: 'object',
          description: 'Action parameters like { tab, query, kind, format, view, code, gender }.',
        },
      },
      required: ['scope', 'action'],
    },
  },
  {
    name: 'run_ats_check',
    description: 'Runs Froggie ATS engine for one of the user resumes against a provided Job Description.',
    parameters: {
      type: 'object',
      properties: {
        resumeId: { type: 'string', description: 'Resume ID, or omit to use active/latest resume.' },
        jobDescription: { type: 'string', description: 'Target Job Description text (at least 20 chars).' },
      },
      required: ['jobDescription'],
    },
  },
  {
    name: 'generate_tailored_resume_copy',
    description: 'Generates an AI-tailored summary, reordered bullets, and aligned skills for a JD, and saves a tailored resume copy.',
    parameters: {
      type: 'object',
      properties: {
        resumeId: { type: 'string' },
        jobDescription: { type: 'string' },
        targetRole: { type: 'string' },
        saveAsNewCopy: { type: 'boolean', description: 'Default true: saves tailored copy into user workspace.' },
      },
      required: ['jobDescription'],
    },
  },
  {
    name: 'generate_cover_letter_for_job',
    description: 'Writes a job-specific cover letter & recruiter referral message grounded in the user resume.',
    parameters: {
      type: 'object',
      properties: {
        resumeId: { type: 'string' },
        jobDescription: { type: 'string' },
        companyName: { type: 'string' },
        targetRole: { type: 'string' },
      },
      required: ['jobDescription'],
    },
  },
  {
    name: 'fix_latex_error',
    description: 'Fixes a targeted LaTeX compile error in a specific .tex file and emits a patch action for Studio.',
    parameters: {
      type: 'object',
      properties: {
        documentId: { type: 'string' },
        filePath: { type: 'string' },
        issueTitle: { type: 'string' },
        issueDescription: { type: 'string' },
        targetLine: { type: 'number' },
      },
      required: ['issueTitle'],
    },
  },
  {
    name: 'start_ai_interview',
    description: 'Navigates to AI Interviewer and auto-starts a live mock interview for the chosen resume & role.',
    parameters: {
      type: 'object',
      properties: {
        resumeId: { type: 'string' },
        targetRole: { type: 'string' },
        autoStart: { type: 'boolean', description: 'Default true: auto-launch questions immediately.' },
      },
    },
  },
  {
    name: 'delete_document',
    description:
      'Deletes a saved resume or cover letter project. Always triggers an explicit user confirmation card before deleting.',
    parameters: {
      type: 'object',
      properties: {
        documentId: { type: 'string' },
        confirmed: { type: 'boolean' },
      },
      required: ['documentId'],
    },
  },
];

export async function executeDocumentActionTool(
  ctx: CopilotExecutionContext,
  toolName: string,
  rawArgs: Record<string, unknown>,
  options?: { allowDestructiveWithConfirmFlag?: boolean },
): Promise<Record<string, unknown> | null> {
  switch (toolName) {
    case 'navigate_app': {
      const route = normalizeNavRoute(
        String(rawArgs.destination ?? '/dashboard'),
        typeof rawArgs.documentId === 'string' ? rawArgs.documentId : undefined,
      );
      const label =
        typeof rawArgs.label === 'string' && rawArgs.label.trim()
          ? rawArgs.label.trim()
          : `Open ${route}`;
      ctx.clientActions.push({ type: 'navigate', route, label });
      return { navigated: true, route, label };
    }

    case 'set_app_theme': {
      const theme = rawArgs.theme === 'dark' ? 'dark' : 'light';
      ctx.clientActions.push({ type: 'set_theme', theme });
      ctx.clientActions.push({
        type: 'show_toast',
        message: `Switched to ${theme} mode`,
        tone: 'success',
      });
      return { updated: true, theme };
    }

    case 'update_resume_section': {
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.documentId === 'string' ? rawArgs.documentId : undefined,
      );
      if (!doc) {
        return { updated: false, error: 'No saved resume/document found to modify.' };
      }

      const nextDoc: ResumeDocument = structuredClone(doc);
      const changes: string[] = [];

      if (typeof rawArgs.title === 'string' && rawArgs.title.trim()) {
        nextDoc.title = rawArgs.title.trim().slice(0, 120);
        changes.push('title');
      }
      if (typeof rawArgs.headline === 'string' && rawArgs.headline.trim()) {
        nextDoc.data.personal.headline = rawArgs.headline.trim().slice(0, 160);
        changes.push('headline');
      }
      if (typeof rawArgs.summary === 'string' && rawArgs.summary.trim()) {
        nextDoc.data.summary = rawArgs.summary.trim().slice(0, 1500);
        changes.push('summary');
      }
      if (typeof rawArgs.skillsLanguages === 'string') {
        nextDoc.data.skills.languages = rawArgs.skillsLanguages.trim();
        changes.push('skills.languages');
      }
      if (typeof rawArgs.skillsFrameworks === 'string') {
        nextDoc.data.skills.frameworks = rawArgs.skillsFrameworks.trim();
        changes.push('skills.frameworks');
      }
      if (typeof rawArgs.skillsTools === 'string') {
        nextDoc.data.skills.tools = rawArgs.skillsTools.trim();
        changes.push('skills.tools');
      }

      if (changes.length === 0) {
        return { updated: false, error: 'Provide at least one resume field to update.' };
      }

      nextDoc.updatedAt = new Date().toISOString();
      const rebuiltDoc = rebuildResumeLatexFiles(nextDoc);

      if (ctx.repos?.saveResume) {
        await ctx.repos.saveResume(ctx.userId, rebuiltDoc);
      } else if (env.isSupabaseConfigured) {
        const supabase = getSupabaseAdmin();
        await supabase
          .from('resume_projects')
          .update({
            title: rebuiltDoc.title,
            files: rebuiltDoc.files ?? [],
            data: rebuiltDoc.data,
            updated_at: rebuiltDoc.updatedAt,
          })
          .eq('id', rebuiltDoc.id)
          .eq('user_id', ctx.userId);
      }

      scheduleBackgroundIndex('copilot-doc-edit', () => indexUserResume(ctx.userId, rebuiltDoc));
      ctx.clientActions.push({ type: 'hydrate_document', document: rebuiltDoc });
      ctx.clientActions.push({
        type: 'invalidate_tags',
        tags: ['Resume', 'ResumeList', 'GrowthAnalytics'],
      });
      ctx.clientActions.push({
        type: 'show_toast',
        message: `Updated ${changes.join(', ')} on "${rebuiltDoc.title}"`,
        tone: 'success',
      });

      return {
        updated: true,
        documentId: rebuiltDoc.id,
        title: rebuiltDoc.title,
        updatedFields: changes,
      };
    }

    case 'manage_studio_files': {
      const op = String(rawArgs.op ?? '').trim() as
        | 'open_file'
        | 'open_folder'
        | 'create_file'
        | 'create_folder'
        | 'rename_file'
        | 'rename_folder'
        | 'delete_file'
        | 'delete_folder'
        | 'update_file_content'
        | 'rename_title';
      const rawPath = typeof rawArgs.path === 'string' ? rawArgs.path.trim().replace(/^\/+|\/+$/g, '') : '';
      const rawNewPath = typeof rawArgs.newPath === 'string' ? rawNewPathClean(rawArgs.newPath) : '';
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.documentId === 'string' ? rawArgs.documentId : undefined,
      );

      function rawNewPathClean(val: string): string {
        return val.trim().replace(/^\/+|\/+$/g, '');
      }

      if (op === 'open_file' || op === 'open_folder') {
        if (!rawPath) {
          return { ok: false, error: 'Target file or folder path is required.' };
        }
        let targetPath = rawPath;
        if (doc && op === 'open_file') {
          const files = doc.files ?? [];
          const lowerRaw = rawPath.toLowerCase();
          const stem = lowerRaw.replace(/\.[^.]+$/, '').replace(/[\s_-]+/g, '');
          const matched =
            files.find((f) => f.path.toLowerCase() === lowerRaw) ??
            files.find((f) => f.path.toLowerCase().endsWith(`/${lowerRaw}`)) ??
            files.find((f) => {
              const base = f.path.split('/').pop()?.toLowerCase() ?? '';
              return base.replace(/\.[^.]+$/, '').replace(/[\s_-]+/g, '') === stem;
            });
          if (matched) targetPath = matched.path;
        } else if (doc && op === 'open_folder') {
          const folders = doc.folders ?? [];
          const lowerRaw = rawPath.toLowerCase();
          const matched =
            folders.find((fd) => fd.toLowerCase() === lowerRaw) ??
            folders.find((fd) => fd.toLowerCase().endsWith(`/${lowerRaw}`));
          if (matched) targetPath = matched;
        }
        if (!ctx.uiContext?.currentRoute?.startsWith('/resume')) {
          const route =
            op === 'open_file'
              ? doc?.id
                ? `/resume?id=${encodeURIComponent(doc.id)}&file=${encodeURIComponent(targetPath)}`
                : `/resume?file=${encodeURIComponent(targetPath)}`
              : doc?.id
                ? `/resume?id=${encodeURIComponent(doc.id)}`
                : '/resume';
          ctx.clientActions.push({ type: 'navigate', route, label: 'Open in LaTeX Studio' });
        }
        ctx.clientActions.push({
          type: 'dispatch_page_command',
          command: { scope: 'studio', action: op, query: targetPath },
        });
        return { ok: true, op, path: targetPath };
      }

      if (op === 'update_file_content') {
        if (!doc || !rawPath || typeof rawArgs.content !== 'string') {
          return { ok: false, error: 'document, path, and content are required.' };
        }
        const nextDoc: ResumeDocument = structuredClone(doc);
        const files = [...(nextDoc.files ?? [])];
        const idx = files.findIndex((f) => f.path.toLowerCase() === rawPath.toLowerCase());
        if (idx >= 0) {
          files[idx] = { ...files[idx], content: rawArgs.content };
        } else {
          files.push({ path: rawPath, content: rawArgs.content });
        }
        nextDoc.files = files;
        nextDoc.updatedAt = new Date().toISOString();

        if (ctx.repos?.saveResume) {
          await ctx.repos.saveResume(ctx.userId, nextDoc);
        } else if (env.isSupabaseConfigured) {
          const supabase = getSupabaseAdmin();
          await supabase
            .from('resume_projects')
            .update({ files: nextDoc.files, updated_at: nextDoc.updatedAt })
            .eq('id', nextDoc.id)
            .eq('user_id', ctx.userId);
        }
        scheduleBackgroundIndex('copilot-file-content', () => indexUserResume(ctx.userId, nextDoc));
        ctx.clientActions.push({ type: 'hydrate_document', document: nextDoc });
        ctx.clientActions.push({ type: 'invalidate_tags', tags: ['Resume', 'ResumeList'] });
        return { ok: true, op, path: rawPath, documentId: nextDoc.id };
      }

      if (op !== 'rename_title' && !rawPath) {
        return { ok: false, error: 'Target file or folder path is required.' };
      }
      if ((op === 'rename_file' || op === 'rename_folder') && !rawNewPath) {
        return { ok: false, error: 'newPath is required for rename.' };
      }

      const normalizeTex = (p: string) =>
        /\.[a-z0-9]{1,8}$/i.test(p) ? p : `${p}.tex`;

      let resolvedPath = rawPath;
      let resolvedNewPath = rawNewPath;

      if (doc) {
        const nextDoc: ResumeDocument = structuredClone(doc);
        const files = [...(nextDoc.files ?? [])];
        const folders = [...(nextDoc.folders ?? [])];
        const entryFile = nextDoc.entryFile || MAIN_ENTRY_FILE;

        if (op === 'create_file') {
          resolvedPath = normalizeTex(rawPath);
          if (!files.some((f) => f.path.toLowerCase() === resolvedPath.toLowerCase())) {
            const stem = resolvedPath.split('/').pop()?.replace(/\.[^.]+$/, '') || 'Section';
            const label = stem.charAt(0).toUpperCase() + stem.slice(1);
            files.push({
              path: resolvedPath,
              content:
                typeof rawArgs.content === 'string' && rawArgs.content.trim()
                  ? rawArgs.content
                  : `\\section{${label}}\n% Added via Froggie Copilot\n`,
            });
            const slash = resolvedPath.lastIndexOf('/');
            if (slash > 0) {
              const parent = resolvedPath.slice(0, slash);
              if (!folders.includes(parent)) folders.push(parent);
            }
          }
        } else if (op === 'create_folder') {
          if (!folders.includes(resolvedPath)) folders.push(resolvedPath);
        } else if (op === 'rename_file') {
          const lowerRaw = rawPath.toLowerCase();
          const lowerTex = normalizeTex(lowerRaw);
          const match =
            files.find((f) => f.path.toLowerCase() === lowerRaw) ??
            files.find((f) => f.path.toLowerCase() === lowerTex) ??
            files.find(
              (f) =>
                f.path.toLowerCase().endsWith(`/${lowerRaw}`) ||
                f.path.toLowerCase().endsWith(`/${lowerTex}`),
            );
          if (match) {
            resolvedPath = match.path;
            const keepDir =
              !rawNewPath.includes('/') && match.path.includes('/')
                ? `${match.path.slice(0, match.path.lastIndexOf('/'))}/${normalizeTex(rawNewPath)}`
                : normalizeTex(rawNewPath);
            resolvedNewPath = keepDir;
            nextDoc.files = files.map((f) => {
              if (f.path === match.path) return { ...f, path: resolvedNewPath };
              if (f.path === entryFile) {
                return {
                  ...f,
                  content: f.content.split(match.path).join(resolvedNewPath),
                };
              }
              return f;
            });
            if (match.path === entryFile) {
              nextDoc.entryFile = resolvedNewPath;
            }
          }
        } else if (op === 'rename_folder') {
          const matchedFolder =
            folders.find((fd) => fd.toLowerCase() === resolvedPath.toLowerCase()) ??
            folders.find((fd) => fd.toLowerCase().endsWith(`/${resolvedPath.toLowerCase()}`)) ??
            resolvedPath;
          resolvedPath = matchedFolder;
          nextDoc.folders = folders.map((fd) =>
            fd === resolvedPath
              ? resolvedNewPath
              : fd.startsWith(`${resolvedPath}/`)
                ? `${resolvedNewPath}${fd.slice(resolvedPath.length)}`
                : fd,
          );
          nextDoc.files = files.map((f) => {
            if (f.path.startsWith(`${resolvedPath}/`)) {
              return { ...f, path: `${resolvedNewPath}${f.path.slice(resolvedPath.length)}` };
            }
            if (f.path === entryFile) {
              return {
                ...f,
                content: f.content.split(`${resolvedPath}/`).join(`${resolvedNewPath}/`),
              };
            }
            return f;
          });
        } else if (op === 'delete_file') {
          const match =
            files.find((f) => f.path.toLowerCase() === rawPath.toLowerCase()) ??
            files.find((f) => f.path.toLowerCase().endsWith(`/${rawPath.toLowerCase()}`));
          if (match && match.path !== entryFile) {
            resolvedPath = match.path;
            nextDoc.files = files.filter((f) => f.path !== match.path);
          }
        } else if (op === 'delete_folder') {
          nextDoc.folders = folders.filter(
            (fd) => fd !== resolvedPath && !fd.startsWith(`${resolvedPath}/`),
          );
          nextDoc.files = files.filter(
            (f) => f.path === entryFile || !f.path.startsWith(`${resolvedPath}/`),
          );
        } else if (op === 'rename_title') {
          nextDoc.title = (rawNewPath || rawPath).slice(0, 120);
        }

        if (op === 'create_file' || op === 'create_folder') {
          nextDoc.files = files;
          nextDoc.folders = folders;
        }
        nextDoc.updatedAt = new Date().toISOString();

        if (ctx.repos?.saveResume) {
          await ctx.repos.saveResume(ctx.userId, nextDoc);
        } else if (env.isSupabaseConfigured) {
          const supabase = getSupabaseAdmin();
          await supabase
            .from('resume_projects')
            .update({
              title: nextDoc.title,
              entry_file: nextDoc.entryFile,
              folders: nextDoc.folders ?? [],
              files: nextDoc.files ?? [],
              updated_at: nextDoc.updatedAt,
            })
            .eq('id', nextDoc.id)
            .eq('user_id', ctx.userId);
        }
        scheduleBackgroundIndex('copilot-studio-op', () => indexUserResume(ctx.userId, nextDoc));
      }

      ctx.clientActions.push({
        type: 'studio_file_op',
        op,
        path: resolvedPath,
        ...(resolvedNewPath ? { newPath: resolvedNewPath } : {}),
        ...(typeof rawArgs.content === 'string' ? { content: rawArgs.content } : {}),
        ...(typeof rawArgs.includeInMain === 'boolean'
          ? { includeInMain: rawArgs.includeInMain }
          : {}),
      });
      ctx.clientActions.push({ type: 'invalidate_tags', tags: ['Resume', 'ResumeList'] });

      return { ok: true, op, path: resolvedPath, newPath: resolvedNewPath || undefined };
    }

    case 'compile_resume': {
      const targetId =
        typeof rawArgs.documentId === 'string' && rawArgs.documentId.trim()
          ? rawArgs.documentId.trim()
          : ctx.uiContext?.activeDocumentId;
      ctx.clientActions.push({
        type: 'studio_compile',
        ...(targetId ? { documentId: targetId } : {}),
      });
      if (!ctx.uiContext?.currentRoute?.startsWith('/resume')) {
        ctx.clientActions.push({
          type: 'navigate',
          route: targetId ? `/resume?id=${encodeURIComponent(targetId)}` : '/resume',
          label: 'Open LaTeX Studio',
        });
      }
      return { compiling: true, documentId: targetId ?? null };
    }

    case 'control_app_feature': {
      const scope = String(rawArgs.scope ?? 'dashboard').trim();
      const action = String(rawArgs.action ?? '').trim();
      const payload: Record<string, unknown> =
        rawArgs.payload && typeof rawArgs.payload === 'object'
          ? { ...(rawArgs.payload as Record<string, unknown>) }
          : {};
      if (scope === 'jobs' && action === 'set_view' && payload.view === 'timeline') {
        payload.view = 'list';
      }
      if (scope === 'jobs' && action === 'set_filter' && payload.tab === 'in_progress') {
        payload.tab = 'active';
      }
      const routeMap: Record<string, string> = {
        dashboard: '/dashboard',
        templates: '/templates',
        studio: '/resume',
        ats: '/ats',
        jobs: '/jobs',
        interviewer: '/interviewer',
        settings: '/settings',
      };
      const targetRoute = routeMap[scope] ?? '/dashboard';
      if (
        !ctx.uiContext?.currentRoute?.startsWith(targetRoute) &&
        !(scope === 'settings' && (action === 'set_language' || action === 'set_country' || action === 'set_gender' || action === 'test_voice'))
      ) {
        ctx.clientActions.push({
          type: 'navigate',
          route: targetRoute,
          label: `Open ${scope}`,
        });
      }
      ctx.clientActions.push({
        type: 'dispatch_page_command',
        command: { scope, action, ...payload },
      });
      return { ok: true, scope, action, ...payload };
    }

    case 'run_ats_check': {
      const jd = String(rawArgs.jobDescription ?? '').trim();
      if (jd.length < 20) {
        return { analyzed: false, error: 'Please provide a Job Description of at least 20 characters.' };
      }
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.resumeId === 'string' ? rawArgs.resumeId : undefined,
      );
      if (!doc) {
        return { analyzed: false, error: 'No saved resume found to run ATS analysis.' };
      }
      const { runAtsAnalysisEngine } = await import('../../../services/atsEngine.js');
      const report = await runAtsAnalysisEngine({
        userId: ctx.userId,
        doc,
        jobDescription: jd,
        acceptedIds: [],
      });

      if (env.isSupabaseConfigured) {
        const supabase = getSupabaseAdmin();
        const reportKey = `${doc.id}-${crypto.createHash('md5').update(jd).digest('hex').slice(0, 8)}`;
        scheduleBackgroundIndex('copilot-ats', () =>
          indexUserAtsReport(ctx.userId, reportKey, report, doc.title),
        );
        await supabase
          .from('ats_reports')
          .upsert(
            {
              user_id: ctx.userId,
              resume_id: doc.id,
              resume_hash: crypto.createHash('md5').update(doc.id + doc.updatedAt).digest('hex'),
              jd_hash: crypto.createHash('md5').update(jd).digest('hex'),
              overall_score: report.overallScore,
              target_role: report.benchmark.detectedTargetRole,
              report_payload: report,
            },
            { onConflict: 'user_id,resume_hash,jd_hash' },
          )
          .then(() => undefined, () => undefined);
      }

      ctx.clientActions.push({
        type: 'invalidate_tags',
        tags: ['AtsMatch', 'GrowthAnalytics'],
      });

      return {
        analyzed: true,
        resumeTitle: doc.title,
        overallScore: report.overallScore,
        verdict: report.benchmark.verdictLabel,
        targetRole: report.benchmark.detectedTargetRole,
        executiveSummary: report.benchmark.aiExecutiveSummary,
        missingKeywords: report.keywordDetails
          .filter((k) => k.status === 'missing')
          .map((k) => k.term)
          .slice(0, 12),
        topMistakes: report.mistakes.slice(0, 5).map((m) => m.title),
      };
    }

    case 'generate_tailored_resume_copy': {
      const jd = String(rawArgs.jobDescription ?? '').trim();
      if (jd.length < 20) {
        return { tailored: false, error: 'Please provide a Job Description (20+ chars).' };
      }
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.resumeId === 'string' ? rawArgs.resumeId : undefined,
      );
      if (!doc) {
        return { tailored: false, error: 'No base resume found to tailor.' };
      }

      const result = await tailorResumeWithAi(ctx.provider, {
        userId: ctx.userId,
        model: ctx.model,
        sourceDoc: doc,
        jobDescription: jd,
        targetRole: typeof rawArgs.targetRole === 'string' ? rawArgs.targetRole : undefined,
      });

      const shouldSave = rawArgs.saveAsNewCopy !== false;
      if (shouldSave && env.isSupabaseConfigured) {
        const supabase = getSupabaseAdmin();
        const savedDoc: ResumeDocument = {
          ...result.tailoredDoc,
          id: `resume-${crypto.randomUUID().slice(0, 12)}`,
          title: result.tailoredTitle,
          parentResumeId: doc.id,
          tailoredForRole: result.targetRole,
          updatedAt: new Date().toISOString(),
        };

        await supabase.from('resume_projects').insert({
          id: savedDoc.id,
          user_id: ctx.userId,
          title: savedDoc.title,
          document_kind: 'resume',
          parent_resume_id: doc.id,
          tailored_for_role: result.targetRole,
          template: savedDoc.template,
          entry_file: savedDoc.entryFile ?? MAIN_ENTRY_FILE,
          folders: savedDoc.folders ?? [],
          files: savedDoc.files ?? [],
          section_order: savedDoc.sectionOrder,
          section_labels: savedDoc.sectionLabels ?? {},
          data: savedDoc.data,
          updated_at: savedDoc.updatedAt,
        });

        scheduleBackgroundIndex('copilot-tailor', () => indexUserResume(ctx.userId, savedDoc));
        ctx.clientActions.push({
          type: 'invalidate_tags',
          tags: ['ResumeList', 'GrowthAnalytics'],
        });
        ctx.clientActions.push({
          type: 'open_document',
          documentId: savedDoc.id,
          route: `/resume?id=${encodeURIComponent(savedDoc.id)}`,
          title: savedDoc.title,
        });

        return {
          tailored: true,
          savedDocumentId: savedDoc.id,
          tailoredTitle: savedDoc.title,
          targetRole: result.targetRole,
          estimatedScoreLiftPct: result.estimatedScoreLiftPct,
          changesSummary: result.changesSummary,
        };
      }

      return {
        tailored: true,
        tailoredTitle: result.tailoredTitle,
        targetRole: result.targetRole,
        estimatedScoreLiftPct: result.estimatedScoreLiftPct,
        changesSummary: result.changesSummary,
      };
    }

    case 'generate_cover_letter_for_job': {
      const jd = String(rawArgs.jobDescription ?? '').trim();
      if (jd.length < 20) {
        return { generated: false, error: 'Please provide a Job Description (20+ chars).' };
      }
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.resumeId === 'string' ? rawArgs.resumeId : undefined,
      );
      if (!doc) {
        return { generated: false, error: 'No saved resume found to ground the cover letter.' };
      }

      const result = await generateCoverLetterWithAi(ctx.provider, {
        userId: ctx.userId,
        model: ctx.model,
        sourceDoc: doc,
        jobDescription: jd,
        companyName: typeof rawArgs.companyName === 'string' ? rawArgs.companyName : undefined,
        targetRole: typeof rawArgs.targetRole === 'string' ? rawArgs.targetRole : undefined,
      });

      return {
        generated: true,
        companyName: result.companyName,
        targetRole: result.targetRole,
        coverLetterText: result.plainText,
        referralMessage: result.referralMessage,
      };
    }

    case 'fix_latex_error': {
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.documentId === 'string' ? rawArgs.documentId : undefined,
      );
      if (!doc) {
        return { fixed: false, error: 'No active resume/document found to inspect LaTeX files.' };
      }

      const requestedPath =
        typeof rawArgs.filePath === 'string' && rawArgs.filePath.trim()
          ? rawArgs.filePath.trim()
          : ctx.uiContext?.activeFilePath || doc.entryFile || MAIN_ENTRY_FILE;
      const targetFile =
        (doc.files ?? []).find((f) => f.path === requestedPath) ?? (doc.files ?? [])[0];
      if (!targetFile) {
        return { fixed: false, error: `No LaTeX file found at "${requestedPath}".` };
      }

      const fixed = await fixLatexWithAi(ctx.provider, {
        userId: ctx.userId,
        model: ctx.model,
        filePath: targetFile.path,
        latexSource: targetFile.content,
        issueTitle: String(rawArgs.issueTitle ?? ctx.uiContext?.activeCompileError ?? 'LaTeX compile error'),
        issueDescription: String(rawArgs.issueDescription ?? rawArgs.issueTitle ?? 'Fix the LaTeX syntax error'),
        targetLine: typeof rawArgs.targetLine === 'number' ? rawArgs.targetLine : undefined,
      });

      ctx.clientActions.push({
        type: 'apply_latex_fix',
        documentId: doc.id,
        filePath: targetFile.path,
        fixedSource: fixed.fixedSource,
        summary: fixed.summary,
      });

      return {
        fixed: true,
        documentId: doc.id,
        filePath: targetFile.path,
        summary: fixed.summary,
        explanation: fixed.explanation,
      };
    }

    case 'start_ai_interview': {
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.resumeId === 'string' ? rawArgs.resumeId : undefined,
      );
      const targetRole =
        typeof rawArgs.targetRole === 'string' && rawArgs.targetRole.trim()
          ? rawArgs.targetRole.trim()
          : doc?.tailoredForRole || doc?.data.personal.headline || undefined;

      const autoStart = rawArgs.autoStart !== false;
      const params = new URLSearchParams();
      if (doc?.id) params.set('resumeId', doc.id);
      if (targetRole) params.set('role', targetRole);
      if (autoStart) params.set('autostart', '1');
      const route = params.toString() ? `/interviewer?${params.toString()}` : '/interviewer';

      ctx.clientActions.push({
        type: 'start_interview',
        resumeId: doc?.id,
        resumeTitle: doc?.title,
        targetRole,
        route,
      });

      return {
        ready: true,
        route,
        autoStart,
        resumeTitle: doc?.title ?? null,
        targetRole: targetRole ?? null,
      };
    }

    case 'delete_document': {
      const doc = await resolveTargetResume(
        ctx,
        typeof rawArgs.documentId === 'string' ? rawArgs.documentId : undefined,
      );
      if (!doc) {
        return { deleted: false, error: 'Target document not found.' };
      }

      const isConfirmed =
        Boolean(options?.allowDestructiveWithConfirmFlag) && rawArgs.confirmed === true;

      if (!isConfirmed) {
        const confirmationId = `conf-${crypto.randomUUID().slice(0, 10)}`;
        ctx.pendingConfirmations.push({
          confirmationId,
          toolName: 'delete_document',
          title: `Delete "${doc.title}"?`,
          description: `This permanently removes "${doc.title}" (${doc.entryFile ?? MAIN_ENTRY_FILE}) and its files.`,
          dangerLevel: 'high',
          arguments: {
            documentId: doc.id,
            confirmed: true,
          },
        });
        return {
          requiresConfirmation: true,
          confirmationId,
          message: `Waiting for explicit user confirmation to delete "${doc.title}".`,
        };
      }

      if (ctx.repos?.deleteResume) {
        await ctx.repos.deleteResume(ctx.userId, doc.id);
      } else if (env.isSupabaseConfigured) {
        const supabase = getSupabaseAdmin();
        await supabase
          .from('resume_projects')
          .delete()
          .eq('id', doc.id)
          .eq('user_id', ctx.userId);
      }

      const docKind = doc.documentKind || resolveDocumentKindFromEntryFile(doc.entryFile);
      scheduleBackgroundIndex('copilot-doc-delete', () =>
        deleteUserSourceChunks(
          ctx.userId,
          docKind === 'cover-letter' ? 'cover-letter' : docKind === 'resume' ? 'resume' : 'custom-doc',
          doc.id,
        ),
      );
      ctx.clientActions.push({
        type: 'invalidate_tags',
        tags: ['ResumeList', 'GrowthAnalytics'],
      });
      ctx.clientActions.push({
        type: 'show_toast',
        message: `Deleted "${doc.title}"`,
        tone: 'info',
      });
      return { deleted: true, deletedId: doc.id, title: doc.title };
    }

    default:
      return null;
  }
}
