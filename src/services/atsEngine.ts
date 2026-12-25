import crypto from 'node:crypto';
import { aiService } from '../ai/index.js';
import type {
  AtsBenchmarkSummary,
  AtsCategoryScore,
  AtsComparisonResult,
  AtsKeywordDetail,
  AtsMistakeItem,
  AtsParsedEntities,
  AtsPdfAuditReport,
  AtsReadabilityMetrics,
  AtsSectionAudit,
  AtsSkillGapSummary,
  AtsSuggestion,
  ResumeDocument,
} from '../types/domain.js';

const KNOWN_KEYWORDS: Array<{ term: string; synonyms?: string[] }> = [
  { term: 'TypeScript', synonyms: ['TS'] },
  { term: 'JavaScript', synonyms: ['JS', 'ES6'] },
  { term: 'React', synonyms: ['React.js', 'ReactJS'] },
  { term: 'Next.js', synonyms: ['NextJS'] },
  { term: 'Tailwind CSS', synonyms: ['Tailwind'] },
  { term: 'Redux', synonyms: ['Redux Toolkit', 'RTK'] },
  { term: 'Node.js', synonyms: ['NodeJS', 'Node'] },
  { term: 'Express', synonyms: ['Express.js'] },
  { term: 'Go', synonyms: ['Golang'] },
  { term: 'Python' },
  { term: 'Java' },
  { term: 'C++' },
  { term: 'Rust' },
  { term: 'SQL', synonyms: ['PostgreSQL', 'MySQL'] },
  { term: 'PostgreSQL', synonyms: ['Postgres', 'SQL'] },
  { term: 'Supabase' },
  { term: 'MongoDB' },
  { term: 'Redis' },
  { term: 'REST APIs', synonyms: ['REST API', 'RESTful', 'HTTP APIs', 'APIs'] },
  { term: 'GraphQL' },
  { term: 'gRPC' },
  { term: 'OpenAPI', synonyms: ['Swagger'] },
  { term: 'Docker', synonyms: ['Containerized', 'Containers'] },
  { term: 'Kubernetes', synonyms: ['K8s'] },
  { term: 'AWS', synonyms: ['Amazon Web Services'] },
  { term: 'GCP', synonyms: ['Google Cloud'] },
  { term: 'Terraform' },
  { term: 'CI/CD', synonyms: ['GitHub Actions', 'GitLab CI', 'Jenkins'] },
  { term: 'Distributed systems', synonyms: ['Raft', 'microservices', 'distributed'] },
  { term: 'Microservices', synonyms: ['Microservice'] },
  { term: 'Kafka' },
  { term: 'Linux' },
  { term: 'Git' },
  { term: 'System Design', synonyms: ['Architecture', 'Scalability'] },
  { term: 'Playwright', synonyms: ['Cypress', 'Jest', 'Testing'] },
  { term: 'AI', synonyms: ['LLM', 'Groq', 'OpenAI', 'Gemini', 'Machine Learning'] },
];

const WEAK_VERBS = [
  'worked on',
  'helped with',
  'responsible for',
  'assisted with',
  'assisted in',
  'handled',
  'did',
  'made',
  'participated in',
];

const STRONG_ACTION_VERBS = [
  'built',
  'engineered',
  'architected',
  'designed',
  'implemented',
  'led',
  'optimized',
  'reduced',
  'increased',
  'launched',
  'shipped',
  'automated',
  'scaled',
  'developed',
  'deployed',
  'migrated',
  'improved',
  'created',
];

const FILLER_PHRASES = [
  'hardworking',
  'team player',
  'self-starter',
  'go-getter',
  'detail oriented',
  'passionate about',
  'synergy',
  'fast learner',
];

