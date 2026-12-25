import { AppError } from '../../middleware/errorHandler.js';
import type { AiCompletionProvider, LatexFixInput, LatexFixOutput } from '../types.js';

/** Repairs syntax, escaping, or environment issues inside a single LaTeX buffer. */
export async function fixLatexWithAi(
  provider: AiCompletionProvider,
  input: LatexFixInput,
): Promise<LatexFixOutput> {
  const { data, model, latencyMs } = await provider.completeJson<{
    fixedSource?: string;
    explanation?: string;
    summary?: string;
  }>({
    userId: input.userId,
    endpoint: 'fix-latex',
    model: input.model,
    systemPrompt: [
      'You are an expert LaTeX resume compiler engineer.',
      'Fix ONLY the syntax/escaping/environment/structural issue reported for the provided LaTeX buffer while strictly preserving every personal fact, company, date, metric, and link.',
      'Return strict JSON with keys: "fixedSource" (full repaired file string), "summary" (short 4-8 word fix headline), "explanation" (1 concise sentence).',
    ].join(' '),
    userPrompt: JSON.stringify({
      filePath: input.filePath,
      issueTitle: input.issueTitle,
      issueDescription: input.issueDescription,
      targetLine: input.targetLine,
      latexSource: input.latexSource,
    }),
    maxTokens: 4000,
  });

  if (typeof data.fixedSource !== 'string' || !data.fixedSource.trim()) {
    throw new AppError(502, 'GROQ_INVALID_LATEX_FIX', 'Groq did not return valid fixedSource.');
  }

  return {
    mode: 'live',
    provider: provider.id,
    model,
    fixedSource: data.fixedSource,
    summary: data.summary || input.issueTitle,
    explanation: data.explanation || 'Repaired LaTeX syntax via Groq AI.',
    latencyMs,
  };
}
