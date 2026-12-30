import Groq, { toFile } from 'groq-sdk';
import { env } from '../config/env.js';
import { AppError } from '../middleware/errorHandler.js';
import { getSupabaseAdmin } from './supabase.js';
import type { GroqModelId } from '../types/domain.js';

export const ACTIVE_GROQ_CHAT_MODELS: readonly GroqModelId[] = [
  'qwen/qwen3.8-27b',
  'openai/gpt-oss-20b',
  'openai/gpt-oss-120b',
];

const DEPRECATED_GROQ_MODEL_ALIASES: Record<string, GroqModelId> = {
  'llama-3.3-70b-versatile': ACTIVE_GROQ_CHAT_MODELS[0],
  'llama-3.1-70b-versatile': ACTIVE_GROQ_CHAT_MODELS[0],
  'llama-3.1-8b-instant': ACTIVE_GROQ_CHAT_MODELS[1],
  'llama3-70b-8192': ACTIVE_GROQ_CHAT_MODELS[0],
  'llama3-8b-8192': ACTIVE_GROQ_CHAT_MODELS[1],
  'mixtral-8x7b-32768': ACTIVE_GROQ_CHAT_MODELS[0],
  'gemma2-9b-it': ACTIVE_GROQ_CHAT_MODELS[1],
};

let groqClient: Groq | null = null;

function isChatCapableModelId(modelId: string): boolean {
  const lower = modelId.toLowerCase();
  return !(
    lower.includes('whisper') ||
    lower.includes('tts') ||
    lower.includes('orpheus') ||
    lower.includes('guard') ||
    lower.includes('safeguard')
  );
}

export function getGroqClient(): Groq {
  if (!env.isGroqConfigured) {
    throw new AppError(
      503,
      'GROQ_NOT_CONFIGURED',
      'GROQ_API_KEY is not configured on the backend server. Add a valid key in froggie-backend/.env.',
    );
  }
  if (!groqClient) {
    groqClient = new Groq({
      apiKey: env.GROQ_API_KEY,
      timeout: 45_000,
      maxRetries: 1,
    });
  }
  return groqClient;
}

export function resolveGroqModel(requested?: string): GroqModelId {
  const candidate = requested?.trim();
  if (candidate && isChatCapableModelId(candidate)) {
    return DEPRECATED_GROQ_MODEL_ALIASES[candidate] ?? candidate;
  }
  const envDefault = env.GROQ_DEFAULT_MODEL.trim();
  if (envDefault && isChatCapableModelId(envDefault)) {
    return DEPRECATED_GROQ_MODEL_ALIASES[envDefault] ?? envDefault;
  }
  return ACTIVE_GROQ_CHAT_MODELS[0];
}

async function logAiUsage(entry: {
  userId?: string;
  endpoint: string;
  model: string;
  latencyMs: number;
  tokensUsed: number;
  status: 'ok' | 'error';
  errorMessage?: string;
}): Promise<void> {
  if (!env.isSupabaseConfigured || !entry.userId) return;
  try {
    const supabase = getSupabaseAdmin();
    await supabase.from('ai_usage_logs').insert({
      user_id: entry.userId,
      endpoint: entry.endpoint,
      model: entry.model,
      latency_ms: Math.max(0, Math.round(entry.latencyMs)),
      tokens_used: Math.max(0, Math.round(entry.tokensUsed)),
      status: entry.status,
      error_message: entry.errorMessage ?? null,
    });
  } catch {
    // Non-fatal usage logging error
  }
}

function stripThinkAndFences(raw: string): string {
  const withoutThink = raw.replace(/<think>[\s\S]*?<\/think>/gi, '').trim();
  const fenced = withoutThink.match(/```(?:json)?\s*([\s\S]*?)```/i);
  return fenced ? fenced[1].trim() : withoutThink;
}

function parseJsonStrict<T>(rawContent: string): T {
  const cleaned = stripThinkAndFences(rawContent);
  if (!cleaned) {
    throw new AppError(502, 'GROQ_EMPTY_RESPONSE', 'Groq AI returned an empty response.');
  }
  try {
    return JSON.parse(cleaned) as T;
  } catch {
    const start = cleaned.indexOf('{');
    const end = cleaned.lastIndexOf('}');
    if (start >= 0 && end > start) {
      try {
        return JSON.parse(cleaned.slice(start, end + 1)) as T;
      } catch {
        // Fall through
      }
    }
    throw new AppError(502, 'GROQ_INVALID_JSON', 'Groq AI returned malformed JSON output.');
  }
}

