import { getAiProvider, listRegisteredProviders, registerAiProvider } from './providers/index.js';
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
  CoverLetterAiInput,
  EvaluateInterviewInput,
  InterviewQuestionsInput,
  LatexFixInput,
  TailorResumeInput,
} from './types.js';

const AI_CAPABILITY_LIST = [
  'fix-latex',
  'ats-analyze-enrichment',
  'optimize-ats',
  'tailor-resume',
  'generate-cover-letter',
  'interviewer-questions',
  'interviewer-evaluate',
];

/** Builds an isolated, provider-pluggable AI Service facade for backend routes and engines. */
export function createAiService(injectedProvider?: AiCompletionProvider) {
  const resolveProvider = (providerId?: AiProviderId): AiCompletionProvider => {
    if (injectedProvider && (!providerId || providerId === injectedProvider.id)) {
      return injectedProvider;
    }
    return getAiProvider(providerId);
  };

  return {
    getCapabilities(providerId?: AiProviderId): AiServiceCapabilities {
      const provider = resolveProvider(providerId);
      return {
        service: 'froggie-ai-service',
        activeProvider: provider.id,
        configured: provider.isConfigured(),
        defaultModel: provider.getDefaultModel(),
        supportedModels: provider.listSupportedModels(),
        registeredProviders: listRegisteredProviders(),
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

    optimizeAts(input: AtsOptimizeInput) {
      return optimizeResumeWithAi(resolveProvider(input.provider), input);
    },

    tailorResume(input: TailorResumeInput) {
      return tailorResumeWithAi(resolveProvider(input.provider), input);
    },

    generateCoverLetter(input: CoverLetterAiInput) {
      return generateCoverLetterWithAi(resolveProvider(input.provider), input);
    },

    generateInterviewQuestions(input: InterviewQuestionsInput) {
      return generateInterviewQuestionsWithAi(resolveProvider(input.provider), input);
    },

    evaluateInterviewTurn(input: EvaluateInterviewInput) {
      return evaluateInterviewTurnWithAi(resolveProvider(input.provider), input);
    },
  };
}

export const aiService = createAiService();

export { getAiProvider, listRegisteredProviders, registerAiProvider };
export type * from './types.js';
