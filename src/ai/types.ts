import type {
  AtsSuggestion,
  InterviewDifficulty,
  InterviewQuestionItem,
  ParsedInterviewResumeProfile,
  ResumeDocument,
} from '../types/domain.js';

/** Pluggable LLM provider identifiers (extendable with 'openai', 'gemini', 'ollama', etc.). */
export type AiProviderId = 'groq' | (string & {});

export interface AiJsonRequest {
  endpoint: string;
  model?: string;
  systemPrompt: string;
  userPrompt: string;
  temperature?: number;
  maxTokens?: number;
  userId?: string;
}

export interface AiJsonResponse<T> {
  data: T;
  provider: AiProviderId;
  model: string;
  latencyMs: number;
  tokensUsed: number;
}

export interface AiToolCall {
  id: string;
  name: string;
  argumentsJson: string;
}

export interface AiChatMessage {
  role: 'system' | 'user' | 'assistant' | 'tool';
  content: string | null;
  name?: string;
  toolCallId?: string;
  toolCalls?: AiToolCall[];
}

export interface AiToolDefinition {
  name: string;
  description: string;
  parameters: Record<string, unknown>;
}

export interface AiChatWithToolsRequest {
  endpoint: string;
  model?: string;
  userId?: string;
  messages: AiChatMessage[];
  tools?: AiToolDefinition[];
  temperature?: number;
  maxTokens?: number;
  onTextDelta?: (delta: string) => void;
}

export interface AiChatWithToolsResponse {
  content: string;
  toolCalls: AiToolCall[];
  provider: AiProviderId;
  model: string;
  latencyMs: number;
  tokensUsed: number;
}

export interface VoiceTranscriptionInput {
  buffer: Buffer;
  fileName: string;
  mimeType?: string;
  language?: string;
  prompt?: string;
  userId?: string;
}

export interface VoiceTranscriptionResult {
  text: string;
  language: string;
  durationSec: number;
  provider: AiProviderId;
  model: string;
  latencyMs: number;
}

export interface AiCompletionProvider {
  readonly id: AiProviderId;
  isConfigured(): boolean;
  getDefaultModel(): string;
  listSupportedModels(): string[];
  completeJson<T>(request: AiJsonRequest): Promise<AiJsonResponse<T>>;
  completeChatWithTools?(request: AiChatWithToolsRequest): Promise<AiChatWithToolsResponse>;
  transcribeAudio?(input: VoiceTranscriptionInput): Promise<VoiceTranscriptionResult>;
}

export interface EmbeddingProvider {
  readonly id: string;
  readonly dimensions: number;
  isConfigured(): boolean;
  embedTexts(texts: string[], taskType?: 'retrieval_document' | 'retrieval_query'): Promise<number[][]>;
}

export type RagScope = 'user' | 'knowledge';
export type RagSourceType =
  | 'resume'
  | 'cover-letter'
  | 'custom-doc'
  | 'ats-report'
  | 'job'
  | 'interview-session'
  | 'feature-guide'
  | 'latex-guide'
  | 'ats-rubric'
  | 'interview-guide'
  | (string & {});

export interface RagChunkRecord {
  id: string;
  scope: RagScope;
  sourceType: RagSourceType;
  sourceId: string;
  title: string;
  content: string;
  metadata?: Record<string, unknown>;
}

export interface RagSearchHit extends RagChunkRecord {
  score: number;
}

export interface RagQueryOptions {
  sourceTypes?: string[];
  includeKnowledge?: boolean;
  limit?: number;
}

export interface CopilotUiContext {
  currentRoute?: string;
  activeDocumentId?: string;
  activeDocumentTitle?: string;
  activeDocumentKind?: string;
  activeFilePath?: string;
  activeCompileError?: string | null;
  activeJobDescriptionPreview?: string;
  activeAtsScore?: number | null;
  aiLanguage?: string;
  aiVoiceCountry?: string;
  aiVoiceGender?: 'female' | 'male';
}

