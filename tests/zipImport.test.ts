import assert from 'node:assert/strict';
import test from 'node:test';
import zlib from 'node:zlib';
import { resolveDocumentKindFromEntryFile } from '../src/types/domain.js';
import { parseLatexZipBuffer } from '../src/utils/zipProjectParser.js';

function crc32(buf: Buffer): number {
  let crc = 0xffffffff;
  for (let i = 0; i < buf.length; i += 1) {
    crc ^= buf[i];
    for (let j = 0; j < 8; j += 1) {
      const mask = -(crc & 1);
      crc = (crc >>> 1) ^ (0xedb88320 & mask);
    }
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function buildZipBuffer(
  entries: Array<{ name: string; content: string | Buffer; method?: 0 | 8 }>,
): Buffer {
  const localParts: Buffer[] = [];
  const cdParts: Buffer[] = [];
  let localOffset = 0;

  for (const entry of entries) {
    const raw = typeof entry.content === 'string' ? Buffer.from(entry.content, 'utf8') : entry.content;
    const method = entry.method ?? 8;
    const compressed = method === 8 ? zlib.deflateRawSync(raw) : raw;
    const nameBytes = Buffer.from(entry.name, 'utf8');
    const checksum = crc32(raw);

    const localHeader = Buffer.alloc(30);
    localHeader.writeUInt32LE(0x04034b50, 0);
    localHeader.writeUInt16LE(20, 4);
    localHeader.writeUInt16LE(0, 6);
    localHeader.writeUInt16LE(method, 8);
    localHeader.writeUInt32LE(checksum, 14);
    localHeader.writeUInt32LE(compressed.length, 18);
    localHeader.writeUInt32LE(raw.length, 22);
    localHeader.writeUInt16LE(nameBytes.length, 26);
    localHeader.writeUInt16LE(0, 28);

    localParts.push(localHeader, nameBytes, compressed);

    const cdHeader = Buffer.alloc(46);
    cdHeader.writeUInt32LE(0x02014b50, 0);
    cdHeader.writeUInt16LE(20, 4);
    cdHeader.writeUInt16LE(20, 6);
    cdHeader.writeUInt16LE(0, 8);
    cdHeader.writeUInt16LE(method, 10);
    cdHeader.writeUInt32LE(checksum, 16);
    cdHeader.writeUInt32LE(compressed.length, 20);
    cdHeader.writeUInt32LE(raw.length, 24);
    cdHeader.writeUInt16LE(nameBytes.length, 28);
    cdHeader.writeUInt32LE(localOffset, 42);

    cdParts.push(cdHeader, nameBytes);
    localOffset += localHeader.length + nameBytes.length + compressed.length;
  }

  const cdBuf = Buffer.concat(cdParts);
  const eocd = Buffer.alloc(22);
  eocd.writeUInt32LE(0x06054b50, 0);
  eocd.writeUInt16LE(entries.length, 8);
  eocd.writeUInt16LE(entries.length, 10);
  eocd.writeUInt32LE(cdBuf.length, 12);
  eocd.writeUInt32LE(localOffset, 16);

  return Buffer.concat([...localParts, cdBuf, eocd]);
}

test('parseLatexZipBuffer unwraps nested wrapper directory and identifies resume.tex', () => {
  const zip = buildZipBuffer([
    {
      name: 'my-cv/resume.tex',
      content: '\\documentclass{article}\n\\begin{document}\n\\input{sections/skills}\n\\end{document}',
      method: 8,
    },
    {
      name: 'my-cv/sections/skills.tex',
      content: '\\section{Skills}\nTypeScript, Node.js',
      method: 0,
    },
    {
      name: '__MACOSX/._resume.tex',
      content: 'junk',
      method: 0,
    },
    {
      name: 'my-cv/resume.aux',
      content: '\\relax',
      method: 0,
    },
  ]);

  const parsed = parseLatexZipBuffer(zip, 'Ananya_Resume_2026.zip');
  assert.equal(parsed.entryFile, 'resume.tex');
  assert.equal(parsed.documentKind, 'resume');
  assert.equal(parsed.title, 'Ananya_Resume_2026');
  assert.ok(parsed.folders.includes('sections'));
  assert.equal(parsed.files.length, 2);
  assert.ok(parsed.files.some((f) => f.path === 'resume.tex'));
  assert.ok(parsed.files.some((f) => f.path === 'sections/skills.tex'));
});

test('parseLatexZipBuffer identifies cover-letter.tex as cover-letter documentKind', () => {
  const zip = buildZipBuffer([
    {
      name: 'bundle/cover-letter.tex',
      content: '\\documentclass{letter}\n\\begin{document}\nDear Hiring Team,\n\\end{document}',
      method: 8,
    },
    {
      name: 'bundle/styles.sty',
      content: '% shared cover styles',
      method: 8,
    },
  ]);

  const parsed = parseLatexZipBuffer(zip, 'Product_Cover_Letter.zip');
  assert.equal(parsed.entryFile, 'cover-letter.tex');
  assert.equal(parsed.documentKind, 'cover-letter');
  assert.equal(parsed.files.length, 2);
});

test('parseLatexZipBuffer identifies certificate.tex as certificate and custom names by stem', () => {
  const certZip = buildZipBuffer([
    {
      name: 'certificate.tex',
      content: '\\documentclass{article}\n\\begin{document}Certificate\\end{document}',
    },
  ]);
  const certParsed = parseLatexZipBuffer(certZip, 'Award.zip');
  assert.equal(certParsed.entryFile, 'certificate.tex');
  assert.equal(certParsed.documentKind, 'certificate');

  assert.equal(resolveDocumentKindFromEntryFile('cover_letter.tex'), 'cover-letter');
  assert.equal(resolveDocumentKindFromEntryFile('cv.tex'), 'resume');
  assert.equal(resolveDocumentKindFromEntryFile('portfolio.tex'), 'portfolio');
});

test('parseLatexZipBuffer rejects invalid buffers and skips path-traversal entries cleanly', () => {
  assert.throws(
    () => parseLatexZipBuffer(Buffer.from('not-a-zip-file'), 'bad.zip'),
    /Invalid ZIP file/,
  );

  const traversalOnly = buildZipBuffer([
    {
      name: '../../evil.tex',
      content: '\\documentclass{article}',
    },
  ]);
  assert.throws(
    () => parseLatexZipBuffer(traversalOnly, 'traversal.zip'),
    /No \.tex files/,
  );

  // Oversized image preview assets (> 450 KB) inside template ZIPs must be skipped without blocking .tex files
  const withLargePreview = buildZipBuffer([
    {
      name: 'template-pack/main.tex',
      content: '\\documentclass{article}\n\\begin{document}\nTemplate\n\\end{document}',
      method: 8,
    },
    {
      name: 'template-pack/preview_poster.png',
      content: Buffer.alloc(600 * 1024, 0xaa),
      method: 0,
    },
  ]);
  const parsedTemplate = parseLatexZipBuffer(withLargePreview, 'TemplatePack.zip');
  assert.equal(parsedTemplate.entryFile, 'main.tex');
  assert.equal(parsedTemplate.documentKind, 'main');
  assert.equal(parsedTemplate.files.length, 1);
  assert.equal(parsedTemplate.photoDataUrl, undefined);
});
