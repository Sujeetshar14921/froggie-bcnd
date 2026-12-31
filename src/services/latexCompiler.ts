import { execFile } from 'node:child_process';
import { constants as fsConstants } from 'node:fs';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';
import { env } from '../config/env.js';
import { MAIN_ENTRY_FILE, type ProjectFile } from '../types/domain.js';

const execFileAsync = promisify(execFile);

const BACKEND_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const BUNDLED_TECTONIC_NAME = process.platform === 'win32' ? 'tectonic.exe' : 'tectonic';
const BUNDLED_TECTONIC_PATH = path.join(BACKEND_ROOT, '.bin', BUNDLED_TECTONIC_NAME);
const LOCAL_TECTONIC_CACHE_DIR = path.join(
  BACKEND_ROOT,
  '.tex-cache',
  'TectonicProject',
  'Tectonic',
  'cache',
);

export type TexEngineKind = 'tectonic' | 'xelatex' | 'pdflatex' | 'lualatex';

export interface LatexCompileDiagnostic {
  line: number;
  filePath?: string;
  title: string;
  suggestion: string;
  fixedSource: string;
  logSnippet?: string;
}

export interface CompileLatexProjectInput {
  source?: string;
  files?: ProjectFile[];
  entryFile?: string;
  template?: string;
  returnPdf?: boolean;
}

export interface CompileLatexProjectResult {
  success: boolean;
  durationMs: number;
  compiledAt: string;
  engine: TexEngineKind | 'unavailable';
  diagnostic: LatexCompileDiagnostic | null;
  log: string;
  pageCount?: number;
  pdfBuffer?: Buffer;
  pdfBase64?: string;
}

interface ResolvedTexBinary {
  command: string;
  engine: TexEngineKind;
}

let cachedBinaryPromise: Promise<ResolvedTexBinary | null> | null = null;

function inferEngineKind(binPath: string): TexEngineKind {
  const base = path.basename(binPath).toLowerCase();
  if (base.includes('tectonic')) return 'tectonic';
  if (base.includes('xelatex')) return 'xelatex';
  if (base.includes('lualatex')) return 'lualatex';
  return 'pdflatex';
}

async function isExecutableAvailable(target: string): Promise<boolean> {
  if (!target.trim()) return false;
  if (path.isAbsolute(target) || target.includes('/') || target.includes('\\')) {
    try {
      await fs.access(target, process.platform === 'win32' ? fsConstants.F_OK : fsConstants.X_OK);
      return true;
    } catch {
      return false;
    }
  }
  try {
    const checkCmd = process.platform === 'win32' ? 'where.exe' : 'which';
    await execFileAsync(checkCmd, [target], { timeout: 3000 });
    return true;
  } catch {
    return false;
  }
}

export async function resolveLatexBinary(forceRefresh = false): Promise<ResolvedTexBinary | null> {
  if (forceRefresh) cachedBinaryPromise = null;
  if (cachedBinaryPromise) return cachedBinaryPromise;

  cachedBinaryPromise = (async () => {
    const configured = env.LATEX_BIN.trim();
    if (configured) {
      if (await isExecutableAvailable(configured)) {
        return { command: configured, engine: inferEngineKind(configured) };
      }
      return { command: configured, engine: inferEngineKind(configured) };
    }

    const candidates: string[] = [
      BUNDLED_TECTONIC_PATH,
      'tectonic',
      'xelatex',
      'pdflatex',
      'lualatex',
    ];

    if (process.platform === 'win32' && process.env.LOCALAPPDATA) {
      candidates.push(path.join(process.env.LOCALAPPDATA, 'Programs', 'Tectonic', 'tectonic.exe'));
    }

    for (const candidate of candidates) {
      if (await isExecutableAvailable(candidate)) {
        return { command: candidate, engine: inferEngineKind(candidate) };
      }
    }

    return null;
  })();

  return cachedBinaryPromise;
}

export function resetCachedLatexBinaryForTests(): void {
  cachedBinaryPromise = null;
}

