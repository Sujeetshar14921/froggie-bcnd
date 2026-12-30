import crypto from 'node:crypto';
import { detectTargetRoleFromJd, extractPlainTextFromResume } from '../../services/atsEngine.js';
import {
  buildCoverLetterLatexDocument,
  buildProjectFiles,
  generateMonolithicLatex,
} from '../../services/latexDocBuilder.js';
import type { AtsSuggestion, ResumeDocument } from '../../types/domain.js';
import type {
  AiCompletionProvider,
  AtsEnrichInput,
  AtsEnrichOutput,
  AtsOptimizeInput,
  AtsOptimizeOutput,
  CoverLetterAiInput,
  CoverLetterAiOutput,
  TailorResumeInput,
  TailorResumeOutput,
} from '../types.js';

function mergeRewrittenBullets<T extends { bullets: string }>(
  entries: T[],
  rewritten?: string[][],
): T[] {
  if (!Array.isArray(rewritten)) return entries;
  return entries.map((entry, idx) => {
    const nextBullets = rewritten[idx];
    if (!Array.isArray(nextBullets) || nextBullets.length === 0) return entry;
    const cleaned = nextBullets.map((b) => String(b).trim()).filter(Boolean).join('\n');
    return cleaned ? { ...entry, bullets: cleaned } : entry;
  });
}

export function rebuildResumeLatexFiles(doc: ResumeDocument): ResumeDocument {
  const rebuilt = buildProjectFiles(doc);
  return {
    ...doc,
    files: rebuilt.files,
    folders: rebuilt.folders,
    entryFile: 'resume.tex',
    updatedAt: new Date().toISOString(),
  };
}

function normalizeTargetSection(raw?: string): AtsSuggestion['targetSection'] {
  if (raw === 'summary' || raw === 'experience' || raw === 'projects' || raw === 'skills') {
    return raw;
  }
  return 'experience';
}

/**
 * Generates comprehensive AI-based ATS suggestions, executive verdict, strengths,
 * and priority actions grounded strictly in the user's resume and target JD.
 */
