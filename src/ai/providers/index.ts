import { AppError } from '../../middleware/errorHandler.js';
import type { AiCompletionProvider, AiProviderId } from '../types.js';
import { groqAiProvider } from './groqProvider.js';

const providerRegistry = new Map<string, AiCompletionProvider>([
  [groqAiProvider.id, groqAiProvider],
]);

let defaultProviderId: AiProviderId = groqAiProvider.id;

/** Registers or replaces a named AI provider implementation (e.g. Groq, OpenAI, Gemini, local ML). */
export function registerAiProvider(provider: AiCompletionProvider, makeDefault = false): void {
  providerRegistry.set(provider.id, provider);
  if (makeDefault) {
    defaultProviderId = provider.id;
  }
}

/** Resolves a registered AI provider by ID, falling back to the active default provider. */
export function getAiProvider(providerId?: AiProviderId): AiCompletionProvider {
  const targetId = providerId ?? defaultProviderId;
  const resolved = providerRegistry.get(targetId);
  if (!resolved) {
    throw new AppError(400, 'AI_PROVIDER_NOT_FOUND', `Unsupported AI provider "${targetId}".`);
  }
  return resolved;
}

/** Lists all currently registered AI provider identifiers. */
export function listRegisteredProviders(): AiProviderId[] {
  return Array.from(providerRegistry.keys()) as AiProviderId[];
}
