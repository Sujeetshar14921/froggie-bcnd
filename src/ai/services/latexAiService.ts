import { AppError } from '../../middleware/errorHandler.js';
import type { AiCompletionProvider, LatexFixInput, LatexFixOutput } from '../types.js';

interface LineDiffHunk {
  /** 1-based index of first replaced original line (or insertion point after line k -> k+1) */
  origStart: number;
  /** 0-based exclusive end in origLines (so origLines.slice(origStart - 1, origEndExcl) are replaced) */
  origEndExcl: number;
  replacementLines: string[];
}

function normalizeNewlines(text: string): string {
  return text.replace(/\r\n?/g, '\n');
}

function buildNumberedLatexView(origLines: string[], targetLine: number): string {
  const formatLine = (lineIdx: number) => {
    const lineNum = lineIdx + 1;
    const marker = lineNum === targetLine ? '>>> ' : '    ';
    return `${marker}${lineNum}: ${origLines[lineIdx]}`;
  };

  if (origLines.length <= 220) {
    return origLines.map((_, idx) => formatLine(idx)).join('\n');
  }

  const parts: string[] = [];
  const preambleEnd = Math.min(25, origLines.length);
  for (let i = 0; i < preambleEnd; i += 1) {
    parts.push(formatLine(i));
  }

  const winStart = Math.max(preambleEnd, targetLine - 50 - 1);
  const winEnd = Math.min(origLines.length, targetLine + 50);
  if (winStart > preambleEnd) {
    parts.push(`... (${winStart - preambleEnd} lines omitted) ...`);
  }
  for (let i = winStart; i < winEnd; i += 1) {
    parts.push(formatLine(i));
  }
  if (winEnd < origLines.length) {
    parts.push(`... (${origLines.length - winEnd} trailing lines omitted) ...`);
  }
  return parts.join('\n');
}

/**
 * Extracts separate contiguous diff hunks between `origLines` and `candLines` using trimmed LCS,
 * so unrelated changes far from `targetLine` can be discarded.
 */
function extractChangedHunks(origLines: string[], candLines: string[]): LineDiffHunk[] {
  let prefix = 0;
  while (
    prefix < origLines.length &&
    prefix < candLines.length &&
    origLines[prefix] === candLines[prefix]
  ) {
    prefix += 1;
  }

  let origSuffix = origLines.length;
  let candSuffix = candLines.length;
  while (
    origSuffix > prefix &&
    candSuffix > prefix &&
    origLines[origSuffix - 1] === candLines[candSuffix - 1]
  ) {
    origSuffix -= 1;
    candSuffix -= 1;
  }

  const a = origLines.slice(prefix, origSuffix);
  const b = candLines.slice(prefix, candSuffix);
  const m = a.length;
  const n = b.length;

  if (m === 0 && n === 0) return [];

  if (m * n > 250000) {
    return [
      {
        origStart: prefix + 1,
        origEndExcl: origSuffix,
        replacementLines: b,
      },
    ];
  }

  const dp: Uint32Array[] = Array.from({ length: m + 1 }, () => new Uint32Array(n + 1));
  for (let i = m - 1; i >= 0; i -= 1) {
    for (let j = n - 1; j >= 0; j -= 1) {
      if (a[i] === b[j]) {
        dp[i][j] = dp[i + 1][j + 1] + 1;
      } else {
        dp[i][j] = Math.max(dp[i + 1][j], dp[i][j + 1]);
      }
    }
  }

  const hunks: LineDiffHunk[] = [];
  let i = 0;
  let j = 0;
  let activeHunkOrigStart: number | null = null;
  let activeOrigEnd = 0;
  let activeRep: string[] = [];

  const flushHunk = () => {
    if (activeHunkOrigStart !== null) {
      hunks.push({
        origStart: activeHunkOrigStart,
        origEndExcl: activeOrigEnd,
        replacementLines: activeRep,
      });
      activeHunkOrigStart = null;
      activeOrigEnd = 0;
      activeRep = [];
    }
  };

  while (i < m || j < n) {
    if (i < m && j < n && a[i] === b[j]) {
      flushHunk();
      i += 1;
      j += 1;
    } else if (j < n && (i === m || dp[i][j + 1] >= dp[i + 1][j])) {
      if (activeHunkOrigStart === null) {
        activeHunkOrigStart = prefix + i + 1;
        activeOrigEnd = prefix + i;
      }
      activeRep.push(b[j]);
      j += 1;
    } else if (i < m) {
      if (activeHunkOrigStart === null) {
        activeHunkOrigStart = prefix + i + 1;
      }
      activeOrigEnd = prefix + i + 1;
      i += 1;
    }
  }
  flushHunk();

  return hunks;
}