export async function enrichAtsAnalysisWithAi(
  provider: AiCompletionProvider,
  input: AtsEnrichInput,
): Promise<AtsEnrichOutput> {
  const fallbackResult: AtsEnrichOutput = {
    executiveSummary: input.fallbackSummary,
    topStrengths: input.fallbackStrengths ?? [],
    priorityActions: input.fallbackPriorityActions ?? [],
    suggestions: input.fallbackSuggestions,
    enriched: false,
  };

  if (!provider.isConfigured()) {
    return fallbackResult;
  }

  try {
    const { data, model } = await provider.completeJson<{
      executiveSummary?: string;
      topStrengths?: string[];
      priorityActions?: string[];
      suggestions?: Array<{
        categoryLabel?: string;
        impactLevel?: 'high' | 'medium';
        deltaPoints?: number;
        targetSection?: string;
        rationale?: string;
        beforeText?: string;
        afterText?: string;
        highlightTerm?: string;
        confirmationLabel?: string;
      }>;
    }>({
      userId: input.userId,
      endpoint: 'ats-analyze',
      model: input.model,
      systemPrompt: [
        'You are an expert technical ATS resume reviewer and career strategist.',
        'Analyze the resume against the target Job Description and produce ONLY honest, fact-grounded suggestions using real facts from the candidate resume—never invent fake employers, degrees, or fabricated metrics.',
        'Return strict JSON with keys:',
        '"executiveSummary" (2 sharp sentences summarizing ATS alignment and biggest bottleneck),',
        '"topStrengths" (array of 2-3 concise strengths),',
        '"priorityActions" (array of 2-3 crisp action steps),',
        '"suggestions" (array of 4-6 high-value concrete rewrites across "summary", "experience", "projects", and "skills").',
        'Each suggestion MUST contain: categoryLabel, impactLevel ("high"|"medium"), deltaPoints (integer 2..6), targetSection ("summary"|"experience"|"projects"|"skills"), rationale (1 sentence), beforeText (exact snippet from resume), afterText (rewritten improvement), highlightTerm (important term inside afterText), confirmationLabel (truthfulness checkbox text).',
      ].join(' '),
      userPrompt: JSON.stringify({
        targetRole: input.targetRole,
        overallScore: input.overallScore,
        matchedKeywords: input.matchedKeywords,
        missingKeywords: input.missingKeywords,
        listedNotProven: input.listedNotProven ?? [],
        resumeData: input.resumeData,
        resumePreview: input.plainTextPreview.slice(0, 3500),
        jobDescription: input.jobDescription.slice(0, 3000),
      }),
      maxTokens: 2800,
    });

    const executiveSummary =
      typeof data.executiveSummary === 'string' && data.executiveSummary.trim()
        ? data.executiveSummary.trim()
        : input.fallbackSummary;

    const aiSuggestions: AtsSuggestion[] = [];
    if (Array.isArray(data.suggestions)) {
      for (const [idx, item] of data.suggestions.slice(0, 6).entries()) {
        const beforeText = item?.beforeText?.trim();
        const afterText = item?.afterText?.trim();
        if (!beforeText || !afterText) continue;
        const deltaPoints =
          typeof item.deltaPoints === 'number'
            ? Math.max(2, Math.min(7, Math.round(item.deltaPoints)))
            : item.impactLevel === 'high'
              ? 5
              : 3;
        const impactLevel: 'high' | 'medium' =
          item.impactLevel === 'high' || deltaPoints >= 4 ? 'high' : 'medium';
        const targetSection = normalizeTargetSection(item.targetSection);
        const highlightTerm =
          item.highlightTerm?.trim() || afterText.split(/\s+/).slice(0, 2).join(' ');

        aiSuggestions.push({
          id: `ai-sug-${idx + 1}-${crypto.createHash('md5').update(afterText).digest('hex').slice(0, 6)}`,
          categoryLabel: item.categoryLabel?.trim() || 'AI Resume Upgrade',
          impactLabel: `${impactLevel === 'high' ? 'High' : 'Medium'} Impact (+${deltaPoints}%) • AI ${targetSection.toUpperCase()}`,
          impactLevel,
          deltaPoints,
          targetSection,
          rationale: item.rationale?.trim() || 'Improves role-specific ATS alignment and impact clarity.',
          beforeText,
          afterText,
          highlightTerm,
          confirmationLabel:
            item.confirmationLabel?.trim() ||
            `I confirm this AI-suggested ${targetSection} update is accurate`,
        });
      }
    }

    const topStrengths =
      Array.isArray(data.topStrengths) && data.topStrengths.length > 0
        ? data.topStrengths.map((s) => String(s).trim()).filter(Boolean).slice(0, 3)
        : (input.fallbackStrengths ?? []);

    const priorityActions =
      Array.isArray(data.priorityActions) && data.priorityActions.length > 0
        ? data.priorityActions.map((s) => String(s).trim()).filter(Boolean).slice(0, 3)
        : (input.fallbackPriorityActions ?? []);

    return {
      executiveSummary,
      topStrengths,
      priorityActions,
      suggestions: aiSuggestions.length > 0 ? aiSuggestions : input.fallbackSuggestions,
      enriched:
        aiSuggestions.length > 0 ||
        (typeof data.executiveSummary === 'string' && data.executiveSummary.trim().length > 0),
      model,
    };
  } catch {
    return fallbackResult;
  }
}

