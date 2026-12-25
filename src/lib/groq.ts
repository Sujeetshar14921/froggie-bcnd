import crypto from 'node:crypto';
import Groq from 'groq-sdk';
import { env } from '../config/env.js';
import { AppError } from '../middleware/errorHandler.js';
import type { GroqModelId } from '../types/domain.js';
import { getSupabaseAdmin } from './supabase.js';

export const ACTIVE_GROQ_CHAT_MODELS: readonly GroqModelId[] = [
  'qwen/qwen3.8-27b',
  'openai/gpt-oss-20b',
  'openai/gpt-oss-120b',
];

const LEGACY_DEPRECATED_MODELS = new Set([
  'llama-3.3-70b-versatile',
  'llama-3.1-8b-instant',
  'mixtral-8x7b-32768',
]);

let groqClient: Groq | null = null;
let cachedDynamicModels: { models: string[]; fetchedAt: number } | null = null;

function isChatCapableModelId(modelId: string): boolean {
  const lower = modelId.toLowerCase();
  return !(
    lower.includes('whisper') ||
    lower.includes('orpheus') ||
    lower.includes('prompt-guard') ||
    lower.includes('safeguard') ||
    lower.includes('tts')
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
      maxRetries: 0,
      timeout: 25_000,
    });
  }
  return groqClient;
}

export function resolveGroqModel(requested?: string): GroqModelId {
  const trimmed = requested?.trim();
  if (trimmed && !LEGACY_DEPRECATED_MODELS.has(trimmed) && isChatCapableModelId(trimmed)) {
    return trimmed;
  }
  const envDefault = env.GROQ_DEFAULT_MODEL.trim();
  if (envDefault && !LEGACY_DEPRECATED_MODELS.has(envDefault) && isChatCapableModelId(envDefault)) {
    return envDefault;
  }
  return ACTIVE_GROQ_CHAT_MODELS[0];
}

export function hashPromptPayload(payload: unknown): string {
  return crypto
    .createHash('sha256')
    .update(typeof payload === 'string' ? payload : JSON.stringify(payload))
    .digest('hex')
    .slice(0, 32);
}

export async function logAiUsage(params: {
  userId?: string;
  endpoint: string;
  model: GroqModelId;
  promptHash: string;
  tokensUsed: number;
  latencyMs: number;
}): Promise<void> {
  if (!params.userId || !env.isSupabaseConfigured) return;
  try {
    const supabase = getSupabaseAdmin();
    await supabase.from('ai_usage_logs').insert({
      user_id: params.userId,
      endpoint: params.endpoint,
      model: params.model,
      prompt_hash: params.promptHash,
      tokens_used: Math.max(0, Math.round(params.tokensUsed)),
      latency_ms: Math.max(0, Math.round(params.latencyMs)),
    });
  } catch {
    // Non-fatal usage logging failure
  }
}

function parseJsonResponse<T>(rawContent: string): T {
  const withoutThinking = rawContent.replace(/<think>[\s\S]*?<\/think>/gi, '').trim();
  const cleanedJson = withoutThinking
    .replace(/^```(?:json)?\s*/i, '')
    .replace(/\s*```$/i, '')
    .trim();

  if (!cleanedJson) {
    throw new AppError(502, 'GROQ_EMPTY_RESPONSE', 'Groq AI returned an empty response.');
  }

  try {
    return JSON.parse(cleanedJson) as T;
  } catch {
    const firstBrace = cleanedJson.indexOf('{');
    const lastBrace = cleanedJson.lastIndexOf('}');
    if (firstBrace >= 0 && lastBrace > firstBrace) {
      try {
        return JSON.parse(cleanedJson.slice(firstBrace, lastBrace + 1)) as T;
      } catch {
        // Fall through to structured error
      }
    }
    throw new AppError(502, 'GROQ_INVALID_JSON', 'Groq AI returned malformed JSON output.');
  }
}

async function discoverLiveChatModels(client: Groq): Promise<string[]> {
  if (cachedDynamicModels && Date.now() - cachedDynamicModels.fetchedAt < 10 * 60 * 1000) {
    return cachedDynamicModels.models;
  }
  try {
    const list = await client.models.list();
    const models = (list.data ?? [])
      .filter((rawModel) => {
        const m = rawModel as { active?: boolean; id?: string };
        return m.active !== false && typeof m.id === 'string' && isChatCapableModelId(m.id);
      })
      .map((m) => m.id as string);
    cachedDynamicModels = { models, fetchedAt: Date.now() };
    return models;
  } catch {
    return [];
  }
}

