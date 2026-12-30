-- Froggie Platform — Make direct SQL / Supabase Table Editor inserts into public.templates work out of the box.
-- Any row inserted without explicitly specifying `is_published` defaults to true,
-- and omitting `document_kind` defaults to 'document' so backend/frontend infer the real kind from category/files/LaTeX source.

alter table public.templates
  alter column document_kind set default 'document',
  alter column is_published set default true;
