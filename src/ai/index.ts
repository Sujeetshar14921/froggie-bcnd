import { env } from '../config/env.js';
import { AppError } from '../middleware/errorHandler.js';
import {
  confirmCopilotPendingAction,
  getUserCopilotSessionMessages,
  listUserCopilotSessions,
  runFroggieCopilot,
  type CopilotStreamEvent,
} from './copilot/copilotService.js';
import type { CopilotExecutionContext } from './copilot/copilotTools.js';
import { getAiProvider, listRegisteredProviders } from './providers/index.js';
import { resolveEmbeddingProvider } from './rag/embeddingProvider.js';
import { reindexUserWorkspace, retrieveHybridContext } from './rag/ragStore.js';
import {
  enrichAtsAnalysisWithAi,
  generateCoverLetterWithAi,
  optimizeResumeWithAi,
  tailorResumeWithAi,
} from './services/atsAiService.js';
import {
  evaluateInterviewTurnWithAi,
  generateInterviewQuestionsWithAi,
} from './services/interviewAiService.js';
import { fixLatexWithAi } from './services/latexAiService.js';
import type {
  AiCompletionProvider,
  AiProviderId,
  AiServiceCapabilities,
  AtsEnrichInput,
  AtsOptimizeInput,
  CopilotChatRequest,
  CoverLetterAiInput,
  EvaluateInterviewInput,
  InterviewQuestionsInput,
  LatexFixInput,
  RagQueryOptions,
  TailorResumeInput,
  VoiceTranscriptionInput,
} from './types.js';

export * from './types.js';
export { getAiProvider, listRegisteredProviders, registerAiProvider } from './providers/index.js';
export {
  deleteUserSourceChunks,
  indexUserAtsReport,
  indexUserInterviewSession,
  indexUserJob,
  indexUserResume,
  reindexUserWorkspace,
  retrieveHybridContext,
  scheduleBackgroundIndex,
} from './rag/ragStore.js';
export { type CopilotStreamEvent } from './copilot/copilotService.js';

const AI_CAPABILITY_LIST = [
  'fix-latex',
  'ats-analyze-enrichment',
  'optimize-ats',
  'tailor-resume',
  'generate-cover-letter',
  'interviewer-questions',
  'interviewer-evaluate',
  'copilot-chat',
  'copilot-stream',
  'copilot-tools',
  'hybrid-rag',
  'voice-transcribe',
];

async function buildRagBriefHint(
  userId: string | undefined,
  query: string,
  sourceTypes: string[],
): Promise<string> {
  if (!userId || !env.isSupabaseConfigured) return '';
  try {
    const res = await retrieveHybridContext(userId, query, {
      sourceTypes,
      includeKnowledge: false,
      limit: 3,
    });
    if (res.hits.length === 0) return '';
    return `\n\n[Workspace RAG Context]\n${res.hits
      .map((h) => `- ${h.title}: ${h.content.slice(0, 320)}`)
      .join('\n')}`;
  } catch {
    return '';
  }
}

/**
 * Unified AI Service facade uniting structured generation, Hybrid RAG,
 * conversational tool-calling Copilot, and Groq Whisper voice transcription.
 */