async function runSingleModelCompletion<T>(
  client: Groq,
  model: GroqModelId,
  params: {
    systemPrompt: string;
    userPrompt: string;
    temperature?: number;
    maxTokens?: number;
  },
  useJsonResponseFormat: boolean,
): Promise<{ data: T; tokensUsed: number }> {
  const completion = await client.chat.completions.create({
    model,
    temperature: params.temperature ?? 0.2,
    max_tokens: params.maxTokens ?? 3200,
    ...(useJsonResponseFormat ? { response_format: { type: 'json_object' as const } } : {}),
    messages: [
      { role: 'system', content: params.systemPrompt },
      { role: 'user', content: params.userPrompt },
    ],
  });

  const rawContent = completion.choices[0]?.message?.content?.trim() ?? '';
  const data = parseJsonResponse<T>(rawContent);
  return {
    data,
    tokensUsed: completion.usage?.total_tokens ?? 0,
  };
}

function isModelOrFormatError(err: unknown): boolean {
  if (err instanceof AppError) {
    return err.code === 'GROQ_EMPTY_RESPONSE' || err.code === 'GROQ_INVALID_JSON';
  }
  const msg = (err instanceof Error ? err.message : String(err)).toLowerCase();
  return (
    msg.includes('model_not_found') ||
    msg.includes('does not exist') ||
    msg.includes('decommissioned') ||
    msg.includes('json_validate_failed') ||
    msg.includes('response_format') ||
    msg.includes('429') ||
    msg.includes('rate limit') ||
    msg.includes('503') ||
    msg.includes('404')
  );
}

export async function callGroqJson<T>(params: {
  userId?: string;
  endpoint: string;
  model?: string;
  systemPrompt: string;
  userPrompt: string;
  temperature?: number;
  maxTokens?: number;
}): Promise<{ data: T; model: GroqModelId; latencyMs: number; tokensUsed: number }> {
  const client = getGroqClient();
  const primaryModel = resolveGroqModel(params.model);
  const started = Date.now();
  const promptHash = hashPromptPayload({
    model: primaryModel,
    endpoint: params.endpoint,
    systemPrompt: params.systemPrompt,
    userPrompt: params.userPrompt,
  });

  const candidates: GroqModelId[] = Array.from(
    new Set([primaryModel, ...ACTIVE_GROQ_CHAT_MODELS]),
  );

  let lastError: unknown = null;
  let dynamicChecked = false;

  for (let idx = 0; idx < candidates.length; idx += 1) {
    const candidateModel = candidates[idx];
    try {
      const result = await runSingleModelCompletion<T>(client, candidateModel, params, true);
      const latencyMs = Math.max(1, Date.now() - started);
      await logAiUsage({
        userId: params.userId,
        endpoint: params.endpoint,
        model: candidateModel,
        promptHash,
        tokensUsed: result.tokensUsed,
        latencyMs,
      });
      return {
        data: result.data,
        model: candidateModel,
        latencyMs,
        tokensUsed: result.tokensUsed,
      };
    } catch (err) {
      lastError = err;
      const msgLower = (err instanceof Error ? err.message : String(err)).toLowerCase();

      // If strict JSON object mode was rejected (e.g. reasoning model), retry same model in text+JSON extraction
      if (msgLower.includes('json_validate_failed') || msgLower.includes('response_format')) {
        try {
          const fallbackPromptResult = await runSingleModelCompletion<T>(
            client,
            candidateModel,
            {
              ...params,
              systemPrompt: `${params.systemPrompt} Output strictly a single valid raw JSON object with no markdown fences.`,
            },
            false,
          );
          const latencyMs = Math.max(1, Date.now() - started);
          await logAiUsage({
            userId: params.userId,
            endpoint: params.endpoint,
            model: candidateModel,
            promptHash,
            tokensUsed: fallbackPromptResult.tokensUsed,
            latencyMs,
          });
          return {
            data: fallbackPromptResult.data,
            model: candidateModel,
            latencyMs,
            tokensUsed: fallbackPromptResult.tokensUsed,
          };
        } catch (retryErr) {
          lastError = retryErr;
        }
      }

      // If model isn't accessible/deprecated, auto-discover live models once and try remaining candidates
      if (!dynamicChecked && idx === candidates.length - 1 && isModelOrFormatError(lastError)) {
        dynamicChecked = true;
        const discovered = await discoverLiveChatModels(client);
        for (const d of discovered) {
          if (!candidates.includes(d)) {
            candidates.push(d);
          }
        }
      }

      if (!isModelOrFormatError(lastError)) {
        break;
      }
    }
  }

  if (lastError instanceof AppError) throw lastError;
  const msg = lastError instanceof Error ? lastError.message : 'Groq AI request failed.';
  if (msg.toLowerCase().includes('429') || msg.toLowerCase().includes('rate limit')) {
    throw new AppError(429, 'GROQ_RATE_LIMIT', 'Groq AI rate limit reached. Please retry in a few seconds.');
  }
  throw new AppError(502, 'GROQ_UPSTREAM_ERROR', `Groq AI error: ${msg}`);
}