export function sanitizeProjectRelativePath(rawPath: string): string | null {
  const clean = rawPath
    .trim()
    .replace(/\\/g, '/')
    .replace(/^\.\/+/, '')
    .replace(/^\/+|\/+$/g, '')
    .replace(/\/{2,}/g, '/');

  if (!clean || clean.includes('\0') || /^[a-zA-Z]:/.test(clean)) {
    return null;
  }
  const parts = clean.split('/');
  if (parts.some((seg) => !seg || seg === '.' || seg === '..')) {
    return null;
  }
  return clean;
}

function decodeImageDataUrl(content: string): Buffer | null {
  const match = content.match(/^data:image\/[a-zA-Z0-9.+-]+;base64,([\s\S]+)$/);
  if (!match) return null;
  const cleanedB64 = match[1].replace(/\s+/g, '');
  if (!cleanedB64) return null;
  return Buffer.from(cleanedB64, 'base64');
}

function countPdfPagesHeuristic(pdfBuffer: Buffer): number {
  const latin = pdfBuffer.toString('latin1');
  const pageMatches = latin.match(/\/Type\s*\/Page\b(?!s)/g);
  if (pageMatches && pageMatches.length > 0) {
    return pageMatches.length;
  }
  const counts = Array.from(latin.matchAll(/\/Type\s*\/Pages[\s\S]{0,160}?\/Count\s+(\d+)/g)).map(
    (m) => Number(m[1]),
  );
  const maxCount = counts.length > 0 ? Math.max(...counts) : 1;
  return Number.isFinite(maxCount) && maxCount > 0 ? maxCount : 1;
}

export function validateLatexDiagnostics(
  source: string,
  entryLabel = MAIN_ENTRY_FILE,
): LatexCompileDiagnostic | null {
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
            filePath: entryLabel,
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
      filePath: entryLabel,
      title: `Line ${unclosed.line}: Missing closing brace '}'`,
      suggestion: `Close the brace opened on line ${unclosed.line}.`,
      fixedSource: fixed.join('\n'),
    };
  }

  if (hasBeginDoc && !hasEndDoc) {
    return {
      line: lines.length,
      filePath: entryLabel,
      title: `Line ${lines.length}: Missing \\end{document}`,
      suggestion: `Append \\end{document} at the end of ${entryLabel}.`,
      fixedSource: `${normalized.trimEnd()}\n\\end{document}`,
    };
  }

  return null;
}