async function discoverLiveChatModels(client: Groq): Promise<string[]> {
  try {
    const listed = await client.models.list();
    const liveIds = (listed.data ?? [])
      .map((item) => item.id)
      .filter((id): id is string => typeof id === 'string' && isChatCapableModelId(id));

    return Array.from(
      new Set([
        ...ACTIVE_GROQ_CHAT_MODELS.filter((m) => liveIds.includes(m)),
        ...liveIds,
      ]),
    );
  } catch {
    return [];
  }
}

function isModelUnavailableError(err: unknown): boolean {
  const status = (err as { status?: number })?.status;
  const code = (err as { error?: { code?: string }; code?: string })?.error?.code ??
    (err as { code?: string })?.code;
  const msg = err instanceof Error ? err.message.toLowerCase() : '';
  return (
    status === 404 ||
    code === 'model_not_found' ||
    code === 'model_decommissioned' ||
    msg.includes('decommissioned') ||
    msg.includes('does not exist') ||
    msg.includes('not found') ||
    msg.includes('not supported')
  );
}

function shouldRetryNextModel(err: unknown): boolean {
  if (isModelUnavailableError(err)) return true;
  if (err instanceof AppError) {
    return err.code === 'GROQ_EMPTY_RESPONSE' || err.code === 'GROQ_INVALID_JSON';
  }
  return false;
}

function throwMappedGroqError(lastError: unknown): never {
  if (lastError instanceof AppError) throw lastError;
  const msg = lastError instanceof Error ? lastError.message : 'Groq AI request failed.';
  if (/rate limit|429/i.test(msg)) {
    throw new AppError(429, 'GROQ_RATE_LIMIT', 'Groq AI rate limit reached. Please retry in a few seconds.');
  }
  throw new AppError(502, 'GROQ_UPSTREAM_ERROR', `Groq AI error: ${msg}`);
}

/** Shared fallback runner across static candidate models + dynamic Groq `/models` discovery. */
async function executeWithModelFallback<T>(params: {
  endpoint: string;
  model?: string;
  userId?: string;
  run: (client: Groq, model: GroqModelId) => Promise<{
    value: T;
    tokensUsed: number;
  }>;
}): Promise<{ value: T; model: GroqModelId; latencyMs: number; tokensUsed: number }> {
  const client = getGroqClient();
  const primaryModel = resolveGroqModel(params.model);
  const candidates: GroqModelId[] = Array.from(
    new Set([primaryModel, ...ACTIVE_GROQ_CHAT_MODELS]),
  );

  const startedAt = Date.now();
  let lastError: unknown;
  let lastAttemptedModel: GroqModelId = primaryModel;
  let discoveredLiveModels = false;

  for (let i = 0; i < candidates.length; i += 1) {
    const model = candidates[i];
    lastAttemptedModel = model;
    try {
      const result = await params.run(client, model);
      const latencyMs = Date.now() - startedAt;

      void logAiUsage({
        userId: params.userId,
        endpoint: params.endpoint,
        model,
        latencyMs,
        tokensUsed: result.tokensUsed,
        status: 'ok',
      });

      return {
        value: result.value,
        model,
        latencyMs,
        tokensUsed: result.tokensUsed,
      };
    } catch (err) {
      lastError = err;
      if (shouldRetryNextModel(err)) {
        if (!discoveredLiveModels && i === candidates.length - 1) {
          discoveredLiveModels = true;
          const live = await discoverLiveChatModels(client);
          for (const id of live) {
            if (!candidates.includes(id)) candidates.push(id);
          }
        }
        if (i < candidates.length - 1) continue;
      }
      break;
    }
  }

  const latencyMs = Date.now() - startedAt;
  const errMsg = lastError instanceof Error ? lastError.message : 'Groq AI request failed.';
  void logAiUsage({
    userId: params.userId,
    endpoint: params.endpoint,
    model: lastAttemptedModel,
    latencyMs,
    tokensUsed: 0,
    status: 'error',
    errorMessage: errMsg,
  });

  throwMappedGroqError(lastError);
}

