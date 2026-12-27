import { execFile } from 'node:child_process';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { promisify } from 'node:util';
import { Router } from 'express';
import { z } from 'zod';
import { env } from '../config/env.js';
import { requireAuth } from '../middleware/auth.js';
import { asyncHandler } from '../middleware/errorHandler.js';
import { uploadEndpointLimiter } from '../middleware/rateLimiter.js';

import { getEntryFileBasename, RESUME_ENTRY_FILE } from '../types/domain.js';

const execFileAsync = promisify(execFile);

export const latexRouter = Router();
latexRouter.use(requireAuth, uploadEndpointLimiter);

const compileBodySchema = z.object({
  source: z.string().min(1, 'LaTeX source is required.'),
  template: z.string().optional(),
  entryFile: z.string().trim().optional(),
  returnPdf: z.boolean().optional().default(false),
});

function validateLatexDiagnostics(source: string, entryLabel = RESUME_ENTRY_FILE) {
  const normalized = source.replace(/\r\n?/g, '\n');
  const lines = normalized.split('\n');
  const hasBeginDoc = /\\begin\{document\}/.test(normalized);
  const hasEndDoc = /\\end\{document\}/.test(normalized);

  let startLine = 0;
  if (hasBeginDoc) {
    const idx = lines.findIndex((l) => /\\begin\{document\}/.test(l));
    if (idx >= 0) startLine = idx;
  }

  const stack: Array<{ line: number; context: string }> = [];
  let skippedBlock: 'iffalse' | 'verbatim' | 'comment' | null = null;
  for (let i = startLine; i < lines.length; i += 1) {
    const line = lines[i];
    const cleanLine = line.replace(/(?<!\\)%.*$/, '');
    if (skippedBlock === 'iffalse') {
      if (/\\fi(?![a-zA-Z])/.test(cleanLine)) skippedBlock = null;
      continue;
    }
    if (skippedBlock === 'verbatim') {
      if (/\\end\{verbatim\*?\}/.test(cleanLine)) skippedBlock = null;
      continue;
    }
    if (skippedBlock === 'comment') {
      if (/\\end\{comment\}/.test(cleanLine)) skippedBlock = null;
      continue;
    }
    if (/^\s*\\iffalse(?![a-zA-Z])/.test(cleanLine) && !/\\fi(?![a-zA-Z])/.test(cleanLine)) {
      skippedBlock = 'iffalse';
      continue;
    }
    if (/\\begin\{verbatim\*?\}/.test(cleanLine) && !/\\end\{verbatim\*?\}/.test(cleanLine)) {
      skippedBlock = 'verbatim';
      continue;
    }
    if (/\\begin\{comment\}/.test(cleanLine) && !/\\end\{comment\}/.test(cleanLine)) {
      skippedBlock = 'comment';
      continue;
    }

    for (let c = 0; c < line.length; c += 1) {
      if (line.startsWith('\\verb', c) && c + 5 < line.length && !/[a-zA-Z]/.test(line[c + 5])) {
        const delim = line[c + 5];
        const endVerb = line.indexOf(delim, c + 6);
        if (endVerb > c + 5) {
          c = endVerb;
          continue;
        }
      }
      const ch = line[c];
      let slashCount = 0;
      for (let k = c - 1; k >= 0 && line[k] === '\\'; k -= 1) slashCount += 1;
      if (slashCount % 2 === 1) continue;
      if (ch === '%') {
        if (/\\(?:href|url|nolinkurl)(?:\[[^\]]*\])?\{[^}]*$/.test(line.slice(0, c))) {
          continue;
        }
        break;
      }
      if (ch === '{') {
        stack.push({ line: i + 1, context: line.trim() });
      } else if (ch === '}') {
        if (stack.length === 0) {
          const fixed = [...lines];
          fixed[i] = line.slice(0, c) + line.slice(c + 1);
          return {
            line: i + 1,
            title: `Line ${i + 1}: Unexpected closing brace '}'`,
            suggestion: `Remove the extra '}' on line ${i + 1}.`,
            fixedSource: fixed.join('\n'),
          };
        }
        stack.pop();
      }
    }
  }

  if (stack.length > 0) {
    const unclosed = stack[stack.length - 1];
    const fixed = [...lines];
    fixed[unclosed.line - 1] = `${fixed[unclosed.line - 1]}}`;
    return {
      line: unclosed.line,
      title: `Line ${unclosed.line}: Missing closing brace '}'`,
      suggestion: `Close the brace opened on line ${unclosed.line}.`,
      fixedSource: fixed.join('\n'),
    };
  }

  if (hasBeginDoc && !hasEndDoc) {
    return {
      line: lines.length,
      title: `Line ${lines.length}: Missing \\end{document}`,
      suggestion: `Append \\end{document} at the end of ${entryLabel}.`,
      fixedSource: `${normalized.trimEnd()}\n\\end{document}`,
    };
  }

  return null;
}