function hunkDistanceToLine(hunk: LineDiffHunk, targetLine: number): number {
  const start = hunk.origStart;
  const end = Math.max(hunk.origStart, hunk.origEndExcl);
  if (targetLine >= start && targetLine <= end) return 0;
  return Math.min(Math.abs(targetLine - start), Math.abs(targetLine - end));
}

function enforceSingleHunkNearTarget(
  origSource: string,
  candSource: string,
  targetLine: number,
): string {
  const origLines = normalizeNewlines(origSource).split('\n');
  const candLines = normalizeNewlines(candSource).split('\n');
  const hunks = extractChangedHunks(origLines, candLines);
  if (hunks.length === 0) return origSource;

  let chosen = hunks[0];
  let bestDist = hunkDistanceToLine(chosen, targetLine);
  for (let i = 1; i < hunks.length; i += 1) {
    const dist = hunkDistanceToLine(hunks[i], targetLine);
    if (dist < bestDist) {
      chosen = hunks[i];
      bestDist = dist;
    }
  }

  const nextLines = [
    ...origLines.slice(0, chosen.origStart - 1),
    ...chosen.replacementLines,
    ...origLines.slice(chosen.origEndExcl),
  ];
  return nextLines.join('\n');
}

/** Repairs ONLY the single reported issue at targetLine inside a LaTeX buffer. */
export async function fixLatexWithAi(
  provider: AiCompletionProvider,
  input: LatexFixInput,
): Promise<LatexFixOutput> {
  const normalizedOrig = normalizeNewlines(input.latexSource);
  const origLines = normalizedOrig.split('\n');
  const targetLine = Math.max(1, Math.min(origLines.length, Number(input.targetLine) || 1));

  const { data, model, latencyMs } = await provider.completeJson<{
    startLine?: number;
    endLine?: number;
    replacement?: string;
    fixedSource?: string;
    explanation?: string;
    summary?: string;
  }>({
    userId: input.userId,
    endpoint: 'fix-latex',
    model: input.model,
    systemPrompt: [
      'You are a surgical LaTeX resume compiler engineer.',
      'STRICT SINGLE-ERROR SCOPE: Fix ONLY the single error or warning described in `issueTitle` and `issueDescription` at `targetLine`.',
      'DO NOT fix, edit, clean up, or reformat ANY other errors, warnings, unescaped symbols, or typos on ANY OTHER lines in the file — even if you clearly notice other bugs elsewhere in the buffer! The user will fix other issues individually.',
      'Even if `targetLine` itself has two separate issues, repair ONLY the one named in `issueTitle` and preserve all other content/facts verbatim.',
      'Return strict JSON with keys:',
      '"startLine" (1-based integer start line to replace, normally equal to targetLine),',
      '"endLine" (1-based inclusive integer end line to replace, normally equal to targetLine),',
      '"replacement" (exact replacement text for ONLY lines startLine..endLine, without line numbers or ">>> " prefix),',
      '"summary" (short 4-8 word headline),',
      '"explanation" (1 concise sentence).',
    ].join(' '),
    userPrompt: JSON.stringify({
      filePath: input.filePath,
      targetLine,
      targetLineText: origLines[targetLine - 1] ?? '',
      issueTitle: input.issueTitle,
      issueDescription: input.issueDescription,
      numberedLatex: buildNumberedLatexView(origLines, targetLine),
    }),
    maxTokens: 2000,
  });

  let candidateSource: string | null = null;

  if (
    typeof data.startLine === 'number' &&
    typeof data.endLine === 'number' &&
    typeof data.replacement === 'string'
  ) {
    const safeStart = Math.max(1, Math.min(origLines.length, Math.round(data.startLine)));
    const safeEnd = Math.max(safeStart, Math.min(origLines.length, Math.round(data.endLine)));
    const cleanReplacementLines = normalizeNewlines(data.replacement)
      .split('\n')
      .map((line) => line.replace(/^(?:>>>\s+)?\d+:\s/, ''));
    candidateSource = [
      ...origLines.slice(0, safeStart - 1),
      ...cleanReplacementLines,
      ...origLines.slice(safeEnd),
    ].join('\n');
  } else if (typeof data.fixedSource === 'string' && data.fixedSource.trim()) {
    candidateSource = data.fixedSource;
  }

  if (!candidateSource) {
    throw new AppError(502, 'GROQ_INVALID_LATEX_FIX', 'Groq did not return a valid LaTeX fix.');
  }

  const surgicalSource = enforceSingleHunkNearTarget(normalizedOrig, candidateSource, targetLine);

  return {
    mode: 'live',
    provider: provider.id,
    model,
    fixedSource: surgicalSource,
    summary: data.summary || input.issueTitle,
    explanation: data.explanation || 'Repaired the selected LaTeX issue via Groq AI.',
    latencyMs,
  };
}