export function parseTexCompilerError(options: {
  rawOutput: string;
  defaultFilePath: string;
  projectFiles: ProjectFile[];
  fallbackSource: string;
}): LatexCompileDiagnostic {
  const output = options.rawOutput.replace(/\r\n?/g, '\n');
  const knownPaths = new Set(
    options.projectFiles.map((f) => sanitizeProjectRelativePath(f.path) ?? f.path),
  );

  const matchKnownPath = (rawRef: string): string | undefined => {
    const normalized = sanitizeProjectRelativePath(rawRef);
    if (!normalized) return undefined;
    const withTex = /\.(?:tex|cls|sty|ltx|bib)$/i.test(normalized)
      ? normalized
      : `${normalized}.tex`;
    for (const candidate of [normalized, withTex]) {
      if (knownPaths.has(candidate)) return candidate;
      const base = path.posix.basename(candidate);
      for (const p of knownPaths) {
        if (path.posix.basename(p).toLowerCase() === base.toLowerCase()) return p;
      }
    }
    return undefined;
  };

  let errorFile = options.defaultFilePath;
  let errorLine = 1;
  let primaryMsg = '';

  // Format 1 (Tectonic): "error: bad.tex:4: Undefined control sequence" or "error: ./sections/exp.tex:12: ..."
  const tectonicLineMatch = output.match(
    /^error:\s+(?:\.\/)?([^\n:]+\.(?:tex|cls|sty|ltx|bib)):(\d+):\s*(.+)$/m,
  );
  if (tectonicLineMatch) {
    errorFile = matchKnownPath(tectonicLineMatch[1]) ?? errorFile;
    errorLine = Math.max(1, Number(tectonicLineMatch[2]) || 1);
    primaryMsg = tectonicLineMatch[3].trim();
  }

  // Format 2 (pdflatex -file-line-error / standard TeX): "./sections/exp.tex:12: Emergency stop." or "! Undefined control sequence.\nl.12 ..."
  if (!tectonicLineMatch) {
    const fileLineMatch = output.match(
      /^(?:\.\/)?([^\s:]+\.(?:tex|cls|sty|ltx|bib)):(\d+):\s*(.+)$/m,
    );
    if (fileLineMatch) {
      errorFile = matchKnownPath(fileLineMatch[1]) ?? errorFile;
      errorLine = Math.max(1, Number(fileLineMatch[2]) || 1);
      primaryMsg = fileLineMatch[3].trim();
    }
  }

  const bangMatch = output.match(/^!\s+(.+)$/m);
  const lineNumberMatch = output.match(/^l\.(\d+)\s*(.*)$/m);

  if (!primaryMsg && bangMatch) {
    primaryMsg = bangMatch[1].trim();
  }
  if (!tectonicLineMatch && lineNumberMatch) {
    const parsedLine = Number(lineNumberMatch[1]);
    if (parsedLine > 0) errorLine = parsedLine;
  }

  // Infer opened project file nearest before `! ...` if file wasn't matched directly
  if (errorFile === options.defaultFilePath && bangMatch) {
    const beforeBang = output.slice(0, bangMatch.index ?? output.length);
    const openedRefs = Array.from(beforeBang.matchAll(/\((?:\.\/)?([^\s()]+)/g));
    for (let i = openedRefs.length - 1; i >= 0; i -= 1) {
      const candidate = matchKnownPath(openedRefs[i][1]);
      if (candidate) {
        errorFile = candidate;
        break;
      }
    }
  }

  if (!primaryMsg) {
    const genericError = output.match(/^error:\s+(.+)$/m);
    primaryMsg = genericError?.[1]?.trim() || 'LaTeX compilation error';
  }

  const snippetLines = output
    .split('\n')
    .filter((line) => line.trim().length > 0 && !line.startsWith('note: downloading'))
    .slice(-18);
  const logSnippet = snippetLines.join('\n');

  const targetFileContent =
    options.projectFiles.find(
      (f) => sanitizeProjectRelativePath(f.path) === errorFile,
    )?.content ?? options.fallbackSource;

  const localBraceCheck = validateLatexDiagnostics(targetFileContent, errorFile);
  if (
    localBraceCheck &&
    (/unclosed|brace|File ended|Too many \}'s|Extra \}/i.test(primaryMsg) || !bangMatch)
  ) {
    return {
      ...localBraceCheck,
      filePath: errorFile,
      logSnippet,
    };
  }

  const codeContext = lineNumberMatch?.[2]?.trim();
  const suggestion = codeContext
    ? `${primaryMsg} near "${codeContext}". Review ${errorFile} at line ${errorLine} or use Fix with AI.`
    : `${primaryMsg}. Check ${errorFile} around line ${errorLine} or use Fix with AI.`;

  return {
    line: errorLine,
    filePath: errorFile,
    title: `Line ${errorLine}: ${primaryMsg}`,
    suggestion,
    fixedSource: targetFileContent,
    logSnippet,
  };
}

async function resolveChildEnvForCompiler(engine: TexEngineKind): Promise<NodeJS.ProcessEnv> {
  const childEnv: NodeJS.ProcessEnv = { ...process.env };
  if (engine === 'tectonic' && !childEnv.TECTONIC_CACHE_DIR) {
    try {
      await fs.access(LOCAL_TECTONIC_CACHE_DIR, fsConstants.F_OK);
      childEnv.TECTONIC_CACHE_DIR = LOCAL_TECTONIC_CACHE_DIR;
    } catch {
      // Fallback to Tectonic's OS user cache directory
    }
  }
  return childEnv;
}

const MAX_CONCURRENT_TEX_COMPILES = env.isProduction ? 1 : 2;
let activeTexCompiles = 0;
const texCompileWaiters: Array<() => void> = [];

async function withTexCompilerSlot<T>(task: () => Promise<T>): Promise<T> {
  if (activeTexCompiles >= MAX_CONCURRENT_TEX_COMPILES) {
    await new Promise<void>((resolve) => {
      texCompileWaiters.push(resolve);
    });
  }
  activeTexCompiles += 1;
  try {
    return await task();
  } finally {
    activeTexCompiles -= 1;
    const next = texCompileWaiters.shift();
    if (next) next();
  }
}

export async function compileLatexProject(
  input: CompileLatexProjectInput,
): Promise<CompileLatexProjectResult> {
  return withTexCompilerSlot(() => executeLatexCompile(input));
}

async function executeLatexCompile(
  input: CompileLatexProjectInput,
): Promise<CompileLatexProjectResult> {
  const started = Date.now();
  const normalizedEntry =
    sanitizeProjectRelativePath(input.entryFile || MAIN_ENTRY_FILE) ?? MAIN_ENTRY_FILE;
  const safeEntryFile = /\.tex$/i.test(normalizedEntry) ? normalizedEntry : MAIN_ENTRY_FILE;
  const pdfFileName = path.posix.basename(safeEntryFile).replace(/\.tex$/i, '.pdf');

  const inputFiles: ProjectFile[] = [];
  const seenPaths = new Set<string>();

  for (const file of input.files ?? []) {
    const cleanPath = sanitizeProjectRelativePath(file.path);
    if (!cleanPath || seenPaths.has(cleanPath)) continue;
    seenPaths.add(cleanPath);
    inputFiles.push({ path: cleanPath, content: file.content ?? '' });
  }

  const hasEntryInFiles = inputFiles.some(
    (f) => f.path.toLowerCase() === safeEntryFile.toLowerCase(),
  );
  if (!hasEntryInFiles && input.source?.trim()) {
    inputFiles.unshift({ path: safeEntryFile, content: input.source });
  } else if (input.source?.trim() && inputFiles.length === 0) {
    inputFiles.push({ path: safeEntryFile, content: input.source });
  }

  const fallbackSource =
    inputFiles.find((f) => f.path.toLowerCase() === safeEntryFile.toLowerCase())?.content ??
    input.source ??
    '';

  const resolvedBin = await resolveLatexBinary();
  if (!resolvedBin) {
    return {
      success: false,
      durationMs: Math.max(1, Date.now() - started),
      compiledAt: new Date().toISOString(),
      engine: 'unavailable',
      log: 'No LaTeX compiler binary (tectonic, xelatex, pdflatex, lualatex) found on server.',
      diagnostic: {
        line: 1,
        filePath: safeEntryFile,
        title: 'TeX compiler binary not installed on server',
        suggestion:
          'Install Tectonic or configure LATEX_BIN in backend .env / Dockerfile to enable PDF compilation.',
        fixedSource: fallbackSource,
      },
    };
  }

  const workDir = await fs.mkdtemp(path.join(os.tmpdir(), 'froggie-tex-'));
  try {
    for (const file of inputFiles) {
      const destPath = path.join(workDir, file.path);
      await fs.mkdir(path.dirname(destPath), { recursive: true });
      const imageBytes = decodeImageDataUrl(file.content);
      if (imageBytes) {
        await fs.writeFile(destPath, imageBytes);
      } else {
        await fs.writeFile(destPath, (file.content ?? '').replace(/\r\n?/g, '\n'), 'utf8');
      }
    }

    const entryFullPath = path.join(workDir, safeEntryFile);
    const entryDir = path.dirname(entryFullPath);
    const pdfPath = path.join(entryDir, pdfFileName);
    const logPath = path.join(entryDir, pdfFileName.replace(/\.pdf$/i, '.log'));
    const childEnv = await resolveChildEnvForCompiler(resolvedBin.engine);

    const runCompiler = async (offlineOnly = false) => {
      const args =
        resolvedBin.engine === 'tectonic'
          ? [
              '--untrusted',
              ...(offlineOnly ? ['-C'] : []),
              '--color',
              'never',
              '--keep-logs',
              '-o',
              entryDir,
              entryFullPath,
            ]
          : [
              '-interaction=nonstopmode',
              '-halt-on-error',
              '-no-shell-escape',
              '-file-line-error',
              `-output-directory=${entryDir}`,
              safeEntryFile,
            ];

      return execFileAsync(resolvedBin.command, args, {
        cwd: workDir,
        env: childEnv,
        timeout: 30000,
        maxBuffer: 8 * 1024 * 1024,
      });
    };

    let stdout = '';
    let stderr = '';

    try {
      const execResult = await runCompiler(false);
      stdout = String(execResult.stdout ?? '');
      stderr = String(execResult.stderr ?? '');
    } catch (compileErr) {
      const errStdout =
        compileErr && typeof compileErr === 'object' && 'stdout' in compileErr
          ? String((compileErr as { stdout?: unknown }).stdout ?? '')
          : '';
      const errStderr =
        compileErr && typeof compileErr === 'object' && 'stderr' in compileErr
          ? String((compileErr as { stderr?: unknown }).stderr ?? '')
          : '';
      const combinedErr = `${errStdout}\n${errStderr}`;

      // If Tectonic failed due to transient network DNS inside offline/sandboxed environment with pre-cached bundle, retry with -C
      if (
        resolvedBin.engine === 'tectonic' &&
        childEnv.TECTONIC_CACHE_DIR &&
        /(?:error sending request|Could not resolve|network|dns)/i.test(combinedErr)
      ) {
        try {
          const retryResult = await runCompiler(true);
          stdout = String(retryResult.stdout ?? '');
          stderr = String(retryResult.stderr ?? '');
        } catch (retryErr) {
          const rOut =
            retryErr && typeof retryErr === 'object' && 'stdout' in retryErr
              ? String((retryErr as { stdout?: unknown }).stdout ?? '')
              : '';
          const rErr =
            retryErr && typeof retryErr === 'object' && 'stderr' in retryErr
              ? String((retryErr as { stderr?: unknown }).stderr ?? '')
              : '';
          const fileLog = await fs.readFile(logPath, 'utf8').catch(() => '');
          const rawOutput = `${rOut}\n${rErr}\n${fileLog}`.trim();
          return {
            success: false,
            durationMs: Math.max(1, Date.now() - started),
            compiledAt: new Date().toISOString(),
            engine: resolvedBin.engine,
            log: rawOutput,
            diagnostic: parseTexCompilerError({
              rawOutput,
              defaultFilePath: safeEntryFile,
              projectFiles: inputFiles,
              fallbackSource,
            }),
          };
        }
      } else {
        const fileLog = await fs.readFile(logPath, 'utf8').catch(() => '');
        const errMessage = compileErr instanceof Error ? compileErr.message : '';
        const rawOutput = `${combinedErr}\n${fileLog}\n${errMessage}`.trim();
        return {
          success: false,
          durationMs: Math.max(1, Date.now() - started),
          compiledAt: new Date().toISOString(),
          engine: resolvedBin.engine,
          log: rawOutput,
          diagnostic: parseTexCompilerError({
            rawOutput,
            defaultFilePath: safeEntryFile,
            projectFiles: inputFiles,
            fallbackSource,
          }),
        };
      }
    }

    const pdfBytes = await fs.readFile(pdfPath).catch(() => null);
    const fileLog = await fs.readFile(logPath, 'utf8').catch(() => '');
    const fullLog = `${stdout}\n${stderr}\n${fileLog}`.trim();

    if (!pdfBytes || pdfBytes.length === 0) {
      return {
        success: false,
        durationMs: Math.max(1, Date.now() - started),
        compiledAt: new Date().toISOString(),
        engine: resolvedBin.engine,
        log: fullLog || 'Compiler exited without producing a PDF file.',
        diagnostic: parseTexCompilerError({
          rawOutput: fullLog || 'No pages of output.',
          defaultFilePath: safeEntryFile,
          projectFiles: inputFiles,
          fallbackSource,
        }),
      };
    }

    const pageCount = countPdfPagesHeuristic(pdfBytes);
    return {
      success: true,
      durationMs: Math.max(1, Date.now() - started),
      compiledAt: new Date().toISOString(),
      engine: resolvedBin.engine,
      diagnostic: null,
      log: fullLog,
      pageCount,
      pdfBuffer: pdfBytes,
      ...(input.returnPdf !== false ? { pdfBase64: pdfBytes.toString('base64') } : {}),
    };
  } finally {
    await fs.rm(workDir, { recursive: true, force: true }).catch(() => {});
  }
}