export function createAiService(injectedProvider?: AiCompletionProvider) {
  const resolveProvider = (requested?: AiProviderId) =>
    injectedProvider ?? getAiProvider(requested);

  return {
    getCapabilities(providerId?: AiProviderId): AiServiceCapabilities {
      const provider = resolveProvider(providerId);
      const embedder = resolveEmbeddingProvider();
      return {
        service: 'froggie-ai-service',
        activeProvider: provider.id,
        registeredProviders: listRegisteredProviders(),
        configured: provider.isConfigured(),
        defaultModel: provider.getDefaultModel(),
        supportedModels: provider.listSupportedModels(),
        whisperModel: env.GROQ_WHISPER_MODEL || 'whisper-large-v3-turbo',
        embeddingProvider: embedder.id,
        embeddingConfigured: embedder.isConfigured(),
        ragMode: embedder.isConfigured() ? 'hybrid-pgvector-fts' : 'fts-lexical-fallback',
        rateLimitEnabled: false,
        capabilities: [...AI_CAPABILITY_LIST],
      };
    },

    fixLatex(input: LatexFixInput) {
      return fixLatexWithAi(resolveProvider(input.provider), input);
    },

    enrichAtsAnalysis(input: AtsEnrichInput) {
      return enrichAtsAnalysisWithAi(resolveProvider(input.provider), input);
    },

    async optimizeAts(input: AtsOptimizeInput) {
      const ragHint = await buildRagBriefHint(
        input.userId,
        `${input.target} ${input.jobDescription.slice(0, 220)}`,
        ['ats-report', 'resume'],
      );
      return optimizeResumeWithAi(resolveProvider(input.provider), {
        ...input,
        jobDescription: ragHint ? `${input.jobDescription}${ragHint}` : input.jobDescription,
      });
    },

    async tailorResume(input: TailorResumeInput) {
      const ragHint = await buildRagBriefHint(
        input.userId,
        `${input.targetRole ?? ''} ${input.jobDescription.slice(0, 220)}`,
        ['ats-report', 'interview-session'],
      );
      return tailorResumeWithAi(resolveProvider(input.provider), {
        ...input,
        jobDescription: ragHint ? `${input.jobDescription}${ragHint}` : input.jobDescription,
      });
    },

    generateCoverLetter(input: CoverLetterAiInput) {
      return generateCoverLetterWithAi(resolveProvider(input.provider), input);
    },

    async generateInterviewQuestions(input: InterviewQuestionsInput) {
      const ragHint = await buildRagBriefHint(
        input.userId,
        `${input.targetRole ?? input.resumeTitle} interview weak topics`,
        ['interview-session', 'ats-report'],
      );
      return generateInterviewQuestionsWithAi(resolveProvider(input.provider), {
        ...input,
        jobDescription: ragHint
          ? `${input.jobDescription ?? ''}${ragHint}`.trim()
          : input.jobDescription,
      });
    },

    evaluateInterviewTurn(input: EvaluateInterviewInput) {
      return evaluateInterviewTurnWithAi(resolveProvider(input.provider), input);
    },

    copilotChat(
      request: CopilotChatRequest,
      options?: {
        onEvent?: (event: CopilotStreamEvent) => void;
        repos?: CopilotExecutionContext['repos'];
      },
    ) {
      return runFroggieCopilot(resolveProvider(request.provider), request, options);
    },

    confirmCopilotAction(params: {
      userId: string;
      sessionId?: string;
      toolName: string;
      arguments: Record<string, unknown>;
      provider?: AiProviderId;
      repos?: CopilotExecutionContext['repos'];
    }) {
      return confirmCopilotPendingAction(resolveProvider(params.provider), params);
    },

    listCopilotSessions(userId: string) {
      return listUserCopilotSessions(userId);
    },

    getCopilotSessionMessages(userId: string, sessionId: string) {
      return getUserCopilotSessionMessages(userId, sessionId);
    },

    async transcribeVoice(input: VoiceTranscriptionInput & { provider?: AiProviderId }) {
      const provider = resolveProvider(input.provider);
      if (typeof provider.transcribeAudio !== 'function') {
        throw new AppError(
          501,
          'VOICE_TRANSCRIBE_UNSUPPORTED',
          `Active AI provider "${provider.id}" does not support audio transcription.`,
        );
      }
      return provider.transcribeAudio(input);
    },

    searchRag(userId: string, query: string, options?: RagQueryOptions) {
      return retrieveHybridContext(userId, query, options);
    },

    reindexUserRag(userId: string) {
      return reindexUserWorkspace(userId);
    },
  };
}

/** Singleton AI Service instance backed by the registered provider registry. */
export const aiService = createAiService();
