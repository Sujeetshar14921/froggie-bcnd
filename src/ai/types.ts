import type {
  AtsSuggestion,
  InterviewDifficulty,
  InterviewQuestionItem,
  ParsedInterviewResumeProfile,
  ResumeDocument,
} from '../types/domain.js';

/** Identifies an active AI completion backend (extensible for future providers). */
export type AiProviderId = 'groq' | (string & {});

/** Provider-agnostic JSON completion request contract. */
export interface AiJsonRequest {
  userId?: string;
  endpoint: string;
  model?: string;
  systemPrompt: string;
  userPrompt: string;
  temperature?: number;
  maxTokens?: number;
}

/** Provider-agnostic JSON completion response contract. */
export interface AiJsonResponse<T> {
  data: T;
  provider: AiProviderId;
  model: string;
  latencyMs: number;
  tokensUsed: number;
}

/** Pluggable AI provider interface so engines/LLMs can be swapped or extended later. */
export interface AiCompletionProvider {
  readonly id: AiProviderId;
  isConfigured(): boolean;
  getDefaultModel(): string;
  listSupportedModels(): string[];
  completeJson<T>(request: AiJsonRequest): Promise<AiJsonResponse<T>>;
}

export interface AiServiceCapabilities {
  service: string;
  activeProvider: AiProviderId;
  configured: boolean;
  defaultModel: string;
  supportedModels: string[];
  registeredProviders: AiProviderId[];
  rateLimitEnabled: false;
  capabilities: string[];
}

export interface LatexFixInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  filePath: string;
  latexSource: string;
  issueTitle: string;
  issueDescription: string;
  targetLine?: number;
}

export interface LatexFixOutput {
  mode: 'live';
  provider: AiProviderId;
  model: string;
  fixedSource: string;
  summary: string;
  explanation: string;
  latencyMs: number;
}

export interface AtsEnrichInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  targetRole: string;
  overallScore: number;
  matchedKeywords: string[];
  missingKeywords: string[];
  listedNotProven?: string[];
  plainTextPreview: string;
  jobDescription: string;
  resumeData?: {
    headline?: string;
    summary?: string;
    experience?: ResumeDocument['data']['experience'];
    projects?: ResumeDocument['data']['projects'];
    skills?: ResumeDocument['data']['skills'];
  };
  fallbackSummary: string;
  fallbackSuggestions: AtsSuggestion[];
  fallbackStrengths?: string[];
  fallbackPriorityActions?: string[];
}

export interface AtsEnrichOutput {
  executiveSummary: string;
  topStrengths: string[];
  priorityActions: string[];
  suggestions: AtsSuggestion[];
  enriched: boolean;
  model?: string;
}

export interface CoverLetterAiInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  sourceDoc: ResumeDocument;
  jobDescription: string;
  targetRole?: string;
  companyName?: string;
  tone?: 'professional' | 'enthusiastic' | 'concise';
}

export interface CoverLetterAiOutput {
  mode: 'live';
  provider: AiProviderId;
  model: string;
  targetRole: string;
  companyName: string;
  salutation: string;
  paragraphs: string[];
  closing: string;
  plainText: string;
  latexSource: string;
  referralMessage: string;
  latencyMs: number;
}

export interface AtsOptimizeInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  target: 'mistake' | 'suggestion' | 'optimize-all' | 'keyword';
  doc: ResumeDocument;
  latexSource: string;
  jobDescription: string;
  mistake?: Record<string, unknown>;
  suggestion?: Record<string, unknown>;
  targetKeyword?: string;
  targetKeywordStatus?: 'missing' | 'partial' | 'unproven';
  missingKeywords?: string[];
}

export interface AtsOptimizeOutput {
  mode: 'live';
  provider: AiProviderId;
  model: string;
  updatedDoc: ResumeDocument;
  updatedLatexSource: string;
  summary: string;
  estimatedDelta: number;
  latencyMs: number;
}

export interface TailorResumeInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  sourceDoc: ResumeDocument;
  jobDescription: string;
  targetRole?: string;
}

export interface TailorResumeOutput {
  mode: 'live';
  provider: AiProviderId;
  model: string;
  tailoredTitle: string;
  targetRole: string;
  tailoredDoc: ResumeDocument;
  changesSummary: string[];
  estimatedScoreLiftPct: number;
  latencyMs: number;
}

export interface InterviewQuestionsInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  resumeTitle: string;
  resumeCorpus: string;
  targetRole?: string;
  jobDescription?: string;
  difficulty: InterviewDifficulty;
  language?: string;
  languageLabel?: string;
}

export interface InterviewQuestionsOutput {
  resumeProfile: ParsedInterviewResumeProfile;
  openingGreeting: string;
  questions: InterviewQuestionItem[];
}

export interface EvaluateInterviewInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  question: {
    id: string;
    index: number;
    category: string;
    topic: string;
    prompt: string;
    idealKeyPoints: string[];
    modelAnswer: string;
  };
  candidateAnswer: string;
  resumeTitle: string;
  resumeCorpus: string;
  difficulty: InterviewDifficulty;
  wantsTeachOrSkip: boolean;
  language?: string;
  languageLabel?: string;
  conversationHistory?: Array<{ speaker: string; text: string }>;
  nextQuestionPrompt?: string;
}

export interface EvaluateInterviewOutput {
  mode: 'live';
  speaker: 'interviewer' | 'coach';
  taughtByAi: boolean;
  scoreOutOf10: number;
  verdictLabel: string;
  spokenFeedback: string;
  writtenBreakdown: string;
  weakTopic?: string;
  followUpQuestion?: string;
  latencyMs: number;
}
