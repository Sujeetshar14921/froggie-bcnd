import zlib from 'node:zlib';
import {
  type DocumentKind,
  inferDocumentKind,
  MAIN_ENTRY_FILE,
  type ProjectFile,
} from '../types/domain.js';

export interface ParsedLatexZipProject {
  title: string;
  entryFile: string;
  documentKind: DocumentKind;
  folders: string[];
  files: ProjectFile[];
  photoDataUrl?: string;
}

const ALLOWED_TEXT_EXT = /\.(tex|ltx|cls|sty|bib|bst|txt|md|cfg|def|lco|ldf)$/i;
const IMAGE_EXT_TO_MIME: Record<string, string> = {
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
};
const IGNORED_PATH_REGEX =
  /(?:^|\/)(?:__MACOSX|\.git|node_modules|\.DS_Store|Thumbs\.db)(?:\/|$)/i;
const IGNORED_BUILD_EXT = /\.(aux|log|out|toc|fls|fdb_latexmk|synctex\.gz|pdf|dvi|nav|snm|vrb)$/i;

const MAX_FILES = 120;
const MAX_TOTAL_UNCOMPRESSED_BYTES = 4 * 1024 * 1024;
const MAX_IMAGE_BYTES = 450 * 1024;
const MAX_TOTAL_IMAGE_BYTES = 1536 * 1024;

function sanitizeZipPath(rawName: string): string | null {
  const clean = rawName
    .replace(/\\/g, '/')
    .replace(/^\.\/+/, '')
    .replace(/^\/+|\/+$/g, '')
    .replace(/\/{2,}/g, '/');

  if (!clean || clean.includes('\0')) return null;
  if (/^[a-zA-Z]:/.test(clean)) return null;
  const parts = clean.split('/');
  if (parts.some((seg) => !seg || seg === '.' || seg === '..')) return null;
  if (IGNORED_PATH_REGEX.test(clean)) return null;
  return clean;
}

function unwrapCommonRootFolder(paths: string[]): string | null {
  if (paths.length === 0) return null;
  const firstSlash = paths[0].indexOf('/');
  if (firstSlash <= 0) return null;
  const candidate = paths[0].slice(0, firstSlash);
  if (paths.every((p) => p.startsWith(`${candidate}/`))) {
    return `${candidate}/`;
  }
  return null;
}

