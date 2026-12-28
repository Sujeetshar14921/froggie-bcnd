import assert from 'node:assert/strict';
import type { AddressInfo } from 'node:net';
import test from 'node:test';
import zlib from 'node:zlib';

process.env.NODE_ENV = 'test';

const { createApp } = await import('../src/app.js');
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

test('HTTP POST /api/latex/compile compiles PDF for guests and GET /templates/:id/preview.pdf returns PDF', async () => {
  const app = createApp();
  const server = await new Promise<ReturnType<typeof app.listen>>((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const addr = server.address() as AddressInfo;
  const baseUrl = `http://127.0.0.1:${addr.port}`;

  try {
    const badRes = await fetch(`${baseUrl}/api/latex/compile`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({}),
    });
    assert.equal(badRes.status, 400);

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
    assert.equal(compileRes.status, 200);
    const compileJson = (await compileRes.json()) as {
      success: boolean;
      engine: string;
      pdfBase64?: string;
    };
    assert.equal(compileJson.success, true);
    assert.equal(compileJson.engine, 'tectonic');
    assert.ok(compileJson.pdfBase64);
    assert.equal(
      Buffer.from(compileJson.pdfBase64, 'base64').subarray(0, 5).toString('latin1'),
      '%PDF-',
    );

    const previewRes = await fetch(`${baseUrl}/templates/classic/preview.pdf`);
    assert.equal(previewRes.status, 200);
    assert.equal(previewRes.headers.get('content-type'), 'application/pdf');
    const previewBytes = Buffer.from(await previewRes.arrayBuffer());
    assert.equal(previewBytes.subarray(0, 5).toString('latin1'), '%PDF-');
  } finally {
    await new Promise<void>((resolve, reject) => {
      server.close((err) => (err ? reject(err) : resolve()));
    });
  }
});