function escapeRegex(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function buildTermRegex(term: string, global = false): RegExp {
  return new RegExp(
    `(^|[^a-z0-9])${escapeRegex(term.toLowerCase())}([^a-z0-9]|$)`,
    global ? 'gi' : 'i',
  );
}

function containsTerm(haystack: string, term: string): boolean {
  return buildTermRegex(term, false).test(haystack);
}

function findFirstTermIndex(haystack: string, term: string): number {
  const match = buildTermRegex(term, false).exec(haystack);
  if (!match) return -1;
  return match.index + match[1].length;
}

function countOccurrences(haystack: string, term: string): number {
  return (haystack.match(buildTermRegex(term, true)) ?? []).length;
}

export function extractPlainTextFromResume(doc: ResumeDocument): string {
  const { personal, summary, experience, projects, skills, education, certifications } = doc.data;
  const lines: string[] = [
    personal.fullName.toUpperCase() || 'CANDIDATE',
    personal.headline,
    [personal.email, personal.phone, personal.location].filter(Boolean).join(' | '),
    '',
  ];

  if (summary.trim()) {
    lines.push('SUMMARY', summary.trim(), '');
  }
  if (experience.length > 0) {
    lines.push('EXPERIENCE');
    experience.forEach((ex) => {
      lines.push(`${ex.role} — ${ex.company} (${ex.period})`);
      ex.bullets
        .split('\n')
        .map((b) => b.trim())
        .filter(Boolean)
        .forEach((b) => lines.push(`- ${b}`));
    });
    lines.push('');
  }
  if (projects.length > 0) {
    lines.push('PROJECTS');
    projects.forEach((pr) => {
      lines.push(`${pr.name} (${pr.stack})`);
      if (pr.bullets.trim()) lines.push(`- ${pr.bullets.trim()}`);
    });
    lines.push('');
  }
  if (education.length > 0) {
    lines.push('EDUCATION');
    education.forEach((ed) => {
      lines.push(`${ed.school} — ${ed.degree} (${ed.period})${ed.gpa ? ` GPA: ${ed.gpa}` : ''}`);
    });
    lines.push('');
  }
  if (certifications.length > 0) {
    lines.push('CERTIFICATIONS');
    certifications.forEach((cert) => {
      lines.push(`${cert.name} (${cert.issuer}, ${cert.year})`);
    });
    lines.push('');
  }
  lines.push('SKILLS');
  if (skills.languages) lines.push(`Languages: ${skills.languages}`);
  if (skills.frameworks) lines.push(`Frameworks: ${skills.frameworks}`);
  if (skills.tools) lines.push(`Tools: ${skills.tools}`);

  return lines.join('\n').trim();
}

export function cleanLatexToText(rawText: string, fileName: string): string {
  if (!fileName.toLowerCase().endsWith('.tex')) return rawText.trim();
  return rawText
    .replace(/%.*$/gm, '')
    .replace(/\\\\(\[[^\]]*\])?/g, '\n')
    .replace(/\\(documentclass|usepackage|geometry|definecolor|titleformat|pagestyle|hypersetup|setlength|renewcommand)\b[^}]*(\{[^}]*\})*/g, '')
    .replace(/\\begin\{(document|itemize|enumerate|center|flushleft|flushright|minipage|paracol)\}(\[[^\]]*\])?(\{[^}]*\})?/g, '')
    .replace(/\\end\{(document|itemize|enumerate|center|flushleft|flushright|minipage|paracol)\}/g, '')
    .replace(/\\item\b/g, '- ')
    .replace(/\\(textbf|textit|underline|scshape|section\*?|cvsection|rSection)\{([^}]*)\}/g, '$2')
    .replace(/\\[a-zA-Z]+\*?(\{([^}]*)\})?/g, '$2 ')
    .replace(/[{}]/g, '')
    .replace(/[ \t]+\n/g, '\n')
    .replace(/\n{3,}/g, '\n\n')
    .trim();
}

export function detectTargetRoleFromJd(jobDescription: string): string {
  const firstLine = jobDescription
    .split(/\r?\n/)
    .map((l) => l.trim())
    .find((l) => l.length > 3);
  return firstLine ? firstLine.slice(0, 68) : 'Target Role';
}

export function hashString(value: string): string {
  return crypto.createHash('sha256').update(value).digest('hex');
}