latexRouter.post(
  '/compile',
  asyncHandler(async (req, res) => {
    const parsed = compileBodySchema.parse(req.body);
    const entryBasename = getEntryFileBasename(parsed.entryFile);
    const safeTexName = /\.tex$/i.test(entryBasename) ? entryBasename : RESUME_ENTRY_FILE;
    const pdfBaseName = safeTexName.replace(/\.tex$/i, '.pdf');
    const started = Date.now();
    const latexBin = env.LATEX_BIN.trim();

    // If a server TeX binary (tectonic or pdflatex) is explicitly configured, run sandboxed compile
    if (latexBin) {
      const workDir = await fs.mkdtemp(path.join(os.tmpdir(), 'froggie-tex-'));
      try {
        const texFile = path.join(workDir, safeTexName);
        await fs.writeFile(texFile, parsed.source, 'utf8');

        const isTectonic = path.basename(latexBin).toLowerCase().includes('tectonic');
        const args = isTectonic
          ? ['--outdir', workDir, texFile]
          : ['-interaction=nonstopmode', '-halt-on-error', '-no-shell-escape', `-output-directory=${workDir}`, texFile];

        try {
          await execFileAsync(latexBin, args, { timeout: 15000, maxBuffer: 2 * 1024 * 1024 });
          const pdfPath = path.join(workDir, pdfBaseName);
          const pdfBytes = await fs.readFile(pdfPath).catch(() => null);
          res.json({
            success: true,
            durationMs: Math.max(1, Date.now() - started),
            compiledAt: new Date().toISOString(),
            diagnostic: null,
            engine: isTectonic ? 'tectonic' : 'pdflatex',
            ...(parsed.returnPdf && pdfBytes ? { pdfBase64: pdfBytes.toString('base64') } : {}),
          });
          return;
        } catch (compileErr) {
          const stderr =
            compileErr && typeof compileErr === 'object' && 'stdout' in compileErr
              ? String((compileErr as { stdout?: unknown }).stdout ?? '')
              : '';
          const lineMatch = stderr.match(/l\.(\d+)/);
          const diag = validateLatexDiagnostics(parsed.source, safeTexName) ?? {
            line: lineMatch ? Number(lineMatch[1]) : 1,
            title: 'LaTeX Compiler Error',
            suggestion: stderr.split('\n').find((l) => l.startsWith('!')) ?? `Check syntax in ${safeTexName}.`,
            fixedSource: parsed.source,
          };
          res.json({
            success: false,
            durationMs: Math.max(1, Date.now() - started),
            compiledAt: new Date().toISOString(),
            diagnostic: diag,
            engine: isTectonic ? 'tectonic' : 'pdflatex',
          });
          return;
        }
      } finally {
        await fs.rm(workDir, { recursive: true, force: true }).catch(() => {});
      }
    }

    const diagnostic = validateLatexDiagnostics(parsed.source, safeTexName);
    res.json({
      success: diagnostic === null,
      durationMs: Math.max(1, Date.now() - started),
      compiledAt: new Date().toISOString(),
      diagnostic,
      engine: 'validator',
    });
  }),
);
