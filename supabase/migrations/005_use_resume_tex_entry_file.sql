-- Froggie Platform — Standardize resume entry filename from main.tex to resume.tex
-- Document kinds are identified solely from entry_file (resume.tex, cover-letter.tex, etc.).

update public.templates
set
  entry_file = 'resume.tex',
  files = (
    select coalesce(
      jsonb_agg(
        case
          when elem->>'path' = 'main.tex'
            then jsonb_set(elem, '{path}', '"resume.tex"'::jsonb)
          else elem
        end
      ),
      '[]'::jsonb
    )
    from jsonb_array_elements(public.templates.files) as elem
  ),
  updated_at = now()
where entry_file = 'main.tex';

update public.resume_projects
set
  entry_file = 'resume.tex',
  document_kind = 'resume',
  files = (
    select coalesce(
      jsonb_agg(
        case
          when elem->>'path' = 'main.tex'
            then jsonb_set(elem, '{path}', '"resume.tex"'::jsonb)
          else elem
        end
      ),
      '[]'::jsonb
    )
    from jsonb_array_elements(public.resume_projects.files) as elem
  ),
  updated_at = now()
where entry_file = 'main.tex';