/** Optimizes resume summary, bullets, and skills against ATS findings using the active AI provider. */
export async function optimizeResumeWithAi(
  provider: AiCompletionProvider,
  input: AtsOptimizeInput,
): Promise<AtsOptimizeOutput> {
  const targetRole = detectTargetRoleFromJd(input.jobDescription);

  const { data, model, latencyMs } = await provider.completeJson<{
    summaryText?: string;
    experienceBullets?: string[][];
    skills?: { languages?: string; frameworks?: string; tools?: string };
    changeSummary?: string;
    estimatedDelta?: number;
  }>({
    userId: input.userId,
    endpoint: 'optimize-ats',
    model: input.model,
    systemPrompt: [
      'You are an honest ATS resume optimizer.',
      'Improve resume wording, quantified framing, or skill organization strictly from existing facts in the resume—never invent fake employers, degrees, or fabricated metrics.',
      'Return strict JSON with keys:',
      '"summaryText" (string),',
      '"experienceBullets" (array of string arrays matching the input experience entries order, each entry containing bullet strings without leading "-"),',
      '"skills" ({ "languages": string, "frameworks": string, "tools": string }),',
      '"changeSummary" (1 concise sentence),',
      '"estimatedDelta" (integer 2..15).',
    ].join(' '),
    userPrompt: JSON.stringify({
      target: input.target,
      targetRole,
      targetKeyword: input.targetKeyword,
      targetKeywordStatus: input.targetKeywordStatus,
      mistake: input.mistake,
      suggestion: input.suggestion,
      missingKeywords: input.missingKeywords,
      jobDescription: input.jobDescription.slice(0, 2500),
      resumeData: {
        summary: input.doc.data.summary,
        experience: input.doc.data.experience,
        skills: input.doc.data.skills,
      },
    }),
    maxTokens: 3200,
  });

  const nextDoc: ResumeDocument = structuredClone(input.doc);
  if (typeof data.summaryText === 'string' && data.summaryText.trim()) {
    nextDoc.data.summary = data.summaryText.trim();
  }
  nextDoc.data.experience = mergeRewrittenBullets(nextDoc.data.experience, data.experienceBullets);
  if (data.skills && typeof data.skills === 'object') {
    nextDoc.data.skills = {
      languages:
        typeof data.skills.languages === 'string'
          ? data.skills.languages
          : nextDoc.data.skills.languages,
      frameworks:
        typeof data.skills.frameworks === 'string'
          ? data.skills.frameworks
          : nextDoc.data.skills.frameworks,
      tools:
        typeof data.skills.tools === 'string' ? data.skills.tools : nextDoc.data.skills.tools,
    };
  }

  const updatedDoc = rebuildResumeLatexFiles(nextDoc);

  return {
    mode: 'live',
    provider: provider.id,
    model,
    updatedDoc,
    updatedLatexSource: generateMonolithicLatex(updatedDoc),
    summary: data.changeSummary || 'Optimized resume with Groq AI.',
    estimatedDelta:
      typeof data.estimatedDelta === 'number'
        ? Math.max(1, Math.min(20, Math.round(data.estimatedDelta)))
        : 5,
    latencyMs,
  };
}

