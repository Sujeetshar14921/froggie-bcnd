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

test('parseLatexZipBuffer preserves multiple small images, Overleaf .cls, and selects portrait photo', () => {
  const smallPng = Buffer.from('89504e470d0a1a0a0000000d49484452', 'hex');
  const smallJpg = Buffer.from('ffd8ffe000104a464946000101', 'hex');
  const overleafZip = buildZipBuffer([
    {
      name: 'overleaf-cv/main.tex',
      content:
        '\\documentclass{mycv}\n\\begin{document}\n\\includegraphics{assets/logo.png}\n\\input{sections/exp}\n\\end{document}',
      method: 8,
    },
    {
      name: 'overleaf-cv/mycv.cls',
      content: '\\newcommand{\\badge}[1]{\\textbf{#1}}',
      method: 8,
    },
    {
      name: 'overleaf-cv/sections/exp.tex',
      content: '\\section{Experience}\n\\badge{Lead} \\href{https://example.com}{Site}',
      method: 8,
    },
    {
      name: 'overleaf-cv/assets/logo.png',
      content: smallPng,
      method: 0,
    },
    {
      name: 'overleaf-cv/images/profile_photo.jpg',
      content: smallJpg,
      method: 0,
    },
  ]);

  const parsed = parseLatexZipBuffer(overleafZip, 'Overleaf_CV.zip');
  assert.equal(parsed.entryFile, 'main.tex');
  assert.ok(parsed.files.some((f) => f.path === 'mycv.cls'));
  assert.ok(parsed.files.some((f) => f.path === 'assets/logo.png' && f.content.startsWith('data:image/png;base64,')));
  assert.ok(parsed.files.some((f) => f.path === 'images/profile_photo.jpg' && f.content.startsWith('data:image/jpeg;base64,')));
  assert.ok(parsed.photoDataUrl?.startsWith('data:image/jpeg;base64,'));
  assert.ok(parsed.folders.includes('assets'));
  assert.ok(parsed.folders.includes('images'));
});

test('parseLatexZipBuffer selects avatar.jpg/png as profile photo and leaves non-avatar images for manual reference', () => {
  const pngA = Buffer.from('89504e470d0a1a0a0000000d4948445201', 'hex');
  const jpgB = Buffer.from('ffd8ffe000104a464946000102', 'hex');

  const withAvatarZip = buildZipBuffer([
    {
      name: 'resume.tex',
      content: '\\documentclass{article}\n\\begin{document}\n\\includegraphics{logo.png}\n\\end{document}',
      method: 8,
    },
    { name: 'assets/logo.png', content: pngA, method: 0 },
    { name: 'images/profile_photo.jpg', content: jpgB, method: 0 },
    { name: 'avatar.png', content: pngA, method: 0 },
  ]);
  const withAvatar = parseLatexZipBuffer(withAvatarZip, 'Avatar_Test.zip');
  assert.ok(withAvatar.photoDataUrl?.startsWith('data:image/png;base64,'));
  assert.equal(withAvatar.files.filter((f) => f.content.startsWith('data:image/')).length, 3);

  const manualOnlyZip = buildZipBuffer([
    {
      name: 'resume.tex',
      content: '\\documentclass{article}\n\\begin{document}\n\\includegraphics{signature.png}\n\\end{document}',
      method: 8,
    },
    { name: 'signature.png', content: pngA, method: 0 },
    { name: 'company_badge.jpg', content: jpgB, method: 0 },
  ]);
  const manualOnly = parseLatexZipBuffer(manualOnlyZip, 'Manual_Images.zip');
  assert.equal(manualOnly.photoDataUrl, undefined);
  assert.ok(manualOnly.files.some((f) => f.path === 'signature.png'));
  assert.ok(manualOnly.files.some((f) => f.path === 'company_badge.jpg'));
});

test('parseLatexZipBuffer infers resume vs cover-letter when main.tex is used with archive name or LaTeX macros', () => {
  const resumeMainZip = buildZipBuffer([
    {
      name: 'main.tex',
      content: '\\documentclass{article}\n\\begin{document}\n\\section{Experience}\nEngineer\n\\end{document}',
      method: 8,
    },
  ]);
  const parsedResume = parseLatexZipBuffer(resumeMainZip, 'Ravi_Resume_2026.zip');
  assert.equal(parsedResume.entryFile, 'main.tex');
  assert.equal(parsedResume.documentKind, 'resume');

  const coverMainZip = buildZipBuffer([
    {
      name: 'main.tex',
      content: '\\documentclass{letter}\n\\begin{document}\n\\opening{Dear Hiring Manager,}\nHello\n\\end{document}',
      method: 8,
    },
  ]);
  const parsedCover = parseLatexZipBuffer(coverMainZip, 'Application_Package.zip');
  assert.equal(parsedCover.entryFile, 'main.tex');
  assert.equal(parsedCover.documentKind, 'cover-letter');

  const coverNamedZip = buildZipBuffer([
    {
      name: 'main.tex',
      content: '\\documentclass{article}\n\\begin{document}\nHi Team\n\\end{document}',
      method: 8,
    },
  ]);
  const parsedNamedCover = parseLatexZipBuffer(coverNamedZip, 'My_Cover_Letter.zip');
  assert.equal(parsedNamedCover.documentKind, 'cover-letter');
});
