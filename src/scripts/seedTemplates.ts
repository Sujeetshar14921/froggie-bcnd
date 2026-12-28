import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { env } from '../config/env.js';
import {
  getCoverLetterSeedTemplates,
  getSeedTemplates,
  type SeedTemplateRecord,
} from '../data/defaultTemplates.js';
import { getSupabaseAdmin } from '../lib/supabase.js';

function sqlString(val: string | null): string {
  if (val === null) return 'null';
  return `'${val.replace(/'/g, "''")}'`;
}

function buildSqlMigrationContent(records: SeedTemplateRecord[]): string {
  const header = [
    '-- Froggie Platform — Seed 20 Diverse Resume Templates (Simple, Colored, Profile Photo)',
    '-- Includes explicit PostgreSQL role grants so Supabase service_role and clients have table privileges.',
    '',
    'alter table public.templates',
    '  add column if not exists secondary_hex text null;',
    '',
    'grant usage on schema public to anon, authenticated, service_role;',
    'grant all on all tables in schema public to service_role;',
    'grant all on all sequences in schema public to service_role;',
    'grant execute on all functions in schema public to anon, authenticated, service_role;',
    'grant select on public.templates to anon, authenticated;',
    'grant select, insert, update on public.profiles to authenticated;',
    'grant select, insert, update, delete on public.resume_projects, public.ats_reports, public.interview_sessions, public.daily_practice_logs to authenticated;',
    '',
  ];

  const rows = records.map((tpl) => {
    const filesJson = sqlString(JSON.stringify(tpl.files));
    const foldersJson = sqlString(JSON.stringify(tpl.folders));
    return [
      'insert into public.templates (',
      '  id, name, description, category, thumbnail_url, tex_source, files,',
      '  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at',
      ') values (',
      `  ${sqlString(tpl.id)},`,
      `  ${sqlString(tpl.name)},`,
      `  ${sqlString(tpl.description)},`,
      `  ${sqlString(tpl.category)},`,
      `  ${sqlString(tpl.thumbnail_url)},`,
      `  ${sqlString(tpl.tex_source)},`,
      `  ${filesJson}::jsonb,`,
      `  ${sqlString(tpl.entry_file)},`,
      `  ${foldersJson}::jsonb,`,
      `  ${sqlString(tpl.accent_hex)},`,
      `  ${sqlString(tpl.secondary_hex)},`,
      `  ${tpl.supports_photo ? 'true' : 'false'},`,
      `  ${tpl.is_published ? 'true' : 'false'},`,
      '  now()',
      ')',
      'on conflict (id) do update set',
      '  name = excluded.name,',
      '  description = excluded.description,',
      '  category = excluded.category,',
      '  thumbnail_url = coalesce(public.templates.thumbnail_url, excluded.thumbnail_url),',
      '  tex_source = excluded.tex_source,',
      '  files = excluded.files,',
      '  entry_file = excluded.entry_file,',
      '  folders = excluded.folders,',
      '  accent_hex = excluded.accent_hex,',
      '  secondary_hex = excluded.secondary_hex,',
      '  supports_photo = excluded.supports_photo,',
      '  is_published = excluded.is_published,',
      '  updated_at = now();',
      '',
    ].join('\n');
  });

  return [...header, ...rows].join('\n');
}

async function main() {
  const templates = getSeedTemplates();
  const resumeTemplates = templates.filter((t) => t.entry_file !== 'cover-letter.tex');
  const coverTemplates = getCoverLetterSeedTemplates();
  const writeSqlOnly = process.argv.includes('--write-sql-only');

  const currentDir = path.dirname(fileURLToPath(import.meta.url));
  const resumeSqlOutPath = path.resolve(
    currentDir,
    '../../supabase/migrations/003_seed_20_templates.sql',
  );
  const sqlOutPath = path.resolve(
    currentDir,
    '../../supabase/migrations/004_seed_10_cover_letter_templates.sql',
  );
  await fs.writeFile(resumeSqlOutPath, buildSqlMigrationContent(resumeTemplates), 'utf8');
  console.log(
    `[seedTemplates] Generated ${resumeTemplates.length} Resume templates SQL -> ${resumeSqlOutPath}`,
  );
  const coverSqlContent = [
    '-- Froggie Platform — Seed 10 Cover Letter Templates (Simple, Colored, Profile Photo)',
    '-- Adds optional document_kind column cleanly and upserts all 10 cl-* templates.',
    '',
    'alter table public.templates',
    "  add column if not exists document_kind text not null default 'resume';",
    '',
    buildSqlMigrationContent(coverTemplates)
      .split('\n')
      .slice(2)
      .join('\n'),
  ].join('\n');
  await fs.writeFile(sqlOutPath, coverSqlContent, 'utf8');
  console.log(
    `[seedTemplates] Generated ${coverTemplates.length} Cover Letter templates SQL -> ${sqlOutPath}`,
  );

  if (writeSqlOnly) {
    return;
  }

  if (!env.isSupabaseConfigured) {
    console.error('[seedTemplates] Supabase credentials missing in froggie-backend/.env');
    process.exit(1);
  }

  const supabase = getSupabaseAdmin();
  const { data: existingRows } = await supabase
    .from('templates')
    .select('id, thumbnail_url');
  const existingHttpThumbs = new Map<string, string>();
  for (const row of existingRows ?? []) {
    if (
      typeof row.thumbnail_url === 'string' &&
      /^https?:\/\//i.test(row.thumbnail_url.trim())
    ) {
      existingHttpThumbs.set(row.id as string, row.thumbnail_url.trim());
    }
  }

  const nowIso = new Date().toISOString();
  const payload = templates.map((t) => ({
    ...t,
    thumbnail_url: existingHttpThumbs.get(t.id) ?? t.thumbnail_url,
    updated_at: nowIso,
  }));

  const { data, error } = await supabase
    .from('templates')
    .upsert(payload, { onConflict: 'id' })
    .select('id, name, category, supports_photo, accent_hex');

  if (error) {
    console.error(`[seedTemplates] Supabase upsert failed (${error.code ?? 'ERR'}): ${error.message}`);
    if (error.code === '42501' || /permission denied/i.test(error.message)) {
      console.error(
        '[seedTemplates] Hint: service_role lacks PostgreSQL table privileges on public.templates. Run supabase/migrations/003_seed_20_templates.sql once in Supabase Dashboard -> SQL Editor (this both grants privileges and seeds all 20 templates).',
      );
    } else if (/secondary_hex/i.test(error.message)) {
      console.error(
        '[seedTemplates] Hint: Run supabase/migrations/001_initial_schema.sql and 002_auth_rate_limit_rpc.sql in Supabase SQL Editor first.',
      );
    } else if (/relation .*templates.* does not exist|schema cache/i.test(error.message)) {
      console.error(
        '[seedTemplates] Hint: Table public.templates does not exist yet — run 001_initial_schema.sql, 002_auth_rate_limit_rpc.sql, and 003_seed_20_templates.sql in Supabase SQL Editor.',
      );
    }
    process.exit(2);
  }

  const list = data ?? [];
  const withPhotoCount = list.filter((t) => t.supports_photo).length;
  const simpleCount = list.filter((t) => !t.supports_photo && t.category === 'Simple & ATS').length;
  const coloredCount = list.length - withPhotoCount - simpleCount;

  console.log(
    `[seedTemplates] Seeded ${list.length} templates live into Supabase! (Simple: ${simpleCount}, Colored: ${coloredCount}, With Photo: ${withPhotoCount})`,
  );
}

main().catch((err) => {
  console.error('[seedTemplates] Unexpected error:', err);
  process.exit(1);
});
