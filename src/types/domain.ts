export type GroqModelId =
  | 'qwen/qwen3.8-27b'
  | 'openai/gpt-oss-20b'
  | 'openai/gpt-oss-120b'
  | (string & {});

export type AuthProviderType = 'email' | 'google';
export type UserRole = 'user' | 'admin';

export interface UserProfileDetails {
  headline?: string;
  phone?: string;
  location?: string;
  bio?: string;
  linkedinUrl?: string;
  githubUrl?: string;
  websiteUrl?: string;
}

export interface AuthUser {
  id: string;
  name: string;
  email: string;
  avatarUrl?: string;
  provider: AuthProviderType;
  role?: UserRole;
  profile?: UserProfileDetails;
  preferences?: {
    theme?: 'light' | 'dark';
    emailNotifications?: boolean;
    aiLanguage?: string;
    aiVoiceCountry?: string;
    aiVoiceGender?: 'female' | 'male';
  };
}

export interface ProjectFile {
  path: string;
  content: string;
}

export type BuiltinSectionId =
  | 'personal'
  | 'links'
  | 'summary'
  | 'education'
  | 'experience'
  | 'projects'
  | 'skills'
  | 'certifications'
  | 'achievements';

export type SectionId = BuiltinSectionId | `custom:${string}`;
export type DocumentKind =
  | 'resume'
  | 'cover-letter'
  | 'research-paper'
  | 'book'
  | 'academic'
  | 'presentation'
  | 'certificate'
  | 'document'
  | (string & {});

export const MAIN_ENTRY_FILE = 'main.tex';
export const RESUME_ENTRY_FILE = 'resume.tex';
export const COVER_LETTER_ENTRY_FILE = 'cover-letter.tex';
export const RESEARCH_PAPER_ENTRY_FILE = 'research-paper.tex';
export const BOOK_ENTRY_FILE = 'book.tex';
export const ACADEMIC_ENTRY_FILE = 'academic-doc.tex';
export const PRESENTATION_ENTRY_FILE = 'presentation.tex';
export const CERTIFICATE_ENTRY_FILE = 'certificate.tex';

export const ENTRY_FILE_TO_DOCUMENT_TYPE: Record<string, string> = {
  'main.tex': 'main',
  'resume.tex': 'resume',
  'cover-letter.tex': 'cover-letter',
  'research-paper.tex': 'research-paper',
  'book.tex': 'book',
  'academic-doc.tex': 'academic',
  'presentation.tex': 'presentation',
  'certificate.tex': 'certificate',
};

export function getEntryFileBasename(entryFile?: string | null): string {
  const normalized = (entryFile ?? '').trim().replace(/\\/g, '/').replace(/^\/+|\/+$/g, '');
  const base = normalized.split('/').pop()?.toLowerCase() ?? '';
  return base || MAIN_ENTRY_FILE;
}

/**
 * Identifies document kind from its main/entry filename (`resume.tex`,
 * `cover-letter.tex`, `research-paper.tex`, `book.tex`, `academic-doc.tex`,
 * `presentation.tex`, or custom stems).
 */
export function resolveDocumentKindFromEntryFile(entryFile?: string | null): DocumentKind {
  const base = getEntryFileBasename(entryFile);
  if (ENTRY_FILE_TO_DOCUMENT_TYPE[base]) {
    return ENTRY_FILE_TO_DOCUMENT_TYPE[base];
  }
  if (/cover[-_ ]?letter|coverletter|^(?:cover|letter)\.tex$/i.test(base)) {
    return 'cover-letter';
  }
  if (/research[-_ ]?paper|journal|preprint|^(?:paper)\.tex$/i.test(base)) {
    return 'research-paper';
  }
  if (/^(?:book|monograph|novel|handbook)\.tex$|book[-_ ]/i.test(base)) {
    return 'book';
  }
  if (/academic|thesis|dissertation|syllabus|lab[-_ ]?report|assignment/i.test(base)) {
    return 'academic';
  }
  if (/presentation|slides?|deck|keynote|beamer/i.test(base)) {
    return 'presentation';
  }
  if (/(?:^|[-_ ])(?:resume|cv)(?:[-_ .]|$)/i.test(base)) {
    return 'resume';
  }
  if (/certificate/i.test(base)) {
    return 'certificate';
  }
  const stem = base.replace(/\.(tex|cls|sty|bib)$/i, '').trim();
  return stem || 'resume';
}

