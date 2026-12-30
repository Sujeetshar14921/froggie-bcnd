import crypto from 'node:crypto';
import type {
  AtsComparisonResult,
  InterviewSessionSummary,
  JobApplication,
  ResumeDocument,
} from '../../types/domain.js';
import type { RagChunkRecord, RagSearchHit } from '../types.js';

export interface IndexedChunkInput extends RagChunkRecord {
  contentHash: string;
}

export function computeContentHash(text: string): string {
  return crypto.createHash('sha256').update(text).digest('hex').slice(0, 24);
}

export function stripLatexMacros(raw: string): string {
  return raw
    .replace(/%[^\n]*/g, ' ')
    .replace(/\\(?:usepackage|documentclass|geometry|hypersetup|setlength|pagestyle|newcommand|renewcommand|def)\b[^\n]*/g, ' ')
    .replace(/\\href\{([^}]*)\}\{([^}]*)\}/g, '$2 ($1)')
    .replace(/\\[a-zA-Z]+\*?(\[[^\]]*\])?/g, ' ')
    .replace(/[{}~\\]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

export function chunkTextDocument(
  rawText: string,
  maxChars = 900,
  overlapChars = 120,
): string[] {
  const clean = rawText.replace(/\r\n/g, '\n').trim();
  if (!clean) return [];
  if (clean.length <= maxChars) return [clean];

  const chunks: string[] = [];
  let cursor = 0;
  while (cursor < clean.length) {
    let end = Math.min(clean.length, cursor + maxChars);
    if (end < clean.length) {
      const lastBreak = Math.max(
        clean.lastIndexOf('\n', end),
        clean.lastIndexOf('. ', end),
        clean.lastIndexOf(' ', end),
      );
      if (lastBreak > cursor + Math.floor(maxChars * 0.55)) {
        end = lastBreak + 1;
      }
    }
    const piece = clean.slice(cursor, end).trim();
    if (piece) chunks.push(piece);
    if (end >= clean.length) break;
    cursor = Math.max(cursor + 1, end - overlapChars);
  }
  return chunks;
}

export function buildResumeChunks(doc: ResumeDocument): IndexedChunkInput[] {
  const docKind =
    doc.documentKind === 'cover-letter'
      ? 'cover-letter'
      : doc.documentKind === 'resume' || !doc.documentKind
        ? 'resume'
        : 'custom-doc';

  const sections: Array<{ label: string; body: string }> = [];
  const p = doc.data.personal;
  if (p.fullName || p.headline || p.email || p.location || doc.data.summary) {
    sections.push({
      label: 'Profile & Summary',
      body: [
        `Document: ${doc.title} (${docKind}, entry: ${doc.entryFile ?? 'resume.tex'}, template: ${doc.template})`,
        p.fullName ? `Name: ${p.fullName}` : '',
        p.headline ? `Headline: ${p.headline}` : '',
        p.location ? `Location: ${p.location}` : '',
        p.email ? `Email: ${p.email}` : '',
        doc.data.summary ? `Summary: ${doc.data.summary}` : '',
        doc.tailoredForRole ? `Tailored For Role: ${doc.tailoredForRole}` : '',
      ]
        .filter(Boolean)
        .join('\n'),
    });
  }

  if (doc.data.experience.length > 0) {
    sections.push({
      label: 'Experience',
      body: doc.data.experience
        .map((ex) => `${ex.role} at ${ex.company} (${ex.period}): ${ex.bullets}`)
        .join('\n\n'),
    });
  }

  if (doc.data.projects.length > 0 || doc.data.skills.languages || doc.data.skills.frameworks || doc.data.skills.tools) {
    const projectLines = doc.data.projects.map(
      (pr) => `Project ${pr.name} [${pr.stack}]: ${pr.bullets}`,
    );
    const skillsLine = [
      doc.data.skills.languages ? `Languages: ${doc.data.skills.languages}` : '',
      doc.data.skills.frameworks ? `Frameworks: ${doc.data.skills.frameworks}` : '',
      doc.data.skills.tools ? `Tools: ${doc.data.skills.tools}` : '',
    ]
      .filter(Boolean)
      .join(' | ');
    sections.push({
      label: 'Skills & Projects',
      body: [skillsLine, ...projectLines].filter(Boolean).join('\n'),
    });
  }

  if (doc.data.education.length > 0 || doc.data.certifications.length > 0 || doc.data.achievements.length > 0) {
    sections.push({
      label: 'Education & Credentials',
      body: [
        ...doc.data.education.map((ed) => `${ed.degree} — ${ed.school} (${ed.period}) GPA: ${ed.gpa}`),
        ...doc.data.certifications.map((c) => `Certification: ${c.name} (${c.issuer}, ${c.year})`),
        ...doc.data.achievements.map((a) => `Achievement: ${a.title} — ${a.detail}`),
      ]
        .filter(Boolean)
        .join('\n'),
    });
  }

  const textFiles = (doc.files ?? []).filter(
    (f) => /\.(tex|bib|cls|sty|md|txt)$/i.test(f.path) && (f.content ?? '').trim().length > 0,
  );
  if (textFiles.length > 0) {
    const latexPlain = textFiles
      .map((f) => `[File: ${f.path}] ${stripLatexMacros(f.content)}`)
      .join('\n');
    for (const [idx, piece] of chunkTextDocument(latexPlain, 950, 100).slice(0, 6).entries()) {
      sections.push({
        label: `LaTeX Source Part ${idx + 1}`,
        body: `Document: ${doc.title} (${doc.entryFile ?? 'resume.tex'})\n${piece}`,
      });
    }
  }

  return sections
    .filter((s) => s.body.trim().length > 0)
    .map((sec, idx) => {
      const content = sec.body.trim();
      const title = `${doc.title} — ${sec.label}`;
      return {
        id: `user:doc:${doc.id}:${idx}`,
        scope: 'user',
        sourceType: docKind,
        sourceId: doc.id,
        title,
        content,
        metadata: {
          documentId: doc.id,
          documentTitle: doc.title,
          documentKind: docKind,
          entryFile: doc.entryFile ?? 'resume.tex',
          template: doc.template,
          section: sec.label,
        },
        contentHash: computeContentHash(`${title}::${content}`),
      };
    });
}

export function buildJobChunks(job: JobApplication): IndexedChunkInput[] {
  const roundSummary =
    job.rounds.length > 0
      ? job.rounds
          .map(
            (r) =>
              `- ${r.name}: status=${r.status}${r.scheduledAt ? `, at=${r.scheduledAt}` : ''}${r.notes ? `, notes=${r.notes}` : ''}`,
          )
          .join('\n')
      : 'No rounds scheduled yet.';

  const content = [
    `Job Application: ${job.company} — ${job.role}`,
    `Status: ${job.status} | Applied: ${job.appliedDate}${job.location ? ` | Location: ${job.location}` : ''}${job.workMode ? ` (${job.workMode})` : ''}`,
    job.salary ? `Compensation: ${job.salary}` : '',
    job.resumeTitle ? `Linked Resume: ${job.resumeTitle}` : '',
    job.nextRoundAt ? `Next Round Scheduled At: ${job.nextRoundAt}` : '',
    job.notes ? `Notes: ${job.notes}` : '',
    `Interview Rounds:\n${roundSummary}`,
  ]
    .filter(Boolean)
    .join('\n');

  const title = `Job: ${job.company} (${job.role}) [${job.status}]`;
  return [
    {
      id: `user:job:${job.id}:0`,
      scope: 'user',
      sourceType: 'job',
      sourceId: job.id,
      title,
      content,
      metadata: {
        jobId: job.id,
        company: job.company,
        role: job.role,
        status: job.status,
        nextRoundAt: job.nextRoundAt ?? null,
      },
      contentHash: computeContentHash(`${title}::${content}`),
    },
  ];
}

export function buildAtsReportChunk(
  reportId: string,
  report: AtsComparisonResult,
  resumeTitle?: string,
): IndexedChunkInput {
  const matched = (report.matchedKeywords ?? []).slice(0, 15);
  const missing = (report.missingKeywords ?? []).slice(0, 15);
  const categoryLine = (report.categories ?? [])
    .map((c) => `${c.label}: ${c.score}%`)
    .join(', ');

  const content = [
    `ATS Analysis for ${resumeTitle || 'Resume'} targeting ${report.benchmark.detectedTargetRole}`,
    `Overall ATS Score: ${report.overallScore}% (${report.benchmark.verdictLabel})`,
    categoryLine ? `Breakdown: ${categoryLine}` : '',
    matched.length > 0 ? `Matched Keywords: ${matched.join(', ')}` : '',
    missing.length > 0 ? `Missing Keywords: ${missing.join(', ')}` : '',
    report.mistakes.length > 0
      ? `Top Mistakes: ${report.mistakes
          .slice(0, 5)
          .map((m) => `${m.title} (${m.severity})`)
          .join('; ')}`
      : '',
    `Executive Summary: ${report.benchmark.aiExecutiveSummary}`,
  ]
    .filter(Boolean)
    .join('\n');

  const title = `ATS Report: ${report.benchmark.detectedTargetRole} (${report.overallScore}%)`;
  return {
    id: `user:ats:${reportId}:0`,
    scope: 'user',
    sourceType: 'ats-report',
    sourceId: reportId,
    title,
    content,
    metadata: {
      overallScore: report.overallScore,
      targetRole: report.benchmark.detectedTargetRole,
      resumeTitle: resumeTitle ?? '',
    },
    contentHash: computeContentHash(`${title}::${content}`),
  };
}

export function buildInterviewSessionChunk(session: InterviewSessionSummary): IndexedChunkInput {
  const transcriptSnippet = session.transcript
    .slice(0, 6)
    .map((t) => `${t.speaker}: ${t.text}${t.scoreOutOf10 ? ` (score ${t.scoreOutOf10}/10)` : ''}`)
    .join('\n');

  const content = [
    `Mock Interview Session (${session.difficulty}) for ${session.targetRole} using ${session.resumeTitle}`,
    `Completed At: ${session.completedAt}`,
    `Overall Score: ${session.overallScorePct}% | Integrity: ${session.integrityScorePct}% | Answered: ${session.answeredCount}, Coached: ${session.coachedCount}`,
    session.weakTopics.length > 0 ? `Weak Topics: ${session.weakTopics.join(', ')}` : 'Weak Topics: None flagged',
    transcriptSnippet ? `Transcript Highlights:\n${transcriptSnippet}` : '',
  ]
    .filter(Boolean)
    .join('\n');

  const title = `Interview: ${session.targetRole} (${session.overallScorePct}%)`;
  return {
    id: `user:interview:${session.id}:0`,
    scope: 'user',
    sourceType: 'interview-session',
    sourceId: session.id,
    title,
    content,
    metadata: {
      sessionId: session.id,
      targetRole: session.targetRole,
      overallScorePct: session.overallScorePct,
      weakTopics: session.weakTopics,
    },
    contentHash: computeContentHash(`${title}::${content}`),
  };
}

const STOP_WORDS = new Set([
  'the', 'is', 'at', 'of', 'on', 'and', 'a', 'an', 'in', 'to', 'for', 'with',
  'my', 'me', 'how', 'what', 'can', 'you', 'this', 'that', 'are', 'was', 'were',
  'do', 'does', 'did', 'ka', 'ki', 'ke', 'ko', 'hai', 'aur', 'kya', 'mein',
  'mere', 'mera', 'meri', 'kar', 'karo', 'karke', 'batao', 'dikhao',
]);

function tokenize(text: string): string[] {
  return text
    .toLowerCase()
    .replace(/[^a-z0-9.+_-]+/g, ' ')
    .split(/\s+/)
    .filter((tok) => tok.length >= 2 && !STOP_WORDS.has(tok));
}

/** Deterministic lexical BM25-style scorer used cleanly when Supabase RPC is offline/unavailable. */
export function scoreLocalChunks(
  query: string,
  chunks: RagChunkRecord[],
  options?: { sourceTypes?: string[]; limit?: number },
): RagSearchHit[] {
  const qTokens = tokenize(query);
  const filtered = options?.sourceTypes?.length
    ? chunks.filter((c) => options.sourceTypes!.includes(c.sourceType))
    : chunks;

  if (filtered.length === 0) return [];
  const limit = Math.max(1, Math.min(options?.limit ?? 8, 25));

  const scored: RagSearchHit[] = filtered.map((chunk) => {
    if (qTokens.length === 0) {
      return { ...chunk, score: 0.1 };
    }
    const titleLower = chunk.title.toLowerCase();
    const contentLower = chunk.content.toLowerCase();
    let score = 0;
    let uniqueHits = 0;

    for (const tok of qTokens) {
      const inTitle = titleLower.includes(tok);
      const inBody = contentLower.includes(tok);
      if (inTitle || inBody) uniqueHits += 1;
      if (inTitle) score += 2.2;
      if (inBody) {
        const occurrences = Math.min(4, contentLower.split(tok).length - 1);
        score += 1 + occurrences * 0.35;
      }
    }

    const coverageBoost = uniqueHits / Math.max(1, qTokens.length);
    return {
      ...chunk,
      score: Number((score + coverageBoost * 1.5).toFixed(4)),
    };
  });

  const nonZero = scored
    .filter((s) => s.score > 0.1)
    .sort((a, b) => b.score - a.score);

  return (nonZero.length > 0 ? nonZero : scored.slice(0, limit)).slice(0, limit);
}
