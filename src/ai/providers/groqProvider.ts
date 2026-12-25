import { env } from '../../config/env.js';
import {
  ACTIVE_GROQ_CHAT_MODELS,
  callGroqJson,
  resolveGroqModel,
} from '../../lib/groq.js';
import type { AiCompletionProvider, AiJsonRequest, AiJsonResponse } from '../types.js';

/** Groq LPU implementation of the pluggable `AiCompletionProvider` interface. */
export class GroqAiProvider implements AiCompletionProvider {
  readonly id = 'groq' as const;

  isConfigured(): boolean {
    return env.isGroqConfigured;
  }

  getDefaultModel(): string {
    return resolveGroqModel(env.GROQ_DEFAULT_MODEL);
  }

  listSupportedModels(): string[] {
    return [...ACTIVE_GROQ_CHAT_MODELS];
  }

  async completeJson<T>(request: AiJsonRequest): Promise<AiJsonResponse<T>> {
    const result = await callGroqJson<T>(request);
    return {
      ...result,
      provider: this.id,
    };
  }
}

export const groqAiProvider = new GroqAiProvider();