const KNOWN_DOCUMENT_KINDS = new Set<string>([
  'resume',
  'cover-letter',
  'research-paper',
  'book',
  'academic',
  'presentation',
  'certificate',
  'document',
]);

function inferTemplateKindFromHints(options: {
  id?: string | null;
  category?: string | null;
  entryFile?: string | null;
  texSource?: string | null;
  files?: ProjectFile[] | null;
}): DocumentKind | null {
  const id = (options.id ?? '').trim().toLowerCase();
  const category = (options.category ?? '').trim().toLowerCase();

  if (id.startsWith('ct-') || /\bcertificates?\b/i.test(category)) return 'certificate';
  if (
    id.startsWith('pr-') ||
    /\b(?:presentations?|slides?|slide\s*decks?|beamer|keynotes?)\b/i.test(category)
  ) {
    return 'presentation';
  }
  if (
    id.startsWith('ac-') ||
    /\b(?:academic(?:\s+documents?)?|dissertations?|theses|thesis|syllab(?:us|i)|lab\s+reports?|exams?)\b/i.test(
      category,
    )
  ) {
    return 'academic';
  }
  if (id.startsWith('bk-') || /\b(?:books?|monographs?|handbooks?|textbooks?|novels?)\b/i.test(category)) {
    return 'book';
  }
  if (
    id.startsWith('rp-') ||
    /\b(?:research[\s_-]*papers?|journals?|preprints?|papers?|ieee|acm|arxiv|neurips|springer|elsevier)\b/i.test(
      category,
    )
  ) {
    return 'research-paper';
  }
  if (id.startsWith('cl-') || /\b(?:cover[\s_-]*letters?)\b/i.test(category)) {
    return 'cover-letter';
  }

  const byFile = resolveDocumentKindFromEntryFile(options.entryFile);
  if (byFile !== 'main' && byFile !== 'resume' && KNOWN_DOCUMENT_KINDS.has(byFile)) {
    return byFile;
  }

  const sampleTex =
    (options.texSource ?? '').trim() ||
    (options.files ?? [])
      .filter((f) => /\.tex$/i.test(f.path ?? ''))
      .map((f) => f.content ?? '')
      .join('\n');

  if (sampleTex) {
    const head = sampleTex.slice(0, 12000);
    if (/\\documentclass(?:\[[^\]]*\])?\{beamer\}|\\begin\{frame\}/i.test(head)) {
      return 'presentation';
    }
    if (/\\documentclass(?:\[[^\]]*\])?\{(?:book|scrbook|memoir)\}|\\frontmatter\b|\\chapter\*?\{/i.test(head)) {
      return 'book';
    }
    if (/landscape[^}]*geometry|geometry[^}]*landscape/i.test(head) && /certificate|certified|hereby|awarded/i.test(head)) {
      return 'certificate';
    }
    if (/\\documentclass(?:\[[^\]]*\])?\{(?:IEEEtran|acmart)\}|\\begin\{IEEEkeywords\}|\\begin\{abstract\}/i.test(head)) {
      return 'research-paper';
    }
    if (/\\documentclass(?:\[[^\]]*\])?\{(?:letter|moderncvletter|scrlttr2)\}|\\begin\{letter\}/i.test(head)) {
      return 'cover-letter';
    }
  }

  return null;
}

/**
 * Resolves the canonical documentKind for a template row or built-in seed item even when
 * every template uses `main.tex` as its universal entry file or when a direct SQL insert
 * leaves `document_kind` at its column default (`resume` or `document`).
 */