function selectEntryFilePath(files: ProjectFile[]): string {
  const texFiles = files.filter((f) => /\.tex$/i.test(f.path));
  if (texFiles.length === 0) {
    return files[0]?.path || MAIN_ENTRY_FILE;
  }

  const rootTexFiles = texFiles.filter((f) => !f.path.includes('/'));
  const pool = rootTexFiles.length > 0 ? rootTexFiles : texFiles;

  const exactMatch = (pattern: RegExp) =>
    pool.find((f) => pattern.test(f.path.split('/').pop() ?? f.path));

  const mainExact = exactMatch(/^main\.tex$/i);
  if (mainExact) return mainExact.path;

  const coverExact = exactMatch(/^cover[-_ ]?letter\.tex$/i);
  if (coverExact) return coverExact.path;

  const resumeExact = exactMatch(/^(?:resume|cv)\.tex$/i);
  if (resumeExact) return resumeExact.path;

  const certExact = exactMatch(/^certificate\.tex$/i);
  if (certExact) return certExact.path;

  const withInputsAndDoc = pool.find(
    (f) => /\\documentclass|\\begin\{document\}/.test(f.content) && /\\(?:input|include)\{/.test(f.content),
  );
  if (withInputsAndDoc) return withInputsAndDoc.path;

  const withDoc = pool.find((f) => /\\documentclass|\\begin\{document\}/.test(f.content));
  if (withDoc) return withDoc.path;

  return pool[0].path;
}

/**
 * Parses a `.zip` archive buffer containing a modular or single-file LaTeX project,
 * detects its entry `.tex` file and documentKind (`resume`, `cover-letter`, `certificate`, etc.),
 * unwraps single root folders cleanly, and returns normalized ProjectFiles & folders.
 */
export function parseLatexZipBuffer(
  zipBuffer: Buffer,
  archiveFileName = 'project.zip',
): ParsedLatexZipProject {
  // Locate End of Central Directory (PK\x05\x06) scanning backwards from tail
  let eocdOffset = -1;
  const minOffset = Math.max(0, zipBuffer.length - 65557);
  for (let i = zipBuffer.length - 22; i >= minOffset; i -= 1) {
    if (zipBuffer.readUInt32LE(i) === 0x06054b50) {
      eocdOffset = i;
      break;
    }
  }

  if (eocdOffset < 0) {
    throw new Error('Invalid ZIP file: could not find ZIP central directory.');
  }

  const totalEntries = zipBuffer.readUInt16LE(eocdOffset + 10);
  const cdSize = zipBuffer.readUInt32LE(eocdOffset + 12);
  const cdOffset = zipBuffer.readUInt32LE(eocdOffset + 16);

  if (totalEntries > MAX_FILES * 3 || cdOffset + cdSize > zipBuffer.length) {
    throw new Error('ZIP archive exceeds allowed file count or contains corrupted offsets.');
  }

  const extractedEntries: Array<{
    path: string;
    bytes: Buffer;
    isImage: boolean;
  }> = [];

  let cursor = cdOffset;
  let totalUncompressed = 0;

  for (let idx = 0; idx < totalEntries; idx += 1) {
    if (cursor + 46 > zipBuffer.length || zipBuffer.readUInt32LE(cursor) !== 0x02014b50) {
      throw new Error('Corrupted ZIP central directory header.');
    }

    const compressionMethod = zipBuffer.readUInt16LE(cursor + 10);
    const compressedSize = zipBuffer.readUInt32LE(cursor + 20);
    const uncompressedSize = zipBuffer.readUInt32LE(cursor + 24);
    const nameLen = zipBuffer.readUInt16LE(cursor + 28);
    const extraLen = zipBuffer.readUInt16LE(cursor + 30);
    const commentLen = zipBuffer.readUInt16LE(cursor + 32);
    const localHeaderOffset = zipBuffer.readUInt32LE(cursor + 42);

    const rawName = zipBuffer.subarray(cursor + 46, cursor + 46 + nameLen).toString('utf8');
    const isDirectory = rawName.endsWith('/') || rawName.endsWith('\\');
    cursor += 46 + nameLen + extraLen + commentLen;

    if (isDirectory) continue;
    const safePath = sanitizeZipPath(rawName);
    if (!safePath || IGNORED_BUILD_EXT.test(safePath)) continue;

    const extMatch = safePath.match(/\.[^./]+$/);
    const extLower = extMatch ? extMatch[0].toLowerCase() : '';
    const isText = ALLOWED_TEXT_EXT.test(safePath);
    const isImage = Boolean(IMAGE_EXT_TO_MIME[extLower]);
    if (!isText && !isImage) continue;
    if (isImage && uncompressedSize > MAX_IMAGE_BYTES) continue;

    totalUncompressed += uncompressedSize;
    if (totalUncompressed > MAX_TOTAL_UNCOMPRESSED_BYTES || extractedEntries.length >= MAX_FILES) {
      throw new Error('ZIP project exceeds 4 MB / 120 file extracted safety limit.');
    }

    if (
      localHeaderOffset + 30 > zipBuffer.length ||
      zipBuffer.readUInt32LE(localHeaderOffset) !== 0x04034b50
    ) {
      throw new Error(`Invalid local file header for "${safePath}".`);
    }

    const localNameLen = zipBuffer.readUInt16LE(localHeaderOffset + 26);
    const localExtraLen = zipBuffer.readUInt16LE(localHeaderOffset + 28);
    const dataStart = localHeaderOffset + 30 + localNameLen + localExtraLen;
    const dataEnd = dataStart + compressedSize;
    if (dataEnd > zipBuffer.length) {
      throw new Error(`Truncated data stream for "${safePath}".`);
    }

    const compressedSlice = zipBuffer.subarray(dataStart, dataEnd);
    let fileBytes: Buffer;
    if (compressionMethod === 0) {
      fileBytes = Buffer.from(compressedSlice);
    } else if (compressionMethod === 8) {
      fileBytes = zlib.inflateRawSync(compressedSlice);
    } else {
      throw new Error(
        `Unsupported ZIP compression method (${compressionMethod}) for "${safePath}". Re-zip using standard Deflate/Store.`,
      );
    }

    extractedEntries.push({ path: safePath, bytes: fileBytes, isImage });
  }

  const allPaths = extractedEntries.map((e) => e.path);
  const commonPrefix = unwrapCommonRootFolder(allPaths);
  const unwrapped = extractedEntries.map((e) => ({
    ...e,
    path: commonPrefix ? e.path.slice(commonPrefix.length) : e.path,
  }));

  const textFiles: ProjectFile[] = unwrapped
    .filter((e) => !e.isImage)
    .map((e) => ({
      path: e.path,
      content: e.bytes.toString('utf8').replace(/\r\n?/g, '\n'),
    }));

  if (!textFiles.some((f) => /\.tex$/i.test(f.path))) {
    throw new Error('No .tex files were found inside this ZIP archive.');
  }

  const imageAssetFiles: ProjectFile[] = [];
  let cumulativeImageBytes = 0;
  let exactAvatarUrl: string | undefined;
  let portraitCandidateUrl: string | undefined;

  for (const entry of unwrapped) {
    if (!entry.isImage || entry.bytes.length > MAX_IMAGE_BYTES) continue;
    if (cumulativeImageBytes + entry.bytes.length > MAX_TOTAL_IMAGE_BYTES) continue;
    const dotIdx = entry.path.lastIndexOf('.');
    const ext = dotIdx >= 0 ? entry.path.slice(dotIdx).toLowerCase() : '';
    const mime = IMAGE_EXT_TO_MIME[ext];
    if (!mime) continue;

    cumulativeImageBytes += entry.bytes.length;
    const dataUrl = `data:${mime};base64,${entry.bytes.toString('base64')}`;
    imageAssetFiles.push({ path: entry.path, content: dataUrl });
    const baseName = entry.path.split('/').pop() ?? entry.path;
    if (!exactAvatarUrl && /^avatar\.(png|jpe?g|webp)$/i.test(baseName)) {
      exactAvatarUrl = dataUrl;
    } else if (
      !portraitCandidateUrl &&
      /(?:^|\/|_|-)(?:avatar|portrait|headshot|profile[_-]?(?:photo|pic|img)|photo)(?:[_.-]|$)/i.test(
        entry.path,
      )
    ) {
      portraitCandidateUrl = dataUrl;
    }
  }

  const photoDataUrl = exactAvatarUrl ?? portraitCandidateUrl;
  const allProjectFiles: ProjectFile[] = [...textFiles, ...imageAssetFiles];

  const folderSet = new Set<string>(['sections']);
  for (const file of allProjectFiles) {
    const slash = file.path.lastIndexOf('/');
    if (slash > 0) {
      folderSet.add(file.path.slice(0, slash));
    }
  }

  const entryFile = selectEntryFilePath(textFiles);
  const rawTitle = archiveFileName
    .replace(/\.zip$/i, '')
    .replace(/[^a-zA-Z0-9 _-]+/g, ' ')
    .trim();
  const combinedTexSample = textFiles
    .filter((f) => /\.tex$/i.test(f.path))
    .map((f) => f.content)
    .join('\n');
  const documentKind = inferDocumentKind({
    entryFile,
    title: rawTitle,
    latexContent: combinedTexSample,
  });

  return {
    title: rawTitle || (documentKind === 'cover-letter' ? 'Imported_Cover_Letter' : 'Imported_LaTeX_Project'),
    entryFile,
    documentKind,
    folders: Array.from(folderSet),
    files: allProjectFiles,
    ...(photoDataUrl ? { photoDataUrl } : {}),
  };
}