export async function callGroqJson<T>(params: {
  endpoint: string;
  model?: string;
  systemPrompt: string;
  userPrompt: string;
  temperature?: number;
  maxTokens?: number;
  userId?: string;
}): Promise<{ data: T; model: GroqModelId; latencyMs: number; tokensUsed: number }> {
  const { value, model, latencyMs, tokensUsed } = await executeWithModelFallback<T>({
    endpoint: params.endpoint,
    model: params.model,
    userId: params.userId,
    run: async (client, candidateModel) => {
      const completion = await client.chat.completions.create({
        model: candidateModel,
        temperature: params.temperature ?? 0.25,
        max_tokens: params.maxTokens ?? 2600,
        response_format: { type: 'json_object' },
        messages: [
          { role: 'system', content: params.systemPrompt },
          { role: 'user', content: params.userPrompt },
        ],
      });
      const rawContent = completion.choices?.[0]?.message?.content ?? '';
      return {
        value: parseJsonStrict<T>(rawContent),
        tokensUsed: completion.usage?.total_tokens ?? 0,
      };
    },
  });

  return { data: value, model, latencyMs, tokensUsed };
}

export interface GroqChatMessageParam {
  role: 'system' | 'user' | 'assistant' | 'tool';
  content: string | null;
  name?: string;
  tool_call_id?: string;
  tool_calls?: Array<{
    id: string;
    type: 'function';
    function: { name: string; arguments: string };
  }>;
}

export interface GroqToolDefinitionParam {
  type: 'function';
  function: {
    name: string;
    description: string;
    parameters: Record<string, unknown>;
  };
}

export interface GroqChatWithToolsResult {
  content: string;
  toolCalls: Array<{
    id: string;
    name: string;
    argumentsJson: string;
  }>;
  model: GroqModelId;
  latencyMs: number;
  tokensUsed: number;
}

/** Runs native Groq tool-calling / conversational completions with automatic model fallback. */
export async function callGroqChatWithTools(params: {
  endpoint: string;
  model?: string;
  userId?: string;
  messages: GroqChatMessageParam[];
  tools?: GroqToolDefinitionParam[];
  temperature?: number;
  maxTokens?: number;
  onTextDelta?: (delta: string) => void;
}): Promise<GroqChatWithToolsResult> {
  const { value, model, latencyMs, tokensUsed } = await executeWithModelFallback<{
    content: string;
    toolCalls: Array<{ id: string; name: string; argumentsJson: string }>;
  }>({
    endpoint: params.endpoint,
    model: params.model,
    userId: params.userId,
    run: async (client, candidateModel) => {
      // Stream final answer chunks when caller supplies onTextDelta and no tools need buffering,
      // or use non-streaming when tool declarations are passed for guaranteed tool_call parsing.
      const completion = await client.chat.completions.create({
        model: candidateModel,
        temperature: params.temperature ?? 0.35,
        max_tokens: params.maxTokens ?? 2200,
        messages: params.messages as unknown as Parameters<
          typeof client.chat.completions.create
        >[0]['messages'],
        ...(params.tools && params.tools.length > 0
          ? {
              tools: params.tools as unknown as Parameters<
                typeof client.chat.completions.create
              >[0]['tools'],
              tool_choice: 'auto' as const,
            }
          : {}),
      });

      const msg = completion.choices?.[0]?.message;
      const content = stripThinkAndFences(msg?.content ?? '') || (msg?.content ?? '');
      const rawCalls = Array.isArray(msg?.tool_calls) ? msg.tool_calls : [];
      const toolCalls = rawCalls
        .filter((tc) => tc?.type === 'function' && tc.function?.name)
        .map((tc) => ({
          id: tc.id,
          name: tc.function.name,
          argumentsJson: tc.function.arguments ?? '{}',
        }));

      if (params.onTextDelta && content && toolCalls.length === 0) {
        // Emit word-group chunks smoothly for responsive UI streaming even on tool-capable turns.
        const chunks = content.match(/\S+\s*/g) ?? [content];
        for (const chunk of chunks) {
          params.onTextDelta(chunk);
        }
      }

      return {
        value: { content, toolCalls },
        tokensUsed: completion.usage?.total_tokens ?? 0,
      };
    },
  });

  return {
    content: value.content,
    toolCalls: value.toolCalls,
    model,
    latencyMs,
    tokensUsed,
  };
}