export function resolveBuiltInTemplateDocumentKind(options: {
  id?: string | null;
  category?: string | null;
  entryFile?: string | null;
  documentKind?: string | null;
  texSource?: string | null;
  files?: ProjectFile[] | null;
}): DocumentKind {
  const stored = (options.documentKind ?? '').trim().toLowerCase();
  if (KNOWN_DOCUMENT_KINDS.has(stored) && stored !== 'document' && stored !== 'resume') {
    return stored;
  }

  const inferred = inferTemplateKindFromHints(options);
  if (inferred) {
    return inferred;
  }

  if (stored === 'resume') {
    return 'resume';
  }

  const byFile = resolveDocumentKindFromEntryFile(options.entryFile);
  if (KNOWN_DOCUMENT_KINDS.has(byFile) && byFile !== 'document') {
    return byFile === 'main' ? 'resume' : byFile;
  }
  return 'resume';
}

export function inferDocumentKind(options: {
  entryFile?: string | null;
  title?: string | null;
  latexContent?: string | null;
  storedKind?: string | null;
}): DocumentKind {
  const fileKind = resolveDocumentKindFromEntryFile(options.entryFile);
  const stored = (options.storedKind ?? '').trim().toLowerCase();
  const isGenericEntry = fileKind === 'main' || fileKind === 'document';

  if (!isGenericEntry && KNOWN_DOCUMENT_KINDS.has(fileKind)) {
    return fileKind;
  }

  if (KNOWN_DOCUMENT_KINDS.has(stored)) {
    return stored;
  }

  const title = (options.title ?? '').trim();
  if (/cover[-_ ]?letter|coverletter|\bletter\b/i.test(title)) {
    return 'cover-letter';
  }
  if (/\b(?:resume|cv)\b|_[cv]|resume_|_resume/i.test(title)) {
    return 'resume';
  }
  if (/\bcertificate\b/i.test(title)) {
    return 'certificate';
  }

  const content = (options.latexContent ?? '').slice(0, 12000);
  if (
    /\\documentclass(?:\[[^\]]*\])?\{(?:letter|moderncvletter|scrlttr2)\}|\\begin\{letter\}|\\opening\{|\\makelettertitle|\\recipient\{/i.test(
      content,
    ) ||
    (/\b(?:Dear\s+Hiring|To\s+Whom\s+It\s+May\s+Concern|Sincerely,)\b/i.test(content) &&
      !/\\section\*?\{(?:Work\s+)?(?:Experience|Education|Skills|Projects)\}/i.test(content))
  ) {
    return 'cover-letter';
  }
  if (
    /\\section\*?\{(?:Summary|Objective|Experience|Work\s+Experience|Education|Projects|Skills|Technical\s+Skills|Certifications)\}|\\resumeSubheading|\\cventry|\\cvitem|\\makecvtitle/i.test(
      content,
    )
  ) {
    return 'resume';
  }

  return fileKind;
}

export interface ResumeFormValues {
  personal: {
    fullName: string;
    headline: string;
    email: string;
    phone: string;
    location: string;
    photoUrl: string;
  };
  links: Array<{ label: string; url: string }>;
  summary: string;
  education: Array<{ school: string; degree: string; period: string; gpa: string }>;
  experience: Array<{ role: string; company: string; period: string; bullets: string }>;
  projects: Array<{ name: string; stack: string; link: string; bullets: string }>;
  skills: {
    languages: string;
    frameworks: string;
    tools: string;
  };
  certifications: Array<{ name: string; issuer: string; year: string }>;
  achievements: Array<{ title: string; detail: string }>;
  custom: Array<{ id: string; heading: string; items: string }>;
}

export interface ResumeDocument {
  id: string;
  title: string;
  documentKind?: DocumentKind;
  linkedResumeId?: string;
  parentResumeId?: string;
  tailoredForRole?: string;
  template: string;
  entryFile?: string;
  folders?: string[];
  files?: ProjectFile[];
  sectionOrder: SectionId[];
  sectionLabels: Partial<Record<BuiltinSectionId, string>>;
  data: ResumeFormValues;
  updatedAt: string;
}

export interface ServerTemplateItem {
  id: string;
  name: string;
  description?: string;
  category?: string;
  documentKind?: DocumentKind;
  thumbnailUrl?: string;
  texSource?: string;
  files?: ProjectFile[];
  entryFile?: string;
  folders?: string[];
  accentHex?: string;
  secondaryHex?: string;
  supportsPhoto?: boolean;
  isPublished?: boolean;
  updatedAt?: string;
}

export type AtsMistakeSeverity = 'critical' | 'warning' | 'info';
export type AtsVerdict = 'strong' | 'moderate' | 'needs-work';

export interface AtsCategoryScore {
  id: string;
  label: string;
  score: number;
  weightPct: number;
  summary: string;
}

export interface AtsMistakeItem {
  id: string;
  severity: AtsMistakeSeverity;
  category:
    | 'Impact & Metrics'
    | 'Keywords & Role Alignment'
    | 'Writing Quality'
    | 'ATS Parsing & Structure';
  section: string;
  title: string;
  description: string;
  whyItMatters: string;
  howToFix: string;
  impactEstimate: string;
}

export interface AtsKeywordDetail {
  term: string;
  status: 'matched' | 'missing' | 'partial' | 'unproven';
  importance: 'must-have' | 'nice-to-have';
  jdFrequency: number;
  matchedIn?: string;
  note?: string;
}

export interface AtsSectionAudit {
  id: string;
  sectionName: string;
  status: 'strong' | 'needs-tuning' | 'missing';
  score: number;
  maxScore: number;
  passedChecks: string[];
  failedChecks: string[];
  aiNote: string;
}

export interface AtsReadabilityMetrics {
  wordCount: number;
  idealWordRange: string;
  bulletCount: number;
  quantifiedBulletPct: number;
  strongVerbPct: number;
  weakVerbsFound: string[];
  fillerPhrasesFound: string[];
  avgBulletWords: number;
  estimatedReadSeconds: number;
}

export interface AtsParsedEntities {
  candidateName: string;
  email: string;
  phone: string;
  location: string;
  links: string[];
  detectedTitle: string;
  detectedSections: string[];
  extractedSkills: string[];
  experienceCount: number;
}

export interface AtsBenchmarkSummary {
  verdict: AtsVerdict;
  verdictLabel: string;
  passLikelihoodLabel: string;
  detectedTargetRole: string;
  aiExecutiveSummary: string;
  topStrengths: string[];
  priorityActions: string[];
}

export interface AtsSuggestion {
  id: string;
  categoryLabel?: string;
  impactLabel: string;
  impactLevel: 'high' | 'medium';
  deltaPoints: number;
  targetSection: 'summary' | 'experience' | 'projects' | 'skills';
  rationale?: string;
  beforeText: string;
  afterText: string;
  highlightTerm: string;
  confirmationLabel: string;
}

export interface AtsSkillGapSummary {
  mustHaveMatched: number;
  mustHaveTotal: number;
  niceToHaveMatched: number;
  niceToHaveTotal: number;
  unprovenCount: number;
  coveragePct: number;
  priorityGaps: string[];
  estimatedGainPts: number;
}

export interface AtsPdfAuditReport {
  estimatedPages: number;
  overflowLinesOnLastPage: number;
  readingOrderRisk: 'safe' | 'moderate' | 'high';
  readingOrderNote: string;
  recommendedFix?: string;
}

export interface AtsComparisonResult {
  overallScore: number;
  benchmark: AtsBenchmarkSummary;
  categories: AtsCategoryScore[];
  mistakes: AtsMistakeItem[];
  keywordDetails: AtsKeywordDetail[];
  matchedKeywords: string[];
  missingKeywords: string[];
  partialKeywords: string[];
  listedNotProven: string[];
  skillGapSummary?: AtsSkillGapSummary;
  pdfAudit?: AtsPdfAuditReport;
  parseWarnings?: string[];
  sectionAudits: AtsSectionAudit[];
  readability: AtsReadabilityMetrics;
  parsedEntities: AtsParsedEntities;
  suggestions: AtsSuggestion[];
  plainTextPreview: string;
  analyzedAt: string;
  engineMeta: {
    mode: 'local-preview' | 'ai-backend';
    label: string;
    endpointContract: string;
  };
}

export type InterviewDifficulty = 'junior' | 'mid' | 'senior';
export type InterviewChannelMode = 'voice-video' | 'text';
export type InterviewTurnChannel = 'voice' | 'text' | 'system';
export type InterviewSpeaker = 'interviewer' | 'candidate' | 'coach';

export type ProctorViolationType =
  | 'tab-switch'
  | 'window-blur'
  | 'paste-detected'
  | 'excessive-movement'
  | 'face-missing'
  | 'looking-away'
  | 'multiple-faces'
  | 'cheating-shortcut'
  | 'camera-away'
  | 'camera-dark'
  | 'camera-denied';

export interface ProctorEventItem {
  id: string;
  timestamp: string;
  type: ProctorViolationType;
  severity: 'warning' | 'critical';
  message: string;
  deductionPct: number;
}

export interface ParsedInterviewResumeProfile {
  candidateName: string;
  headline: string;
  experienceLevel: string;
  extractedSkills: string[];
  keyProjects: string[];
  experienceHighlights: string[];
  focusAreas: string[];
}

export interface InterviewQuestionItem {
  id: string;
  index: number;
  category: string;
  topic: string;
  prompt: string;
  idealKeyPoints: string[];
  modelAnswer: string;
}

export interface InterviewTranscriptEntry {
  id: string;
  questionId: string;
  speaker: InterviewSpeaker;
  channel: InterviewTurnChannel;
  text: string;
  timestamp: string;
  scoreOutOf10?: number;
  verdictLabel?: string;
  feedbackNote?: string;
}

export interface InterviewSessionSummary {
  id: string;
  resumeTitle: string;
  targetRole: string;
  difficulty: InterviewDifficulty;
  completedAt: string;
  overallScorePct: number;
  integrityScorePct: number;
  answeredCount: number;
  coachedCount: number;
  weakTopics: string[];
  transcript: InterviewTranscriptEntry[];
  proctorEvents: ProctorEventItem[];
}

export interface DailyPracticeDay {
  dateIso: string;
  dayShort: string;
  practiced: boolean;
  actionsCount: number;
  interviewsCount: number;
  resumeUpdatesCount: number;
}

export interface GrowthAnalyticsSnapshot {
  updatedAt: string;
  currentStreakDays: number;
  longestStreakDays: number;
  practicedToday: boolean;
  todayActionsCount: number;
  dailyGoalActions: number;
  totalActiveDays?: number;
  totalActionsCount?: number;
  resumeInitialAvgScore: number;
  resumeCurrentAvgScore: number;
  resumeFixesAppliedCount: number;
  interviewSessionsCount: number;
  interviewInitialScorePct: number;
  interviewCurrentAvgPct: number;
  averageIntegrityPct: number;
  last7Days: DailyPracticeDay[];
  activityHistory?: DailyPracticeDay[];
  recentSessions: InterviewSessionSummary[];
}

export type JobApplicationStatus =
  | 'applied'
  | 'screening'
  | 'assessment'
  | 'interviewing'
  | 'hr'
  | 'offer'
  | 'rejected'
  | 'withdrawn';

export type JobWorkMode = 'remote' | 'hybrid' | 'onsite';

export type JobRoundStatus =
  | 'scheduled'
  | 'cleared'
  | 'pending_result'
  | 'failed'
  | 'cancelled';

export interface JobRoundItem {
  id: string;
  name: string;
  scheduledAt?: string | null;
  meetingUrl?: string | null;
  status: JobRoundStatus;
  notes?: string;
  updatedAt: string;
}

export interface JobApplication {
  id: string;
  userId?: string;
  company: string;
  role: string;
  jobUrl?: string | null;
  location?: string | null;
  workMode?: JobWorkMode | null;
  salary?: string | null;
  resumeId?: string | null;
  resumeTitle?: string | null;
  status: JobApplicationStatus;
  appliedDate: string;
  nextRoundAt?: string | null;
  notes: string;
  rounds: JobRoundItem[];
  createdAt: string;
  updatedAt: string;
}

export interface NextScheduledRoundHighlight {
  jobId: string;
  company: string;
  role: string;
  roundName: string;
  scheduledAt: string;
  meetingUrl?: string | null;
}

export interface JobTrackerSummary {
  totalApplications: number;
  appliedCount: number;
  inProgressCount: number;
  offersCount: number;
  rejectedCount: number;
  scheduledCount: number;
  nextScheduledJob: NextScheduledRoundHighlight | null;
}