export type CopilotClientAction =
  | {
      type: 'navigate';
      route: string;
      label: string;
    }
  | {
      type: 'invalidate_tags';
      tags: Array<
        | 'Resume'
        | 'ResumeList'
        | 'LatexCompile'
        | 'AtsMatch'
        | 'ServerTemplates'
        | 'GrowthAnalytics'
        | 'Jobs'
      >;
    }
  | {
      type: 'open_document';
      documentId: string;
      route: string;
      title?: string;
    }
  | {
      type: 'hydrate_document';
      document: ResumeDocument;
    }
  | {
      type: 'apply_latex_fix';
      documentId?: string;
      filePath: string;
      fixedSource: string;
      summary: string;
    }
  | {
      type: 'start_interview';
      resumeId?: string;
      resumeTitle?: string;
      targetRole?: string;
      route: string;
    }
  | {
      type: 'set_theme';
      theme: 'light' | 'dark';
    }
  | {
      type: 'dispatch_page_command';
      command: Record<string, unknown>;
    }
  | {
      type: 'studio_compile';
      documentId?: string;
    }
  | {
      type: 'studio_file_op';
      op:
        | 'create_file'
        | 'create_folder'
        | 'rename_file'
        | 'rename_folder'
        | 'delete_file'
        | 'delete_folder'
        | 'rename_title';
      path?: string;
      newPath?: string;
      content?: string;
      includeInMain?: boolean;
    }
  | {
      type: 'show_toast';
      message: string;
      tone?: 'success' | 'info' | 'warning';
    };

export interface CopilotPendingConfirmation {
  confirmationId: string;
  toolName: string;
  title: string;
  description: string;
  dangerLevel: 'medium' | 'high';
  arguments: Record<string, unknown>;
}

export interface CopilotCitation {
  id: string;
  scope: RagScope;
  sourceType: string;
  sourceId: string;
  title: string;
  snippet: string;
  score?: number;
}

export interface CopilotChatRequest {
  userId: string;
  sessionId?: string;
  message: string;
  voiceMode?: boolean;
  uiContext?: CopilotUiContext;
  model?: string;
  provider?: AiProviderId;
}

export interface CopilotChatResponse {
  sessionId: string;
  messageId: string;
  reply: string;
  spokenReply: string;
  toolsUsed: string[];
  citations: CopilotCitation[];
  clientActions: CopilotClientAction[];
  pendingConfirmations: CopilotPendingConfirmation[];
  model: string;
  provider: AiProviderId;
  latencyMs: number;
}

export interface CopilotSessionSummary {
  id: string;
  title: string;
  lastRoute?: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface CopilotMessageRecord {
  id: string;
  sessionId: string;
  role: 'user' | 'assistant' | 'tool';
  content: string;
  citations: CopilotCitation[];
  clientActions: CopilotClientAction[];
  createdAt: string;
}

export interface AiServiceCapabilities {
  service: string;
  activeProvider: AiProviderId;
  registeredProviders: AiProviderId[];
  configured: boolean;
  defaultModel: string;
  supportedModels: string[];
  whisperModel: string;
  embeddingProvider: string;
  embeddingConfigured: boolean;
  ragMode: 'hybrid-pgvector-fts' | 'fts-lexical-fallback';
  rateLimitEnabled: boolean;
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
  fixedSource: string;
  summary: string;
  explanation: string;
  model: string;
  provider: AiProviderId;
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
    experience?: unknown[];
    projects?: unknown[];
    skills?: unknown;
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

export type AtsEnrichmentInput = AtsEnrichInput;
export type AtsEnrichmentOutput = AtsEnrichOutput;

export interface AtsOptimizeInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  target:
    | 'suggestion'
    | 'optimize-all'
    | 'mistake'
    | 'keyword'
    | 'summary'
    | 'experience'
    | 'skills';
  doc: ResumeDocument;
  latexSource: string;
  jobDescription: string;
  targetKeyword?: string;
  targetKeywordStatus?: string;
  mistake?: Record<string, unknown>;
  suggestion?: Record<string, unknown>;
  missingKeywords?: string[];
  targetItemIndex?: number;
  focusSection?: string;
}

export interface AtsOptimizeOutput {
  mode: 'live';
  updatedDoc: ResumeDocument;
  updatedLatexSource: string;
  summary: string;
  estimatedDelta: number;
  model: string;
  provider: AiProviderId;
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

export interface CoverLetterAiInput {
  userId?: string;
  provider?: AiProviderId;
  model?: string;
  sourceDoc: ResumeDocument;
  jobDescription: string;
  companyName?: string;
  targetRole?: string;
  tone?: 'professional' | 'concise' | 'enthusiastic';
}

export interface CoverLetterAiOutput {
  mode: 'live';
  provider: AiProviderId;
  model: string;
  companyName: string;
  targetRole: string;
  salutation: string;
  paragraphs: string[];
  closing: string;
  plainText: string;
  latexSource: string;
  referralMessage: string;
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
  voiceCountry?: string;
  voiceGender?: 'female' | 'male';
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
  voiceCountry?: string;
  voiceGender?: 'female' | 'male';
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