/** Streams plain chat completions token-by-token from Groq when no tools are needed. */
export async function streamGroqChat(params: {
  endpoint: string;
  model?: string;
  userId?: string;
  messages: GroqChatMessageParam[];
  temperature?: number;
  maxTokens?: number;
  onDelta: (delta: string) => void;
}): Promise<{ content: string; model: GroqModelId; latencyMs: number; tokensUsed: number }> {
  const { value, model, latencyMs, tokensUsed } = await executeWithModelFallback<{
    content: string;
  }>({
    endpoint: params.endpoint,
    model: params.model,
    userId: params.userId,
    run: async (client, candidateModel) => {
      const stream = await client.chat.completions.create({
        model: candidateModel,
        temperature: params.temperature ?? 0.35,
        max_tokens: params.maxTokens ?? 2200,
        stream: true,
        messages: params.messages as unknown as Parameters<
          typeof client.chat.completions.create
        >[0]['messages'],
      });

      let fullContent = '';
      for await (const chunk of stream) {
        const delta = chunk.choices?.[0]?.delta?.content ?? '';
        if (delta) {
          fullContent += delta;
          params.onDelta(delta);
        }
      }

      return {
        value: { content: stripThinkAndFences(fullContent) },
        tokensUsed: 0,
      };
    },
  });

  return { content: value.content, model, latencyMs, tokensUsed };
}

const WHISPER_SILENCE_HALLUCINATIONS = new Set([
  'thank you',
  'thank you.',
  'thanks',
  'thanks.',
  'thanks for watching',
  'thanks for watching.',
  'thank you for watching',
  'thank you for watching.',
  'you',
  'bye',
  'bye.',
  'subtitles by',
  'amara.org',
  '...',
]);

function cleanWhisperTranscript(
  rawText: string,
  segments?: Array<{ no_speech_prob?: number; text?: string }>,
  durationSec = 0,
): string {
  // Filter segments Whisper itself marks as mostly non-speech
  let combined = rawText;
  if (Array.isArray(segments) && segments.length > 0) {
    const voicedSegments = segments
      .filter((seg) => (seg.no_speech_prob ?? 0) < 0.78)
      .map((seg) => seg.text ?? '')
      .join(' ')
      .trim();
    combined = voicedSegments;
  }

  const trimmed = combined.replace(/\s+/g, ' ').trim();
  if (!trimmed) return '';

  const lower = trimmed.toLowerCase();
  if (WHISPER_SILENCE_HALLUCINATIONS.has(lower) && durationSec < 2.2) {
    return '';
  }
  return trimmed;
}

/** Transcribes voice command audio using Groq Whisper (`whisper-large-v3-turbo` / `whisper-large-v3`). */
export async function transcribeGroqAudio(params: {
  buffer: Buffer;
  fileName: string;
  mimeType?: string;
  language?: string;
  prompt?: string;
  userId?: string;
}): Promise<{
  text: string;
  language: string;
  durationSec: number;
  model: string;
  latencyMs: number;
}> {
  const client = getGroqClient();
  const startedAt = Date.now();
  const candidateModels = Array.from(
    new Set([env.GROQ_WHISPER_MODEL || 'whisper-large-v3-turbo', 'whisper-large-v3']),
  );

  let lastError: unknown;
  for (let i = 0; i < candidateModels.length; i += 1) {
    const model = candidateModels[i];
    try {
      const uploadFile = await toFile(params.buffer, params.fileName || 'voice-command.wav', {
        type: params.mimeType || 'audio/wav',
      });

      const transcription = (await client.audio.transcriptions.create({
        file: uploadFile,
        model,
        response_format: 'verbose_json',
        temperature: 0,
        ...(params.language ? { language: params.language } : {}),
        ...(params.prompt ? { prompt: params.prompt } : {}),
      })) as unknown as {
        text?: string;
        language?: string;
        duration?: number;
        segments?: Array<{ no_speech_prob?: number; text?: string }>;
      };

      const latencyMs = Date.now() - startedAt;
      const durationSec = Number(transcription.duration ?? 0);
      const cleanText = cleanWhisperTranscript(
        transcription.text ?? '',
        transcription.segments,
        durationSec,
      );

      void logAiUsage({
        userId: params.userId,
        endpoint: 'transcribe-audio',
        model,
        latencyMs,
        tokensUsed: 0,
        status: 'ok',
      });

      return {
        text: cleanText,
        language: transcription.language ?? params.language ?? 'auto',
        durationSec,
        model,
        latencyMs,
      };
    } catch (err) {
      lastError = err;
      if (isModelUnavailableError(err) && i < candidateModels.length - 1) {
        continue;
      }
      break;
    }
  }

  void logAiUsage({
    userId: params.userId,
    endpoint: 'transcribe-audio',
    model: candidateModels[0],
    latencyMs: Date.now() - startedAt,
    tokensUsed: 0,
    status: 'error',
    errorMessage: lastError instanceof Error ? lastError.message : 'Whisper failed',
  });

  throwMappedGroqError(lastError);
}
