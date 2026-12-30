import { env } from '../../config/env.js';
import type { EmbeddingProvider } from '../types.js';

const TARGET_DIMENSIONS = 768;

class NullEmbeddingProvider implements EmbeddingProvider {
  readonly id = 'none';
  readonly dimensions = TARGET_DIMENSIONS;

  isConfigured(): boolean {
    return false;
  }

  async embedTexts(_texts: string[]): Promise<number[][]> {
    return [];
  }
}

class GeminiEmbeddingProvider implements EmbeddingProvider {
  readonly id = 'gemini';
  readonly dimensions = TARGET_DIMENSIONS;
  private readonly model: string;

  constructor(model?: string) {
    this.model = (model?.trim() || 'text-embedding-004').replace(/^models\//, '');
  }

  isConfigured(): boolean {
    return env.isGeminiEmbeddingConfigured;
  }

  async embedTexts(
    texts: string[],
    taskType: 'retrieval_document' | 'retrieval_query' = 'retrieval_document',
  ): Promise<number[][]> {
    if (!this.isConfigured() || texts.length === 0) return [];
    const geminiTaskType =
      taskType === 'retrieval_query' ? 'RETRIEVAL_QUERY' : 'RETRIEVAL_DOCUMENT';

    const requests = texts.map((text) => ({
      model: `models/${this.model}`,
      content: { parts: [{ text: text.slice(0, 8000) }] },
      taskType: geminiTaskType,
      outputDimensionality: TARGET_DIMENSIONS,
    }));

    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${this.model}:batchEmbedContents?key=${encodeURIComponent(env.GEMINI_API_KEY)}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ requests }),
        signal: AbortSignal.timeout(15_000),
      },
    );

    if (!res.ok) {
      throw new Error(`Gemini embedding failed (${res.status})`);
    }

    const payload = (await res.json()) as {
      embeddings?: Array<{ values?: number[] }>;
    };
    return (payload.embeddings ?? []).map((item) => item.values ?? []);
  }
}

class OpenAiEmbeddingProvider implements EmbeddingProvider {
  readonly id = 'openai';
  readonly dimensions = TARGET_DIMENSIONS;
  private readonly model: string;

  constructor(model?: string) {
    this.model = model?.trim() || 'text-embedding-3-small';
  }

  isConfigured(): boolean {
    return env.isOpenAiEmbeddingConfigured;
  }

  async embedTexts(texts: string[]): Promise<number[][]> {
    if (!this.isConfigured() || texts.length === 0) return [];
    const res = await fetch('https://api.openai.com/v1/embeddings', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${env.OPENAI_API_KEY}`,
      },
      body: JSON.stringify({
        model: this.model,
        dimensions: TARGET_DIMENSIONS,
        input: texts.map((t) => t.slice(0, 8000)),
      }),
      signal: AbortSignal.timeout(15_000),
    });

    if (!res.ok) {
      throw new Error(`OpenAI embedding failed (${res.status})`);
    }

    const payload = (await res.json()) as {
      data?: Array<{ index: number; embedding?: number[] }>;
    };
    return (payload.data ?? [])
      .sort((a, b) => a.index - b.index)
      .map((item) => item.embedding ?? []);
  }
}

/** Resolves active 768-d embedding provider or falls back safely to FTS-only mode. */
export function resolveEmbeddingProvider(): EmbeddingProvider {
  if (env.EMBEDDING_PROVIDER === 'none') {
    return new NullEmbeddingProvider();
  }
  if (env.EMBEDDING_PROVIDER === 'gemini' || (env.EMBEDDING_PROVIDER === 'auto' && env.isGeminiEmbeddingConfigured)) {
    const provider = new GeminiEmbeddingProvider(env.EMBEDDING_MODEL);
    if (provider.isConfigured()) return provider;
  }
  if (env.EMBEDDING_PROVIDER === 'openai' || (env.EMBEDDING_PROVIDER === 'auto' && env.isOpenAiEmbeddingConfigured)) {
    const provider = new OpenAiEmbeddingProvider(env.EMBEDDING_MODEL);
    if (provider.isConfigured()) return provider;
  }
  return new NullEmbeddingProvider();
}

export function formatPgVectorLiteral(values: number[]): string | null {
  if (!Array.isArray(values) || values.length !== TARGET_DIMENSIONS) return null;
  return `[${values.map((n) => (Number.isFinite(n) ? Number(n.toFixed(6)) : 0)).join(',')}]`;
}
