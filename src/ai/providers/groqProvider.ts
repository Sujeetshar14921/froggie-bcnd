import { env } from '../../config/env.js';
import {
  ACTIVE_GROQ_CHAT_MODELS,
  callGroqChatWithTools,
  callGroqJson,
  resolveGroqModel,
  transcribeGroqAudio,
  type GroqChatMessageParam,
  type GroqToolDefinitionParam,
} from '../../lib/groq.js';
import type {
  AiChatWithToolsRequest,
  AiChatWithToolsResponse,
  AiCompletionProvider,
  AiJsonRequest,
  AiJsonResponse,
  VoiceTranscriptionInput,
  VoiceTranscriptionResult,
} from '../types.js';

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

  async completeChatWithTools(
    request: AiChatWithToolsRequest,
  ): Promise<AiChatWithToolsResponse> {
    const messages: GroqChatMessageParam[] = request.messages.map((msg) => ({
      role: msg.role,
      content: msg.content,
      ...(msg.name ? { name: msg.name } : {}),
      ...(msg.toolCallId ? { tool_call_id: msg.toolCallId } : {}),
      ...(msg.toolCalls && msg.toolCalls.length > 0
        ? {
            tool_calls: msg.toolCalls.map((tc) => ({
              id: tc.id,
              type: 'function' as const,
              function: {
                name: tc.name,
                arguments: tc.argumentsJson,
              },
            })),
          }
        : {}),
    }));

    const tools: GroqToolDefinitionParam[] | undefined = request.tools?.map((t) => ({
      type: 'function' as const,
      function: {
        name: t.name,
        description: t.description,
        parameters: t.parameters,
      },
    }));

    const result = await callGroqChatWithTools({
      endpoint: request.endpoint,
      model: request.model,
      userId: request.userId,
      messages,
      tools,
      temperature: request.temperature,
      maxTokens: request.maxTokens,
      onTextDelta: request.onTextDelta,
    });

    return {
      ...result,
      provider: this.id,
    };
  }

  async transcribeAudio(input: VoiceTranscriptionInput): Promise<VoiceTranscriptionResult> {
    const res = await transcribeGroqAudio(input);
    return {
      ...res,
      provider: this.id,
    };
  }
}

export const groqAiProvider = new GroqAiProvider();
