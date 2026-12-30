import assert from 'node:assert/strict';
import type { AddressInfo } from 'node:net';
import test from 'node:test';
import zlib from 'node:zlib';

process.env.NODE_ENV = 'test';

const { createApp } = await import('../src/app.js');
const { getAllBuiltInTemplates } = await import('../src/data/defaultTemplates.js');
const { mapTemplateRow } = await import('../src/routes/templates.routes.js');
const { resolveBuiltInTemplateDocumentKind } = await import('../src/types/domain.js');
const {
  compileLatexProject,
  parseTexCompilerError,
  sanitizeProjectRelativePath,
} = await import('../src/services/latexCompiler.js');

function crc32(buf: Buffer): number {
  let crc = 0xffffffff;
  for (let i = 0; i < buf.length; i += 1) {
    crc ^= buf[i];
    for (let j = 0; j < 8; j += 1) {
      crc = crc & 1 ? 0xedb88320 ^ (crc >>> 1) : crc >>> 1;
    }
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function pngChunk(type: string, data: Buffer): Buffer {
  const typeBuf = Buffer.from(type, 'ascii');
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length, 0);
  const crcBuf = Buffer.alloc(4);
  crcBuf.writeUInt32BE(crc32(Buffer.concat([typeBuf, data])), 0);
  return Buffer.concat([len, typeBuf, data, crcBuf]);
}

function makeValidPngDataUrl(): string {
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(2, 0); // width = 2
  ihdr.writeUInt32BE(2, 4); // height = 2
  ihdr[8] = 8; // bit depth
  ihdr[9] = 2; // RGB
  // 2 rows, each 1 filter byte (0) + 6 RGB bytes
  const rawRows = Buffer.from([
    0, 5, 150, 105, 5, 150, 105,
    0, 5, 150, 105, 5, 150, 105,
  ]);
  const idat = zlib.deflateSync(rawRows);
  const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  const png = Buffer.concat([sig, pngChunk('IHDR', ihdr), pngChunk('IDAT', idat), pngChunk('IEND', Buffer.alloc(0))]);
  return `data:image/png;base64,${png.toString('base64')}`;
}

const TINY_PNG_DATA_URL = makeValidPngDataUrl();

test('sanitizeProjectRelativePath blocks path traversal and normalizes relative paths', () => {
  assert.equal(sanitizeProjectRelativePath('sections/experience.tex'), 'sections/experience.tex');
  assert.equal(sanitizeProjectRelativePath('./assets\\avatar.png'), 'assets/avatar.png');
  assert.equal(sanitizeProjectRelativePath('../etc/passwd'), null);
  assert.equal(sanitizeProjectRelativePath('sections/../../secret.tex'), null);
  assert.equal(sanitizeProjectRelativePath('C:\\Windows\\win.ini'), null);
  assert.equal(sanitizeProjectRelativePath('bad\0.tex'), null);
});

test('compileLatexProject compiles modular Overleaf-style .cls + .tex + PNG image via Tectonic', async () => {
  const result = await compileLatexProject({
    entryFile: 'main.tex',
    returnPdf: true,
    files: [
      {
        path: 'customcv.cls',
        content: [
          '\\NeedsTeXFormat{LaTeX2e}',
          '\\ProvidesClass{customcv}[2026/01/01 Custom CV Class]',
          '\\LoadClass[10pt,a4paper]{article}',
          '\\RequirePackage[margin=0.6in]{geometry}',
          '\\RequirePackage{graphicx}',
          '\\RequirePackage{hyperref}',
          '\\newcommand{\\cvtag}[1]{\\textbf{[#1]}}',
        ].join('\n'),
      },
      {
        path: 'main.tex',
        content: [
          '\\documentclass{customcv}',
          '\\graphicspath{{./}{assets/}}',
          '\\begin{document}',
          '\\cvtag{Froggie TeX} \\href{https://froggie.site}{Visit Froggie}',
          '\\includegraphics[width=1cm]{assets/avatar.png}',
          '\\input{sections/exp}',
          '\\end{document}',
        ].join('\n'),
      },
      {
        path: 'sections/exp.tex',
        content: '\\section*{Experience}\nBuilt real PDF engine.',
      },
      {
        path: 'assets/avatar.png',
        content: TINY_PNG_DATA_URL,
      },
    ],
  });

  assert.equal(result.success, true, result.diagnostic?.title ?? result.log);
  assert.equal(result.engine, 'tectonic');
  assert.equal(result.diagnostic, null);
  assert.ok(result.pageCount && result.pageCount >= 1);
  assert.ok(result.pdfBuffer && result.pdfBuffer.subarray(0, 5).toString('latin1') === '%PDF-');
  assert.ok(result.pdfBase64 && result.pdfBase64.length > 500);
});

test('compileLatexProject and parseTexCompilerError pinpoint errors in modular .tex files', async () => {
  const failResult = await compileLatexProject({
    entryFile: 'resume.tex',
    returnPdf: false,
    files: [
      {
        path: 'resume.tex',
        content: [
          '\\documentclass[10pt,a4paper]{article}',
          '\\begin{document}',
          '\\input{sections/broken}',
          '\\end{document}',
        ].join('\n'),
      },
      {
        path: 'sections/broken.tex',
        content: [
          '\\section*{Summary}',
          'Line 2 is clean.',
          'Line 3 has \\nonexistentLatexCmdHere which fails.',
        ].join('\n'),
      },
    ],
  });

  assert.equal(failResult.success, false);
  assert.ok(failResult.diagnostic);
  assert.equal(failResult.diagnostic.filePath, 'sections/broken.tex');
  assert.equal(failResult.diagnostic.line, 3);
  assert.match(failResult.diagnostic.title, /Undefined control sequence/i);

  const syntheticDiag = parseTexCompilerError({
    rawOutput: 'error: sections/broken.tex:7: Undefined control sequence',
    defaultFilePath: 'resume.tex',
    projectFiles: [
      { path: 'resume.tex', content: '' },
      { path: 'sections/broken.tex', content: 'a\nb\nc\nd\ne\nf\ng' },
    ],
    fallbackSource: '',
  });
  assert.equal(syntheticDiag.filePath, 'sections/broken.tex');
  assert.equal(syntheticDiag.line, 7);
});

test('HTTP POST /api/latex/compile and GET /templates/:id/preview.pdf reject unauthenticated callers with 401', async () => {
  const app = createApp();
  const server = await new Promise<ReturnType<typeof app.listen>>((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const addr = server.address() as AddressInfo;
  const baseUrl = `http://127.0.0.1:${addr.port}`;

  try {
    const compileRes = await fetch(`${baseUrl}/api/latex/compile`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        entryFile: 'resume.tex',
        returnPdf: true,
        files: [
          {
            path: 'resume.tex',
            content:
              '\\documentclass[10pt,a4paper]{article}\n\\begin{document}\nFroggie API PDF Test\n\\end{document}',
          },
        ],
      }),
    });
    assert.equal(compileRes.status, 401);
    const compileJson = (await compileRes.json()) as { error: string };
    assert.equal(compileJson.error, 'UNAUTHORIZED');

    const previewRes = await fetch(`${baseUrl}/templates/classic/preview.pdf`);
    assert.equal(previewRes.status, 401);
    const previewJson = (await previewRes.json()) as { error: string };
    assert.equal(previewJson.error, 'UNAUTHORIZED');
  } finally {
    await new Promise<void>((resolve, reject) => {
      server.close((err) => (err ? reject(err) : resolve()));
    });
  }
});