/** Creates a separate JD-tailored clone of a candidate resume across headline, summary, experience, projects, and skills. */
export async function tailorResumeWithAi(
  provider: AiCompletionProvider,
  input: TailorResumeInput,
): Promise<TailorResumeOutput> {
  const resolvedRole = input.targetRole?.trim() || detectTargetRoleFromJd(input.jobDescription);

  const { data, model, latencyMs } = await provider.completeJson<{
    tailoredHeadline?: string;
    tailoredSummary?: string;
    reorderedExperienceBullets?: string[][];
    tailoredProjectBullets?: string[][];
    tailoredSkills?: { languages?: string; frameworks?: string; tools?: string };
    changesSummary?: string[];
    estimatedScoreLiftPct?: number;
  }>({
    userId: input.userId,
    endpoint: 'tailor-resume',
    model: input.model,
    systemPrompt: [
      'You create a dedicated tailored resume version aligned to a specific target Job Description.',
      'Adapt headline, summary, experience bullets, project bullets, and skills ordering STRICTLY using truthful facts already present in the source resume—no fabricated jobs, degrees, or fake metrics.',
      'Return strict JSON with keys:',
      '"tailoredHeadline" (concise role-aligned headline),',
      '"tailoredSummary" (2-3 crisp lines aligned with JD),',
      '"reorderedExperienceBullets" (array of string arrays matching each experience entry),',
      '"tailoredProjectBullets" (array of string arrays matching each project entry),',
      '"tailoredSkills" ({ "languages": string, "frameworks": string, "tools": string } prioritized with JD-relevant existing skills first),',
      '"changesSummary" (array of 3-5 concise bullet descriptions),',
      '"estimatedScoreLiftPct" (integer 3..20).',
    ].join(' '),
    userPrompt: JSON.stringify({
      targetRole: resolvedRole,
      jobDescription: input.jobDescription.slice(0, 3500),
      sourceResume: extractPlainTextFromResume(input.sourceDoc),
      headline: input.sourceDoc.data.personal.headline,
      experienceEntries: input.sourceDoc.data.experience,
      projectEntries: input.sourceDoc.data.projects,
      skills: input.sourceDoc.data.skills,
    }),
    maxTokens: 3600,
  });

  const cloned: ResumeDocument = structuredClone(input.sourceDoc);
  const shortSlug = resolvedRole
    .replace(/[^a-zA-Z0-9]+/g, '_')
    .replace(/^_+|_+$/g, '')
    .slice(0, 22);
  const tailoredTitle = `${input.sourceDoc.title}_${shortSlug || 'Tailored'}`;

  if (typeof data.tailoredHeadline === 'string' && data.tailoredHeadline.trim()) {
    cloned.data.personal.headline = data.tailoredHeadline.trim();
  }
  if (typeof data.tailoredSummary === 'string' && data.tailoredSummary.trim()) {
    cloned.data.summary = data.tailoredSummary.trim();
  }
  cloned.data.experience = mergeRewrittenBullets(
    cloned.data.experience,
    data.reorderedExperienceBullets,
  );
  cloned.data.projects = mergeRewrittenBullets(
    cloned.data.projects,
    data.tailoredProjectBullets,
  );
  if (data.tailoredSkills && typeof data.tailoredSkills === 'object') {
    cloned.data.skills = {
      languages:
        typeof data.tailoredSkills.languages === 'string'
          ? data.tailoredSkills.languages.trim()
          : cloned.data.skills.languages,
      frameworks:
        typeof data.tailoredSkills.frameworks === 'string'
          ? data.tailoredSkills.frameworks.trim()
          : cloned.data.skills.frameworks,
      tools:
        typeof data.tailoredSkills.tools === 'string'
          ? data.tailoredSkills.tools.trim()
          : cloned.data.skills.tools,
    };
  }

  cloned.id = `resume-tailor-${crypto.randomUUID().slice(0, 10)}`;
  cloned.title = tailoredTitle;
  cloned.documentKind = 'resume';
  cloned.parentResumeId = input.sourceDoc.id;
  cloned.tailoredForRole = resolvedRole;

  const tailoredDoc = rebuildResumeLatexFiles(cloned);

  return {
    mode: 'live',
    provider: provider.id,
    model,
    tailoredTitle,
    targetRole: resolvedRole,
    tailoredDoc,
    changesSummary:
      Array.isArray(data.changesSummary) && data.changesSummary.length > 0
        ? data.changesSummary
        : [`Tailored Headline, Summary, Experience, Projects & Skills for ${resolvedRole}`],
    estimatedScoreLiftPct:
      typeof data.estimatedScoreLiftPct === 'number'
        ? Math.max(2, Math.min(20, Math.round(data.estimatedScoreLiftPct)))
        : 9,
    latencyMs,
  };
}