export async function runAtsAnalysisEngine(params: {
  userId?: string;
  doc: ResumeDocument;
  jobDescription: string;
  acceptedIds: string[];
  uploadedResume?: { fileName: string; extractedText: string } | null;
}): Promise<AtsComparisonResult> {
  const { doc, jobDescription, acceptedIds, uploadedResume, userId } = params;
  const hasUploadedText = Boolean(uploadedResume && uploadedResume.extractedText.trim().length > 25);
  const uploadedCleanText =
    uploadedResume && hasUploadedText
      ? cleanLatexToText(uploadedResume.extractedText, uploadedResume.fileName)
      : '';

  const plainTextPreview = hasUploadedText
    ? uploadedCleanText
    : extractPlainTextFromResume(doc);

  const jdLower = jobDescription.toLowerCase();
  const narrativeCorpus = hasUploadedText
    ? uploadedCleanText.toLowerCase()
    : [
        doc.data.summary,
        ...doc.data.experience.map((e) => `${e.role} ${e.company} ${e.bullets}`),
        ...doc.data.projects.map((p) => `${p.name} ${p.stack} ${p.bullets}`),
      ]
        .join(' ')
        .toLowerCase();

  // Fix boundary concatenation bug by joining with comma instead of space
  const skillsJoinedWithComma = [
    doc.data.skills.languages,
    doc.data.skills.frameworks,
    doc.data.skills.tools,
  ]
    .filter(Boolean)
    .join(',');
  const skillsCorpus = hasUploadedText
    ? uploadedCleanText.toLowerCase()
    : skillsJoinedWithComma.toLowerCase();
  const fullCorpus = `${narrativeCorpus} ${skillsCorpus}`;

  const matchedKeywords: string[] = [];
  const missingKeywords: string[] = [];
  const partialKeywords: string[] = [];
  const keywordDetails: AtsKeywordDetail[] = [];

  const niceToHavePos = (() => {
    const idx = jdLower.search(/\b(nice to have|preferred|bonus|plus)\b/);
    return idx >= 0 ? idx : jdLower.length;
  })();

  for (const entry of KNOWN_KEYWORDS) {
    if (!containsTerm(jdLower, entry.term)) continue;
    const freq = Math.max(1, countOccurrences(jdLower, entry.term));
    const firstIdx = findFirstTermIndex(jdLower, entry.term);
    const inRequiredBlock = firstIdx >= 0 && firstIdx < niceToHavePos;
    const importance: 'must-have' | 'nice-to-have' =
      inRequiredBlock || freq >= 2 ? 'must-have' : 'nice-to-have';

    if (containsTerm(fullCorpus, entry.term)) {
      matchedKeywords.push(entry.term);
      keywordDetails.push({
        term: entry.term,
        status: 'matched',
        importance,
        jdFrequency: freq,
        matchedIn: containsTerm(narrativeCorpus, entry.term)
          ? 'Experience / Projects & Skills'
          : 'Skills section',
      });
    } else if (entry.synonyms?.some((syn) => containsTerm(fullCorpus, syn))) {
      const matchedSyn = entry.synonyms.find((syn) => containsTerm(fullCorpus, syn))!;
      partialKeywords.push(`${entry.term} (found: ${matchedSyn})`);
      keywordDetails.push({
        term: entry.term,
        status: 'partial',
        importance,
        jdFrequency: freq,
        matchedIn: `Synonym "${matchedSyn}"`,
        note: `Add exact term "${entry.term}" for strict ATS string matchers.`,
      });
    } else {
      missingKeywords.push(entry.term);
      keywordDetails.push({
        term: entry.term,
        status: 'missing',
        importance,
        jdFrequency: freq,
        note:
          importance === 'must-have'
            ? 'Core requirement in JD — add only if backed by genuine project/work proof.'
            : 'Preferred qualification — boosts shortlist strength when truthfully demonstrated.',
      });
    }
  }

  const skillsList = hasUploadedText
    ? []
    : skillsJoinedWithComma
        .split(/[,;\n/|]+/)
        .map((s) => s.trim().toLowerCase())
        .filter(Boolean);

  const listedNotProven: string[] = [];
  for (const rawSkill of skillsList) {
    if (rawSkill.length < 2) continue;
    const canon = KNOWN_KEYWORDS.find((k) => k.term.toLowerCase() === rawSkill);
    if (canon && !containsTerm(narrativeCorpus, rawSkill) && !listedNotProven.includes(canon.term)) {
      listedNotProven.push(canon.term);
      keywordDetails.push({
        term: canon.term,
        status: 'unproven',
        importance: containsTerm(jdLower, canon.term) ? 'must-have' : 'nice-to-have',
        jdFrequency: containsTerm(jdLower, canon.term) ? countOccurrences(jdLower, canon.term) : 0,
        matchedIn: 'Skills list only',
        note: 'Listed in Skills without supporting bullet in Experience or Projects.',
      });
    }
  }

  const allBullets = hasUploadedText
    ? uploadedCleanText
        .split(/\r?\n/)
        .map((l) => l.trim())
        .filter((l) => l.startsWith('-') || l.startsWith('•'))
        .map((l) => l.replace(/^[-•]\s*/, ''))
    : [
        ...doc.data.experience.flatMap((e) => e.bullets.split('\n')),
        ...doc.data.projects.flatMap((p) => p.bullets.split('\n')),
      ]
        .map((b) => b.trim())
        .filter(Boolean);

  const bulletCount = allBullets.length;
  const quantifiedBullets = allBullets.filter((b) => /\d+(%|x|k|ms|s|\+|\/)?/i.test(b)).length;
  const strongVerbBullets = allBullets.filter((b) => {
    const firstWord = b.toLowerCase().split(/\s+/)[0]?.replace(/[^a-z]/g, '') ?? '';
    return STRONG_ACTION_VERBS.includes(firstWord);
  }).length;

  const quantifiedBulletPct = bulletCount > 0 ? Math.round((quantifiedBullets / bulletCount) * 100) : 0;
  const strongVerbPct = bulletCount > 0 ? Math.round((strongVerbBullets / bulletCount) * 100) : 0;
  const weakVerbsFound = WEAK_VERBS.filter((wv) => fullCorpus.includes(wv));
  const fillerPhrasesFound = FILLER_PHRASES.filter((fp) => fullCorpus.includes(fp));
  const totalWords = plainTextPreview.split(/\s+/).filter(Boolean).length;
  const avgBulletWords =
    bulletCount > 0
      ? Math.round(allBullets.reduce((acc, b) => acc + b.split(/\s+/).filter(Boolean).length, 0) / bulletCount)
      : 0;

  const readability: AtsReadabilityMetrics = {
    wordCount: totalWords,
    idealWordRange: '420–750 words',
    bulletCount,
    quantifiedBulletPct,
    strongVerbPct,
    weakVerbsFound,
    fillerPhrasesFound,
    avgBulletWords,
    estimatedReadSeconds: Math.max(12, Math.round(totalWords / 4.2)),
  };

  const mistakes: AtsMistakeItem[] = [];
  if (missingKeywords.length > 0) {
    const criticalMissing = keywordDetails
      .filter((k) => k.status === 'missing' && k.importance === 'must-have')
      .map((k) => k.term);
    const targetTerms = criticalMissing.length > 0 ? criticalMissing : missingKeywords;
    mistakes.push({
      id: 'missing-jd-keywords',
      severity: criticalMissing.length >= 2 || missingKeywords.length >= 3 ? 'critical' : 'warning',
      category: 'Keywords & Role Alignment',
      section: 'Skills & Experience',
      title: `Missing ${targetTerms.length} JD keyword${targetTerms.length > 1 ? 's' : ''}: ${targetTerms.slice(0, 4).join(', ')}`,
      description: `The pasted job description requests ${targetTerms.slice(0, 4).join(', ')}, which do not appear in your scanned resume.`,
      whyItMatters: 'ATS rankers filter candidates based on required technical keyword overlap.',
      howToFix: 'Include technologies you genuinely used inside Skills and at least one Experience/Project bullet.',
      impactEstimate: criticalMissing.length >= 2 ? '-12 pts' : '-6 pts',
    });
  }

  if (listedNotProven.length > 0) {
    mistakes.push({
      id: 'unproven-listed-skills',
      severity: 'warning',
      category: 'Keywords & Role Alignment',
      section: 'Skills -> Experience',
      title: `${listedNotProven.join(', ')} listed in Skills without proof`,
      description: `Skills like ${listedNotProven.slice(0, 3).join(', ')} appear only in Skills without supporting project or work bullets.`,
      whyItMatters: 'Contextual skill usage inside Experience/Projects carries 2x–3x higher ATS relevance weight.',
      howToFix: `Describe how you applied ${listedNotProven[0]} inside an Experience or Project bullet.`,
      impactEstimate: '-5 pts',
    });
  }

  if (quantifiedBulletPct < 60 && bulletCount > 0) {
    mistakes.push({
      id: 'low-quantified-metrics',
      severity: quantifiedBulletPct < 30 ? 'critical' : 'warning',
      category: 'Impact & Metrics',
      section: 'Experience & Projects',
      title: `Only ${quantifiedBulletPct}% of bullets contain measurable numbers`,
      description: `${bulletCount - quantifiedBullets} of your ${bulletCount} bullets lack concrete metrics (%, ms, scale, revenue, or count).`,
      whyItMatters: 'Recruiters scan resumes in seconds anchoring on measurable engineering outcomes.',
      howToFix: 'Rewrite passive bullets using Action + System Scope + Quantified Metric.',
      impactEstimate: '-8 pts',
    });
  }

  if (weakVerbsFound.length > 0) {
    mistakes.push({
      id: 'weak-verbs-detected',
      severity: 'warning',
      category: 'Writing Quality',
      section: 'Experience / Summary',
      title: `Passive phrasing found: "${weakVerbsFound.join('", "')}"`,
      description: 'Weak phrasing dilutes ownership compared to direct engineering action verbs.',
      whyItMatters: 'Strong ownership verbs correlate with higher technical screen conversion.',
      howToFix: 'Replace weak starters with direct verbs like Engineered, Architected, or Optimized.',
      impactEstimate: '-4 pts',
    });
  }

  if (fillerPhrasesFound.length > 0) {
    mistakes.push({
      id: 'filler-buzzwords',
      severity: 'info',
      category: 'Writing Quality',
      section: 'Summary',
      title: `Generic buzzwords detected (${fillerPhrasesFound.join(', ')})`,
      description: 'Subjective adjectives add negligible signal in automated ATS screening.',
      whyItMatters: 'Space is stronger when used for architecture tools and production outcomes.',
      howToFix: 'Replace subjective labels with verifiable stack & delivery scope.',
      impactEstimate: '-2 pts',
    });
  }

  if (!hasUploadedText) {
    const missingContactFields = [
      !doc.data.personal.email.includes('@') ? 'Email' : null,
      doc.data.personal.phone.trim().length < 7 ? 'Phone' : null,
      doc.data.links.length === 0 ? 'GitHub/LinkedIn link' : null,
    ].filter(Boolean);
    if (missingContactFields.length > 0) {
      mistakes.push({
        id: 'missing-contact-links',
        severity: 'critical',
        category: 'ATS Parsing & Structure',
        section: 'Header & Contact',
        title: `Missing contact or profile fields: ${missingContactFields.join(', ')}`,
        description: 'Recruiters expect clickable GitHub/LinkedIn/Portfolio links alongside email and phone.',
        whyItMatters: 'Hiring managers check links quickly to verify code quality.',
        howToFix: 'Add verified email, phone, and GitHub/LinkedIn URL in the header.',
        impactEstimate: '-6 pts',
      });
    }
    if (doc.data.summary.trim().length < 35) {
      mistakes.push({
        id: 'short-or-missing-summary',
        severity: 'info',
        category: 'ATS Parsing & Structure',
        section: 'Professional Summary',
        title: 'Professional Summary is brief or missing',
        description: 'A 2-line targeted summary helps human + automated screening immediately.',
        whyItMatters: 'Positions your core stack and seniority at the top of page 1.',
        howToFix: 'Add 2 concise sentences naming experience focus + primary tools aligned to the JD.',
        impactEstimate: '-3 pts',
      });
    }
  }

  const jdMatchedDetails = keywordDetails.filter((k) => k.status === 'matched');
  const jdPartialDetails = keywordDetails.filter((k) => k.status === 'partial');
  const jdAllRelevant = keywordDetails.filter(
    (k) => k.status === 'matched' || k.status === 'partial' || k.status === 'missing',
  );
  const weightOf = (imp: 'must-have' | 'nice-to-have') => (imp === 'must-have' ? 2 : 1);
  const totalWeighted = Math.max(1, jdAllRelevant.reduce((acc, k) => acc + weightOf(k.importance), 0));
  const earnedWeighted =
    jdMatchedDetails.reduce((acc, k) => acc + weightOf(k.importance), 0) +
    jdPartialDetails.reduce((acc, k) => acc + weightOf(k.importance) * 0.5, 0);
  const unprovenPenalty = Math.min(8, listedNotProven.length * 3);
  const rawSkillsScore = Math.max(
    15,
    Math.min(100, Math.round((earnedWeighted / totalWeighted) * 100 - unprovenPenalty)),
  );

  const mustHaveDetails = jdAllRelevant.filter((k) => k.importance === 'must-have');
  const niceToHaveDetails = jdAllRelevant.filter((k) => k.importance === 'nice-to-have');
  const missingMustHave = mustHaveDetails.filter((k) => k.status === 'missing').map((k) => k.term);
  const missingNiceToHave = niceToHaveDetails.filter((k) => k.status === 'missing').map((k) => k.term);

  const skillGapSummary: AtsSkillGapSummary = {
    mustHaveMatched: mustHaveDetails.filter((k) => k.status === 'matched').length,
    mustHaveTotal: mustHaveDetails.length,
    niceToHaveMatched: niceToHaveDetails.filter((k) => k.status === 'matched').length,
    niceToHaveTotal: niceToHaveDetails.length,
    unprovenCount: listedNotProven.length,
    coveragePct: Math.round((earnedWeighted / totalWeighted) * 100),
    priorityGaps: Array.from(new Set([...missingMustHave, ...listedNotProven, ...missingNiceToHave])).slice(0, 6),
    estimatedGainPts: Math.min(
      26,
      missingMustHave.length * 4 + listedNotProven.length * 3 + missingNiceToHave.length * 2,
    ),
  };

  const expScore = Math.min(
    100,
    Math.max(38, Math.round(46 + quantifiedBulletPct * 0.3 + strongVerbPct * 0.24)),
  );
  const projScore = hasUploadedText ? 76 : doc.data.projects.length >= 2 ? 84 : doc.data.projects.length === 1 ? 70 : 45;
  const eduScore = hasUploadedText
    ? /b\.?tech|b\.?e|computer science|university|college|bachelor|master|gpa/i.test(plainTextPreview)
      ? 95
      : 70
    : doc.data.education.length > 0
      ? 98
      : 45;
  const formatScore = hasUploadedText
    ? totalWords >= 220
      ? 90
      : 72
    : doc.data.personal.email && doc.data.personal.phone
      ? 94
      : 70;

  const bonus = acceptedIds.length * 2;
  const baseOverall = Math.min(
    99,
    Math.round(rawSkillsScore * 0.35 + expScore * 0.25 + projScore * 0.2 + eduScore * 0.1 + formatScore * 0.1),
  );
  const overallScore = Math.min(99, Math.max(20, baseOverall + bonus));
  const skillsScore = Math.min(100, rawSkillsScore + bonus);

  const categories: AtsCategoryScore[] = [
    {
      id: 'skills',
      label: 'Skills & Keywords',
      score: skillsScore,
      weightPct: 35,
      summary: `${matchedKeywords.length} exact matches, ${missingKeywords.length} missing`,
    },
    {
      id: 'experience',
      label: 'Experience & Impact',
      score: expScore,
      weightPct: 25,
      summary: `${quantifiedBulletPct}% quantified bullets • ${strongVerbPct}% strong verbs`,
    },
    {
      id: 'projects',
      label: 'Projects & Proof',
      score: projScore,
      weightPct: 20,
      summary: hasUploadedText ? 'Evaluated from project bullets' : `${doc.data.projects.length} projects evaluated`,
    },
    {
      id: 'education',
      label: 'Education & Degree',
      score: eduScore,
      weightPct: 10,
      summary: eduScore >= 90 ? 'Degree requirement aligned cleanly' : 'Verify degree visibility',
    },
    {
      id: 'formatting',
      label: 'Formatting & Readability',
      score: formatScore,
      weightPct: 10,
      summary: `${totalWords} words • ~${readability.estimatedReadSeconds}s skim`,
    },
  ];

  const fallbackSuggestions: AtsSuggestion[] = [];
  for (const unprovenSkill of listedNotProven.slice(0, 1)) {
    const firstBullet = doc.data.experience[0]?.bullets.split('\n').map((b) => b.trim()).find(Boolean);
    fallbackSuggestions.push({
      id: `prove-${unprovenSkill.toLowerCase().replace(/[^a-z0-9]/g, '-')}`,
      categoryLabel: 'Prove Unbacked Skill',
      impactLabel: `High Impact (+5%) • Prove ${unprovenSkill} in Experience`,
      impactLevel: 'high',
      deltaPoints: 5,
      targetSection: 'experience',
      rationale: `${unprovenSkill} appears in your Skills list without context inside Experience or Projects.`,
      beforeText: firstBullet || 'Describe how you applied this technology in production.',
      afterText: firstBullet
        ? `${firstBullet.replace(/\.+$/, '')} leveraging ${unprovenSkill}.`
        : `Engineered production workflows utilizing ${unprovenSkill} to improve service reliability.`,
      highlightTerm: unprovenSkill,
      confirmationLabel: `I confirm I used ${unprovenSkill} in this role`,
    });
  }

  for (const kw of missingKeywords.slice(0, 3)) {
    const sugId = `add-missing-${kw.toLowerCase().replace(/[^a-z0-9]/g, '-')}`;
    fallbackSuggestions.push({
      id: sugId,
      categoryLabel: 'JD Alignment Gap',
      impactLabel: `Medium Impact (+3%) • Add ${kw} if applicable`,
      impactLevel: 'medium',
      deltaPoints: 3,
      targetSection: 'skills',
      rationale: `"${kw}" appears in the target job description and is absent from your resume.`,
      beforeText: doc.data.skills.tools || 'Current Skills stack',
      afterText: `${doc.data.skills.tools ? `${doc.data.skills.tools}, ` : ''}${kw}`,
      highlightTerm: kw,
      confirmationLabel: `I confirm I have genuine hands-on experience with ${kw}`,
    });
  }

  const sectionAudits: AtsSectionAudit[] = [
    {
      id: 'header',
      sectionName: 'Header & Contact',
      status: !hasUploadedText && doc.data.personal.email && doc.data.personal.phone ? 'strong' : 'needs-tuning',
      score: !hasUploadedText && doc.data.personal.email && doc.data.personal.phone ? 18 : 14,
      maxScore: 20,
      passedChecks: ['Top-of-page name and email parse cleanly'],
      failedChecks: !hasUploadedText && doc.data.links.length === 0 ? ['Add GitHub or LinkedIn URL'] : [],
      aiNote: 'Keep header links text-based without embedded icons so ATS extractors preserve URLs.',
    },
    {
      id: 'experience',
      sectionName: 'Work Experience',
      status: expScore >= 78 ? 'strong' : 'needs-tuning',
      score: Math.round((expScore / 100) * 25),
      maxScore: 25,
      passedChecks: [`${strongVerbPct}% of bullets open with strong action verbs`],
      failedChecks: [
        ...(quantifiedBulletPct < 60 ? [`Add measurable metrics to ${100 - quantifiedBulletPct}% of bullets`] : []),
        ...(weakVerbsFound.length > 0 ? [`Replace weak phrase: "${weakVerbsFound[0]}"`] : []),
      ],
      aiNote: 'Lead bullets with action verbs and quantify latency, scale, or user impact.',
    },
    {
      id: 'skills',
      sectionName: 'Skills & Tech Stack',
      status: skillsScore >= 75 ? 'strong' : 'needs-tuning',
      score: Math.round((skillsScore / 100) * 25),
      maxScore: 25,
      passedChecks: [`${matchedKeywords.length} exact JD keyword matches found`],
      failedChecks: [
        ...(missingKeywords.length > 0 ? [`Missing JD skills: ${missingKeywords.slice(0, 4).join(', ')}`] : []),
        ...(listedNotProven.length > 0 ? [`Unproven skills: ${listedNotProven.join(', ')}`] : []),
      ],
      aiNote: 'Group Languages, Frameworks, and Tools cleanly for exact token indexing.',
    },
    {
      id: 'projects',
      sectionName: 'Projects',
      status: projScore >= 80 ? 'strong' : 'needs-tuning',
      score: Math.round((projScore / 100) * 15),
      maxScore: 15,
      passedChecks: doc.data.projects.length > 0 ? ['Projects include stack details'] : [],
      failedChecks:
        !hasUploadedText && doc.data.projects.some((p) => !p.link.trim())
          ? ['Attach repository or demo URLs to projects']
          : [],
      aiNote: 'Projects substantiate tools not yet covered in full-time roles.',
    },
    {
      id: 'education',
      sectionName: 'Education & Certs',
      status: eduScore >= 85 ? 'strong' : 'needs-tuning',
      score: Math.round((eduScore / 100) * 15),
      maxScore: 15,
      passedChecks: ['Degree & academic timeline present'],
      failedChecks: [],
      aiNote: 'Keep degree title and graduation year cleanly formatted.',
    },
  ];

  const targetRole = detectTargetRoleFromJd(jobDescription);
  const verdict: AtsComparisonResult['benchmark']['verdict'] =
    overallScore >= 80 ? 'strong' : overallScore >= 62 ? 'moderate' : 'needs-work';

  const fallbackSummary =
    verdict === 'strong'
      ? `Your resume aligns strongly with ${targetRole} (${matchedKeywords.length} exact skill matches and ${quantifiedBulletPct}% quantified bullets).`
      : `Your resume shares ${matchedKeywords.length} matched skills with ${targetRole}, while ${missingKeywords.length} missing keywords and ${mistakes.length} audit findings limit automated ranking.`;

  const fallbackStrengths = [
    ...(matchedKeywords.length > 0 ? [`Matched ${matchedKeywords.slice(0, 3).join(', ')}`] : []),
    ...(quantifiedBulletPct >= 50 ? [`${quantifiedBulletPct}% bullets backed by metrics`] : []),
    ...(formatScore >= 85 ? ['Clean machine-readable structure'] : []),
  ];

  const fallbackPriorityActions = [
    ...(mistakes[0] ? [mistakes[0].title] : []),
    ...(fallbackSuggestions[0] ? [fallbackSuggestions[0].impactLabel] : []),
    ...(missingKeywords[0] ? [`Address gap: ${missingKeywords.slice(0, 2).join(', ')}`] : []),
  ];

  const aiResult = await aiService.enrichAtsAnalysis({
    userId,
    targetRole,
    overallScore,
    matchedKeywords,
    missingKeywords,
    listedNotProven,
    plainTextPreview,
    jobDescription,
    resumeData: {
      headline: doc.data.personal.headline,
      summary: doc.data.summary,
      experience: doc.data.experience,
      projects: doc.data.projects,
      skills: doc.data.skills,
    },
    fallbackSummary,
    fallbackSuggestions,
    fallbackStrengths,
    fallbackPriorityActions,
  });
  const aiExecutiveSummary = aiResult.executiveSummary;
  const suggestions = aiResult.suggestions;
  const groqEnriched = aiResult.enriched;

  const benchmark: AtsBenchmarkSummary = {
    verdict,
    verdictLabel:
      verdict === 'strong'
        ? 'Strong ATS Match'
        : verdict === 'moderate'
          ? 'Moderate Match — Tune Gaps'
          : 'Low Match — Needs Revisions',
    passLikelihoodLabel:
      verdict === 'strong'
        ? 'High Shortlist Probability'
        : verdict === 'moderate'
          ? 'Borderline Filter Pass'
          : 'High Auto-Reject Risk',
    detectedTargetRole: targetRole,
    aiExecutiveSummary,
    topStrengths: aiResult.topStrengths,
    priorityActions: aiResult.priorityActions,
  };

  const latexJoined = (doc.files ?? []).map((f) => f.content).join('\n');
  const rawScanSource = hasUploadedText ? uploadedResume!.extractedText : latexJoined;
  const hasMultiColumnDirectives =
    /\\begin\{(?:multicols|paracol|minipage|tabularx?)\}/i.test(rawScanSource);
  const estimatedLines = Math.max(
    18,
    Math.round(totalWords / 11) + bulletCount * 2 + doc.data.experience.length * 2,
  );
  const maxOnePageLines = 52;
  const overflowLinesOnLastPage = Math.max(0, estimatedLines - maxOnePageLines);
  const estimatedPages = overflowLinesOnLastPage === 0 ? 1 : Math.ceil(estimatedLines / maxOnePageLines);
  const readingOrderRisk: AtsPdfAuditReport['readingOrderRisk'] = hasMultiColumnDirectives
    ? 'high'
    : overflowLinesOnLastPage > 0 && overflowLinesOnLastPage <= 6
      ? 'moderate'
      : 'safe';

  const pdfAudit: AtsPdfAuditReport = {
    estimatedPages,
    overflowLinesOnLastPage,
    readingOrderRisk,
    readingOrderNote: hasMultiColumnDirectives
      ? 'Multi-column or tabular layout detected — older ATS PDF parsers may interleave columns.'
      : overflowLinesOnLastPage > 0 && overflowLinesOnLastPage <= 6
        ? `Fits ~1 page except for ~${overflowLinesOnLastPage} trailing lines spilling onto Page ${estimatedPages}.`
        : estimatedPages === 1
          ? 'Single-column linear flow fits cleanly inside 1 A4 page.'
          : `${estimatedPages}-page linear reading flow parses sequentially.`,
    recommendedFix: hasMultiColumnDirectives
      ? 'Switch multi-column minipage/tabular blocks to linear single-column flow.'
      : overflowLinesOnLastPage > 0 && overflowLinesOnLastPage <= 6
        ? 'Tighten 1–2 bullets or adjust \\geometry{margin=0.55in} for a clean 1-page fit.'
        : undefined,
  };

  const parsedEntities: AtsParsedEntities = hasUploadedText
    ? {
        candidateName: uploadedCleanText.split(/\r?\n/)[0]?.slice(0, 48) || uploadedResume?.fileName || 'Candidate',
        email: uploadedCleanText.match(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i)?.[0] ?? 'Not detected',
        phone: uploadedCleanText.match(/\+?\d[\d\s()-]{7,15}\d/)?.[0] ?? 'Not detected',
        location: 'Extracted from uploaded document',
        links: Array.from(new Set(uploadedCleanText.match(/https?:\/\/[^\s)]+/gi) ?? [])).slice(0, 4),
        detectedTitle: detectTargetRoleFromJd(uploadedCleanText),
        detectedSections: ['Experience', 'Skills', 'Education'].filter((sec) =>
          uploadedCleanText.toLowerCase().includes(sec.toLowerCase()),
        ),
        extractedSkills: KNOWN_KEYWORDS.filter((k) => containsTerm(fullCorpus, k.term))
          .map((k) => k.term)
          .slice(0, 14),
        experienceCount: Math.max(1, (uploadedCleanText.match(/20\d{2}/g) ?? []).length),
      }
    : {
        candidateName: doc.data.personal.fullName || 'Candidate',
        email: doc.data.personal.email || 'Missing email',
        phone: doc.data.personal.phone || 'Missing phone',
        location: doc.data.personal.location || 'Unspecified',
        links: doc.data.links.map((l) => l.url).filter(Boolean),
        detectedTitle: doc.data.personal.headline || 'Software Engineer',
        detectedSections: doc.sectionOrder.map((s) => s.replace(/^custom:/, '')),
        extractedSkills: skillsJoinedWithComma
          .split(/[,;\n/|]+/)
          .map((s) => s.trim())
          .filter(Boolean),
        experienceCount: doc.data.experience.length,
      };

  return {
    overallScore,
    benchmark,
    categories,
    mistakes,
    keywordDetails,
    matchedKeywords,
    missingKeywords,
    partialKeywords,
    listedNotProven,
    skillGapSummary,
    pdfAudit,
    parseWarnings:
      jobDescription.trim().length < 80
        ? ['Short Job Description (< 80 chars). Paste full requirements for complete analysis.']
        : [],
    sectionAudits,
    readability,
    parsedEntities,
    suggestions,
    plainTextPreview,
    analyzedAt: new Date().toISOString(),
    engineMeta: {
      mode: 'ai-backend',
      label: groqEnriched
        ? `Groq AI ATS Analyzer${aiResult.model ? ` (${aiResult.model})` : ''}`
        : 'Backend ATS Analyzer (POST /api/ats/analyze)',
      endpointContract: 'POST /api/ats/analyze',
    },
  };
}