test('getAllBuiltInTemplates exposes 92 main.tex templates across 7 categories and compiles extended document kinds cleanly', async () => {
  const all = getAllBuiltInTemplates();
  assert.equal(all.length, 92);
  const uniqueIds = new Set(all.map((t) => t.id));
  assert.equal(uniqueIds.size, 92);

  const byKind = new Map<string, number>();
  for (const tpl of all) {
    assert.equal(tpl.entry_file, 'main.tex', `${tpl.id} must use main.tex as entry_file`);
    assert.equal(
      tpl.thumbnail_url,
      null,
      `${tpl.id} should render real live PDF preview instead of missing static PNG path`,
    );
    assert.ok(
      tpl.files.some((f) => f.path === 'main.tex'),
      `${tpl.id} files array must include main.tex`,
    );
    const kind = resolveBuiltInTemplateDocumentKind({
      id: tpl.id,
      category: tpl.category,
      entryFile: tpl.entry_file,
      documentKind: tpl.document_kind,
    });
    byKind.set(kind, (byKind.get(kind) ?? 0) + 1);
  }
  assert.equal(byKind.get('resume'), 20);
  assert.equal(byKind.get('cover-letter'), 10);
  assert.equal(byKind.get('research-paper'), 15);
  assert.equal(byKind.get('book'), 15);
  assert.equal(byKind.get('academic'), 15);
  assert.equal(byKind.get('presentation'), 15);
  assert.equal(byKind.get('certificate'), 2);

  for (const sampleId of [
    'rp-ieee-two-col',
    'bk-oreilly-systems',
    'ac-phd-dissertation',
    'pr-metropolis-slate',
    'ct-emerald-excellence',
    'ct-royal-completion',
  ]) {
    const tpl = all.find((t) => t.id === sampleId);
    assert.ok(tpl, `Missing template ${sampleId}`);
    const compiled = await compileLatexProject({
      files: tpl.files,
      entryFile: tpl.entry_file,
      returnPdf: true,
    });
    assert.equal(compiled.success, true, `${sampleId}: ${compiled.diagnostic?.title ?? compiled.log}`);
    assert.ok(
      compiled.pdfBuffer && compiled.pdfBuffer.subarray(0, 5).toString('latin1') === '%PDF-',
      `${sampleId} did not output PDF bytes`,
    );
  }

  const sanitizedLegacyRow = mapTemplateRow({
    id: 'classic',
    name: 'Classic',
    description: null,
    category: 'Simple & ATS',
    thumbnail_url: '/template-thumbs/classic.png',
    tex_source: null,
    files: [],
    entry_file: 'main.tex',
    folders: [],
    accent_hex: '#171D16',
    supports_photo: false,
    is_published: true,
    updated_at: null,
  });
  assert.equal(sanitizedLegacyRow.thumbnailUrl, undefined);

  const validHttpRow = mapTemplateRow({
    id: 'custom-thumb',
    name: 'Custom',
    description: null,
    category: 'Simple & ATS',
    thumbnail_url: 'https://cdn.example.com/thumb.png',
    tex_source: null,
    files: [],
    entry_file: 'main.tex',
    folders: [],
    accent_hex: '#171D16',
    supports_photo: false,
    is_published: true,
    updated_at: null,
  });
  assert.equal(validHttpRow.thumbnailUrl, 'https://cdn.example.com/thumb.png');

  const directDbPaperRow = mapTemplateRow({
    id: 'custom-neuro-paper',
    name: 'Neuroscience Journal Paper',
    description: null,
    category: 'Research Papers',
    document_kind: 'resume',
    thumbnail_url: null,
    tex_source: '\\documentclass{article}\n\\begin{document}\n\\begin{abstract}Hello\\end{abstract}\n\\end{document}',
    files: null,
    entry_file: 'main.tex',
    folders: [],
    accent_hex: '#1E3A5F',
    supports_photo: false,
    is_published: true,
    updated_at: '2026-12-31T00:00:00Z',
  });
  assert.equal(directDbPaperRow.documentKind, 'research-paper');
  assert.equal(directDbPaperRow.files?.[0]?.path, 'main.tex');

  const directDbCustomEntryRow = mapTemplateRow({
    id: 'custom-deck',
    name: 'Custom Keynotes',
    description: null,
    category: 'Presentations',
    document_kind: 'resume',
    thumbnail_url: null,
    tex_source: null,
    files: [{ path: 'slides/deck.tex', content: '\\documentclass{beamer}\\begin{document}\\begin{frame}Hi\\end{frame}\\end{document}' }],
    entry_file: 'main.tex',
    folders: [],
    accent_hex: '#0F172A',
    supports_photo: false,
    is_published: true,
    updated_at: null,
  });
  assert.equal(directDbCustomEntryRow.documentKind, 'presentation');
  assert.equal(directDbCustomEntryRow.entryFile, 'slides/deck.tex');
  assert.deepEqual(directDbCustomEntryRow.folders, ['slides']);
});