/** Generates a tailored AI Cover Letter (LaTeX + plain text) and referral outreach DM from resume + JD. */
export async function generateCoverLetterWithAi(
  provider: AiCompletionProvider,
  input: CoverLetterAiInput,
): Promise<CoverLetterAiOutput> {
  const resolvedRole = input.targetRole?.trim() || detectTargetRoleFromJd(input.jobDescription);
  const resolvedCompany = input.companyName?.trim() || '';
  const tone = input.tone ?? 'professional';

  const { data, model, latencyMs } = await provider.completeJson<{
    companyName?: string;
    salutation?: string;
    paragraphs?: string[];
    closing?: string;
    referralMessage?: string;
  }>({
    userId: input.userId,
    endpoint: 'generate-cover-letter',
    model: input.model,
    systemPrompt: [
      'You write compelling, tailored software/engineering cover letters and recruiter referral DMs grounded strictly in facts from the candidate resume.',
      'Highlight concrete matching skills, systems, and real outcomes relevant to the target Job Description—never fabricate employers, titles, or fake metrics.',
      'Return strict JSON with keys:',
      '"companyName" (extracted from JD if present or ""),',
      '"salutation" (e.g. "Dear Hiring Team," or "Dear Hiring Manager,"),',
      '"paragraphs" (array of 3-4 crisp, natural, high-signal paragraphs covering role hook, key relevant impact from resume, and closing call-to-action),',
      '"closing" (e.g. "Sincerely,"),',
      '"referralMessage" (concise 3-4 line LinkedIn/email referral outreach message referencing matching experience).',
    ].join(' '),
    userPrompt: JSON.stringify({
      candidateName: input.sourceDoc.data.personal.fullName,
      headline: input.sourceDoc.data.personal.headline,
      targetRole: resolvedRole,
      companyName: resolvedCompany,
      tone,
      jobDescription: input.jobDescription.slice(0, 3500),
      sourceResume: extractPlainTextFromResume(input.sourceDoc),
    }),
    maxTokens: 2400,
  });

  const companyName = data.companyName?.trim() || resolvedCompany;
  const salutation = data.salutation?.trim() || 'Dear Hiring Manager,';
  const closing = data.closing?.trim() || 'Sincerely,';
  const rawParagraphs = Array.isArray(data.paragraphs)
    ? data.paragraphs.map((p) => String(p).trim()).filter(Boolean).slice(0, 5)
    : [];

  const paragraphs =
    rawParagraphs.length > 0
      ? rawParagraphs
      : [
          `I am excited to apply for the ${resolvedRole} position${companyName ? ` at ${companyName}` : ''}. Based on my experience highlighted in my resume, my background aligns closely with your core engineering requirements.`,
          'I focus on shipping reliable, maintainable systems and delivering measurable performance and user improvements across teams.',
          'Thank you for your time and consideration. I welcome the opportunity to discuss how I can contribute right away.',
        ];

  const latexSource = buildCoverLetterLatexDocument({
    fullName: input.sourceDoc.data.personal.fullName || 'Candidate Name',
    email: input.sourceDoc.data.personal.email,
    phone: input.sourceDoc.data.personal.phone,
    location: input.sourceDoc.data.personal.location,
    targetRole: resolvedRole,
    companyName,
    salutation,
    paragraphs,
    closing,
  });

  const plainText = [
    salutation,
    '',
    ...paragraphs.flatMap((p) => [p, '']),
    closing,
    input.sourceDoc.data.personal.fullName || 'Candidate Name',
  ].join('\n');

  const referralMessage =
    data.referralMessage?.trim() ||
    `Hi [Name], I noticed your team${companyName ? ` at ${companyName}` : ''} is hiring for ${resolvedRole}. My experience aligns closely with your stack, and I'd love a brief chat or referral if you're open to it. Happy to share my tailored resume & cover letter! — ${input.sourceDoc.data.personal.fullName || 'Candidate'}`;

  return {
    mode: 'live',
    provider: provider.id,
    model,
    targetRole: resolvedRole,
    companyName,
    salutation,
    paragraphs,
    closing,
    plainText,
    latexSource,
    referralMessage,
    latencyMs,
  };
}
