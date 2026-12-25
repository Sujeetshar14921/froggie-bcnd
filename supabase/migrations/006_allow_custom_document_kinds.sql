-- Allow custom document kinds detected from entry filenames (resume.tex, cover-letter.tex, certificate.tex, main.tex, etc.)
alter table public.resume_projects
  drop constraint if exists resume_projects_document_kind_check;
