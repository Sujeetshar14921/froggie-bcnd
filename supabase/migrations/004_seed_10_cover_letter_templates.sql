-- Froggie Platform — Seed 10 Cover Letter Templates (Simple, Colored, Profile Photo)
-- Adds optional document_kind column cleanly and upserts all 10 cl-* templates.

alter table public.templates
  add column if not exists document_kind text not null default 'resume';


alter table public.templates
  add column if not exists secondary_hex text null;

grant usage on schema public to anon, authenticated, service_role;
grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant execute on all functions in schema public to anon, authenticated, service_role;
grant select on public.templates to anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.resume_projects, public.ats_reports, public.interview_sessions, public.daily_practice_logs to authenticated;

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-classic',
  'Classic Formal Letter',
  'Traditional black-and-white ATS-friendly cover letter with crisp typography and structured paragraph spacing.',
  'Cover Letter • Simple',
  null,
  '% Template: Classic Formal Letter
% Froggie Template ID: cl-classic
% Style: Classic Serif Cover Letter
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.75in]{geometry}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{171D16}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}

\begin{document}
% === FROGGIE_HEADER_START ===
\begin{center}
  {\LARGE\bfseries Your Name} \\[3pt]
  {\small Software Engineer} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India}
\end{center}
{\hrule}
\vspace{10pt}
% === FROGGIE_HEADER_END ===

% Cover Letter Opening
\textbf{Hiring Manager} \\
Engineering Hiring Team --- Platform Division
\vspace{8pt}

Dear Hiring Manager,
\vspace{6pt}

I am writing to express strong interest in the Senior Software Engineer opening on your Platform team. Across four years building high-availability TypeScript and PostgreSQL services, I have consistently reduced API latency while raising release reliability.
% Core Experience & Impact Highlights
In my current role, I architected automated rate-limiting and distributed caching pipelines that handled over 1.2M daily requests with 99.98\% uptime. Beyond raw throughput, I partnered closely with product and infrastructure leads to keep schemas clean and zero-downtime migrations routine.

I admire your engineering culture around ownership and pragmatic system design, and I would welcome the chance to contribute immediately to your core roadmap.
% Cover Letter Closing
Thank you for your time and consideration. I look forward to speaking with your team soon.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Classic Formal Letter\n% Froggie Template ID: cl-classic\n% Style: Classic Serif Cover Letter\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.75in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{171D16}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\n\\begin{document}\n% === FROGGIE_HEADER_START ===\n\\begin{center}\n  {\\LARGE\\bfseries Your Name} \\\\[3pt]\n  {\\small Software Engineer} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}\n\\end{center}\n{\\hrule}\n\\vspace{10pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nEngineering Hiring Team --- Platform Division\n\\vspace{8pt}\n\nDear Hiring Manager,\n\\vspace{6pt}\n\nI am writing to express strong interest in the Senior Software Engineer opening on your Platform team. Across four years building high-availability TypeScript and PostgreSQL services, I have consistently reduced API latency while raising release reliability.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nIn my current role, I architected automated rate-limiting and distributed caching pipelines that handled over 1.2M daily requests with 99.98\\% uptime. Beyond raw throughput, I partnered closely with product and infrastructure leads to keep schemas clean and zero-downtime migrations routine.\n\nI admire your engineering culture around ownership and pragmatic system design, and I would welcome the chance to contribute immediately to your core roadmap.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nThank you for your time and consideration. I look forward to speaking with your team soon.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#171D16',
  null,
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-minimal',
  'Minimal Swiss Cover Letter',
  'Ultra-clean typographic cover letter with generous margins and effortless scannability for startups and tech teams.',
  'Cover Letter • Simple',
  null,
  '% Template: Minimal Swiss Cover Letter
% Froggie Template ID: cl-minimal
% Style: Minimal Modern Sans Cover Letter
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.8in]{geometry}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{1F2937}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}

\begin{document}
% === FROGGIE_HEADER_START ===
\begin{flushleft}
  {\LARGE\bfseries Your Name} \\[3pt]
  {\small Full-Stack Developer} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India}
\end{flushleft}
{\hrule}
\vspace{10pt}
% === FROGGIE_HEADER_END ===

% Cover Letter Opening
\textbf{Hiring Manager} \\
Product Engineering Team --- SaaS Growth Group
\vspace{8pt}

Hello Hiring Team,
\vspace{6pt}

I am excited to apply for the Full-Stack Product Engineer position. With deep experience spanning React, TypeScript, and Node.js APIs, I enjoy turning ambiguous customer workflows into fast, polished interfaces backed by resilient services.
% Core Experience & Impact Highlights
Recently, I led an end-to-end checkout and onboarding overhaul that lifted conversion by 19\% and cut client bundle weight by 34\%. I pair fast frontend iteration with strong telemetry, automated E2E tests, and clear API contracts.

Your focus on user-centric craftsmanship matches how I work best, and I am eager to bring this momentum to your product engineering group.
% Cover Letter Closing
I appreciate your consideration and look forward to connecting for an introductory conversation.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Minimal Swiss Cover Letter\n% Froggie Template ID: cl-minimal\n% Style: Minimal Modern Sans Cover Letter\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.8in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{1F2937}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\n\\begin{document}\n% === FROGGIE_HEADER_START ===\n\\begin{flushleft}\n  {\\LARGE\\bfseries Your Name} \\\\[3pt]\n  {\\small Full-Stack Developer} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}\n\\end{flushleft}\n{\\hrule}\n\\vspace{10pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nProduct Engineering Team --- SaaS Growth Group\n\\vspace{8pt}\n\nHello Hiring Team,\n\\vspace{6pt}\n\nI am excited to apply for the Full-Stack Product Engineer position. With deep experience spanning React, TypeScript, and Node.js APIs, I enjoy turning ambiguous customer workflows into fast, polished interfaces backed by resilient services.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nRecently, I led an end-to-end checkout and onboarding overhaul that lifted conversion by 19\\% and cut client bundle weight by 34\\%. I pair fast frontend iteration with strong telemetry, automated E2E tests, and clear API contracts.\n\nYour focus on user-centric craftsmanship matches how I work best, and I am eager to bring this momentum to your product engineering group.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nI appreciate your consideration and look forward to connecting for an introductory conversation.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1F2937',
  null,
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-executive-clean',
  'Executive Formal Monochrome',
  'Authoritative single-column executive cover letter tailored for Principal Engineer, Architect, and Consulting roles.',
  'Cover Letter • Simple',
  null,
  '% Template: Executive Formal Monochrome
% Froggie Template ID: cl-executive-clean
% Style: Executive Double-Rule Cover Letter
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.75in]{geometry}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{111827}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}

\begin{document}
% === FROGGIE_HEADER_START ===
\begin{center}
  {\LARGE\bfseries Your Name} \\[3pt]
  {\small Staff Systems Architect} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India}
\end{center}
\hrule\vspace{1pt}\hrule
\vspace{10pt}
% === FROGGIE_HEADER_END ===

% Cover Letter Opening
\textbf{Hiring Manager} \\
Executive Engineering Leadership
\vspace{8pt}

Dear Engineering Leadership,
\vspace{6pt}

I am pleased to submit my candidacy for the Staff Software Architect role. Over nine years designing multi-region financial and SaaS architectures, I have helped engineering organizations scale cleanly from early growth to enterprise SLAs.
% Core Experience & Impact Highlights
Most recently, I guided our migration to event-driven settlement microservices, reducing cloud infrastructure spend by 31\% while mentoring 18 engineers across four squads through architecture reviews and RFC standards.

I look forward to bringing structured technical leadership, cross-org alignment, and pragmatic execution to your next chapter of platform growth.
% Cover Letter Closing
Thank you for reviewing my background; I welcome a strategic conversation at your convenience.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Executive Formal Monochrome\n% Froggie Template ID: cl-executive-clean\n% Style: Executive Double-Rule Cover Letter\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.75in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{111827}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\n\\begin{document}\n% === FROGGIE_HEADER_START ===\n\\begin{center}\n  {\\LARGE\\bfseries Your Name} \\\\[3pt]\n  {\\small Staff Systems Architect} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}\n\\end{center}\n\\hrule\\vspace{1pt}\\hrule\n\\vspace{10pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nExecutive Engineering Leadership\n\\vspace{8pt}\n\nDear Engineering Leadership,\n\\vspace{6pt}\n\nI am pleased to submit my candidacy for the Staff Software Architect role. Over nine years designing multi-region financial and SaaS architectures, I have helped engineering organizations scale cleanly from early growth to enterprise SLAs.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nMost recently, I guided our migration to event-driven settlement microservices, reducing cloud infrastructure spend by 31\\% while mentoring 18 engineers across four squads through architecture reviews and RFC standards.\n\nI look forward to bringing structured technical leadership, cross-org alignment, and pragmatic execution to your next chapter of platform growth.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nThank you for reviewing my background; I welcome a strategic conversation at your convenience.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#111827',
  null,
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-emerald-modern',
  'Emerald Accent Letterhead',
  'Fresh emerald header accent bar paired with clean modern letterhead styling for Software & Product applicants.',
  'Cover Letter • Colored',
  null,
  '% Template: Emerald Accent Letterhead
% Froggie Template ID: cl-emerald-modern
% Style: Emerald Top Accent Letterhead
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.7in]{geometry}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{059669}
\definecolor{secondary}{HTML}{ECFDF5}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}

\begin{document}
% === FROGGIE_HEADER_START ===
\noindent\textcolor{accent}{\rule{\linewidth}{4pt}}\\[6pt]
\begin{flushleft}
  {\LARGE\bfseries\color{accent} Your Name} \\[3pt]
  {\small Backend \& Cloud Engineer} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India}
\end{flushleft}
{\color{accent}\hrule}
\vspace{10pt}
% === FROGGIE_HEADER_END ===

% Cover Letter Opening
\textbf{Hiring Manager} \\
Core Infrastructure Team
\vspace{8pt}

Dear Hiring Team,
\vspace{6pt}

I am thrilled to apply for the Senior Backend Engineer role. Having scaled Node.js, Go, and PostgreSQL microservices under demanding traffic spikes, I see a strong match between my production track record and your infrastructure priorities.
% Core Experience & Impact Highlights
At my recent company, I redesigned slow analytical queries and background worker queues, slashing p95 tail latency by 54\% during peak billing windows. I also introduced repeatable deployment verification checks across staging and production.

Your commitment to operational excellence strongly resonates with me, and I would love to help strengthen your core API reliability.
% Cover Letter Closing
Thank you very much for your consideration. I look forward to discussing how I can contribute.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Emerald Accent Letterhead\n% Froggie Template ID: cl-emerald-modern\n% Style: Emerald Top Accent Letterhead\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.7in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{059669}\n\\definecolor{secondary}{HTML}{ECFDF5}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\n\\begin{document}\n% === FROGGIE_HEADER_START ===\n\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]\n\\begin{flushleft}\n  {\\LARGE\\bfseries\\color{accent} Your Name} \\\\[3pt]\n  {\\small Backend \\& Cloud Engineer} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}\n\\end{flushleft}\n{\\color{accent}\\hrule}\n\\vspace{10pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nCore Infrastructure Team\n\\vspace{8pt}\n\nDear Hiring Team,\n\\vspace{6pt}\n\nI am thrilled to apply for the Senior Backend Engineer role. Having scaled Node.js, Go, and PostgreSQL microservices under demanding traffic spikes, I see a strong match between my production track record and your infrastructure priorities.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nAt my recent company, I redesigned slow analytical queries and background worker queues, slashing p95 tail latency by 54\\% during peak billing windows. I also introduced repeatable deployment verification checks across staging and production.\n\nYour commitment to operational excellence strongly resonates with me, and I would love to help strengthen your core API reliability.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nThank you very much for your consideration. I look forward to discussing how I can contribute.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#059669',
  '#ECFDF5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-indigo-letterhead',
  'Indigo Executive Banner Letter',
  'Polished indigo letterhead styling balanced with crisp modern readability for AI, ML, and Product roles.',
  'Cover Letter • Colored',
  null,
  '% Template: Indigo Executive Banner Letter
% Froggie Template ID: cl-indigo-letterhead
% Style: Indigo Accent Letterhead
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.7in]{geometry}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{4F46E5}
\definecolor{secondary}{HTML}{EEF2FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}

\begin{document}
% === FROGGIE_HEADER_START ===
\noindent\textcolor{accent}{\rule{\linewidth}{4pt}}\\[6pt]
\begin{flushleft}
  {\LARGE\bfseries\color{accent} Your Name} \\[3pt]
  {\small Applied AI \& Platform Engineer} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India}
\end{flushleft}
{\color{accent}\hrule}
\vspace{10pt}
% === FROGGIE_HEADER_END ===

% Cover Letter Opening
\textbf{Hiring Manager} \\
Applied Intelligence Group
\vspace{8pt}

Dear Applied AI Team,
\vspace{6pt}

I am excited to express interest in the AI Systems Engineer role. My work bridges low-latency LLM orchestration, deterministic evaluation harnesses, and production backend APIs that deliver measurable business impact.
% Core Experience & Impact Highlights
Over the past two years, I built structured JSON inference pipelines, multi-model fallback routing, and retrieval grounding checks that improved answer accuracy by 28\% while cutting inference token spend by 41\%.

I am eager to help your team turn frontier foundation models into reliable, latency-predictable customer features.
% Cover Letter Closing
Thank you for your time—I welcome the chance to discuss your upcoming AI roadmap together.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Indigo Executive Banner Letter\n% Froggie Template ID: cl-indigo-letterhead\n% Style: Indigo Accent Letterhead\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.7in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{4F46E5}\n\\definecolor{secondary}{HTML}{EEF2FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\n\\begin{document}\n% === FROGGIE_HEADER_START ===\n\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]\n\\begin{flushleft}\n  {\\LARGE\\bfseries\\color{accent} Your Name} \\\\[3pt]\n  {\\small Applied AI \\& Platform Engineer} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}\n\\end{flushleft}\n{\\color{accent}\\hrule}\n\\vspace{10pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nApplied Intelligence Group\n\\vspace{8pt}\n\nDear Applied AI Team,\n\\vspace{6pt}\n\nI am excited to express interest in the AI Systems Engineer role. My work bridges low-latency LLM orchestration, deterministic evaluation harnesses, and production backend APIs that deliver measurable business impact.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nOver the past two years, I built structured JSON inference pipelines, multi-model fallback routing, and retrieval grounding checks that improved answer accuracy by 28\\% while cutting inference token spend by 41\\%.\n\nI am eager to help your team turn frontier foundation models into reliable, latency-predictable customer features.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nThank you for your time—I welcome the chance to discuss your upcoming AI roadmap together.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#4F46E5',
  '#EEF2FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-teal-sidebar',
  'Teal Two-Column Cover Letter',
  'Distinctive dark teal left contact sidebar paired with spacious right-hand letter body column.',
  'Cover Letter • Colored',
  null,
  '% Template: Teal Two-Column Cover Letter
% Froggie Template ID: cl-teal-sidebar
% Style: Teal Dark Sidebar Cover Letter
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.5in]{geometry}
\usepackage{xcolor}
\usepackage{paracol}
\usepackage{tikz}
\usepackage{hyperref}
\definecolor{accent}{HTML}{0F766E}
\definecolor{secondary}{HTML}{134E4A}
\definecolor{sidebarlink}{HTML}{E2E8F0}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}
\AddToHook{shipout/background}{%
  \begin{tikzpicture}[remember picture,overlay]%
    \fill[secondary] (current page.north west) rectangle ([xshift=0.355\paperwidth]current page.south west);%
  \end{tikzpicture}%
}

\begin{document}
\columnratio{0.31}
\setlength{\columnsep}{24pt}
\begin{paracol}{2}
\raggedright
\color{white}
\hypersetup{urlcolor=sidebarlink}
% === FROGGIE_HEADER_START ===
{\Large\bfseries Your Name} \\[3pt]
{\small\color{sidebarlink} DevOps \& SRE Specialist} \\[10pt]
{\small\bfseries\color{sidebarlink} CONTACT} \\[4pt]
\small
\href{mailto:you@example.com}{you@example.com} \\[2pt]
+91-98765-43210 \\[2pt]
Bengaluru, India
% === FROGGIE_HEADER_END ===
\switchcolumn
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\vspace*{2pt}
% Cover Letter Opening
\textbf{Hiring Manager} \\
Cloud Reliability Engineering
\vspace{8pt}

Dear SRE Hiring Manager,
\vspace{6pt}

I am writing to apply for the Senior Site Reliability Engineer opening. My background combines Terraform infrastructure automation, Kubernetes observability, and calm incident leadership across 99.99\% availability targets.
% Core Experience & Impact Highlights
In my previous role, I automated multi-cluster canary rollouts and eliminated manual runbook bottlenecks, cutting mean time to recovery (MTTR) from 42 minutes to under 7 minutes across 60+ services.

I am excited to bring proactive reliability engineering and crisp tooling directly to your cloud platform.
% Cover Letter Closing
I appreciate your time and look forward to discussing your infrastructure reliability goals.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{paracol}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Teal Two-Column Cover Letter\n% Froggie Template ID: cl-teal-sidebar\n% Style: Teal Dark Sidebar Cover Letter\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.5in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{paracol}\n\\usepackage{tikz}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{0F766E}\n\\definecolor{secondary}{HTML}{134E4A}\n\\definecolor{sidebarlink}{HTML}{E2E8F0}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\\AddToHook{shipout/background}{%\n  \\begin{tikzpicture}[remember picture,overlay]%\n    \\fill[secondary] (current page.north west) rectangle ([xshift=0.355\\paperwidth]current page.south west);%\n  \\end{tikzpicture}%\n}\n\n\\begin{document}\n\\columnratio{0.31}\n\\setlength{\\columnsep}{24pt}\n\\begin{paracol}{2}\n\\raggedright\n\\color{white}\n\\hypersetup{urlcolor=sidebarlink}\n% === FROGGIE_HEADER_START ===\n{\\Large\\bfseries Your Name} \\\\[3pt]\n{\\small\\color{sidebarlink} DevOps \\& SRE Specialist} \\\\[10pt]\n{\\small\\bfseries\\color{sidebarlink} CONTACT} \\\\[4pt]\n\\small\n\\href{mailto:you@example.com}{you@example.com} \\\\[2pt]\n+91-98765-43210 \\\\[2pt]\nBengaluru, India\n% === FROGGIE_HEADER_END ===\n\\switchcolumn\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\vspace*{2pt}\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{paracol}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nCloud Reliability Engineering\n\\vspace{8pt}\n\nDear SRE Hiring Manager,\n\\vspace{6pt}\n\nI am writing to apply for the Senior Site Reliability Engineer opening. My background combines Terraform infrastructure automation, Kubernetes observability, and calm incident leadership across 99.99\\% availability targets.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nIn my previous role, I automated multi-cluster canary rollouts and eliminated manual runbook bottlenecks, cutting mean time to recovery (MTTR) from 42 minutes to under 7 minutes across 60+ services.\n\nI am excited to bring proactive reliability engineering and crisp tooling directly to your cloud platform.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nI appreciate your time and look forward to discussing your infrastructure reliability goals.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0F766E',
  '#134E4A',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-crimson-tech',
  'Crimson Bold Engineering Letter',
  'Sharp crimson-accented header rule with confident contemporary typography for competitive engineering roles.',
  'Cover Letter • Colored',
  null,
  '% Template: Crimson Bold Engineering Letter
% Froggie Template ID: cl-crimson-tech
% Style: Crimson Bold Accent Letter
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.7in]{geometry}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{BE123C}
\definecolor{secondary}{HTML}{FFF1F2}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}

\begin{document}
% === FROGGIE_HEADER_START ===
\noindent\textcolor{accent}{\rule{\linewidth}{4pt}}\\[6pt]
\begin{flushleft}
  {\LARGE\bfseries\color{accent} Your Name} \\[3pt]
  {\small Frontend Architect \& UI Engineer} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India}
\end{flushleft}
{\color{accent}\hrule}
\vspace{10pt}
% === FROGGIE_HEADER_END ===

% Cover Letter Opening
\textbf{Hiring Manager} \\
Design Systems \& Web Experience
\vspace{8pt}

Dear Frontend Leadership,
\vspace{6pt}

I am excited to apply for the Lead Frontend Engineer role. I specialize in accessible design systems, snappy React state management, and performance-tuned web applications that feel effortless on every screen size.
% Core Experience & Impact Highlights
Across recent launches, I led component library unification across four product teams, improved Lighthouse performance scores from 68 to 97, and eliminated layout shifts across complex real-time editors.

Your investment in visual craft and engineering rigor makes this role an ideal fit for my strengths.
% Cover Letter Closing
Thank you for considering my application; I hope to chat with your team soon.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Crimson Bold Engineering Letter\n% Froggie Template ID: cl-crimson-tech\n% Style: Crimson Bold Accent Letter\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.7in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{BE123C}\n\\definecolor{secondary}{HTML}{FFF1F2}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\n\\begin{document}\n% === FROGGIE_HEADER_START ===\n\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]\n\\begin{flushleft}\n  {\\LARGE\\bfseries\\color{accent} Your Name} \\\\[3pt]\n  {\\small Frontend Architect \\& UI Engineer} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}\n\\end{flushleft}\n{\\color{accent}\\hrule}\n\\vspace{10pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nDesign Systems \\& Web Experience\n\\vspace{8pt}\n\nDear Frontend Leadership,\n\\vspace{6pt}\n\nI am excited to apply for the Lead Frontend Engineer role. I specialize in accessible design systems, snappy React state management, and performance-tuned web applications that feel effortless on every screen size.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nAcross recent launches, I led component library unification across four product teams, improved Lighthouse performance scores from 68 to 97, and eliminated layout shifts across complex real-time editors.\n\nYour investment in visual craft and engineering rigor makes this role an ideal fit for my strengths.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nThank you for considering my application; I hope to chat with your team soon.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#BE123C',
  '#FFF1F2',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-navy-photo',
  'Navy Executive Photo Letter',
  'Deep navy corporate header banner featuring circular portrait frame and authoritative letterhead balance.',
  'Cover Letter • With Photo',
  null,
  '% Template: Navy Executive Photo Letter
% Froggie Template ID: cl-navy-photo
% Style: Navy Banner + Portrait Cover Letter
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.6in]{geometry}
\usepackage{xcolor}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{1E3A8A}
\definecolor{secondary}{HTML}{EFF6FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}
\newcommand{\FroggieAvatar}[2]{%
  \IfFileExists{assets/avatar.png}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{assets/avatar.jpg}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{avatar.png}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{avatar.jpg}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{%
    \begin{tikzpicture}\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\draw[#1, line width=1pt] (0,0) circle (0.86cm);\node[text=#1, font=\footnotesize\bfseries] at (0,0) {PHOTO};\end{tikzpicture}%
  }}}}%
}

\begin{document}
% === FROGGIE_HEADER_START ===
\setlength{\fboxsep}{12pt}
\noindent\colorbox{accent}{\makebox[\dimexpr\textwidth-2\fboxsep\relax][l]{%
  \color{white}\hypersetup{urlcolor=white}%
  \begin{minipage}[c]{0.75\linewidth}
    {\LARGE\bfseries Your Name} \\[3pt]
    {\small\color{white} Product Manager --- FinTech} \\[5pt]
    {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India}
  \end{minipage}\hfill
  \begin{minipage}[c]{0.20\linewidth}
    \raggedleft\FroggieAvatar{white}{white}
  \end{minipage}%
}}
\vspace{12pt}
% === FROGGIE_HEADER_END ===

% Cover Letter Opening
\textbf{Hiring Manager} \\
Payments \& Merchant Experience
\vspace{8pt}

Dear Hiring Committee,
\vspace{6pt}

I am pleased to apply for the Senior Product Manager role within your Payments organization. With six years shipping B2B financial products, I combine crisp analytical rigor with empathetic customer discovery.
% Core Experience & Impact Highlights
Recently, I owned onboarding and instant reconciliation workflows for 45k+ merchants, lifting activation by 22\% while collaborating tightly with engineering, compliance, and risk teams to ship cleanly ahead of regulatory deadlines.

I look forward to bringing customer-obsessed execution and clear prioritization to your product roadmap.
% Cover Letter Closing
Thank you for your consideration. I would welcome the opportunity to discuss your product vision.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Navy Executive Photo Letter\n% Froggie Template ID: cl-navy-photo\n% Style: Navy Banner + Portrait Cover Letter\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.6in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{1E3A8A}\n\\definecolor{secondary}{HTML}{EFF6FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n% === FROGGIE_HEADER_START ===\n\\setlength{\\fboxsep}{12pt}\n\\noindent\\colorbox{accent}{\\makebox[\\dimexpr\\textwidth-2\\fboxsep\\relax][l]{%\n  \\color{white}\\hypersetup{urlcolor=white}%\n  \\begin{minipage}[c]{0.75\\linewidth}\n    {\\LARGE\\bfseries Your Name} \\\\[3pt]\n    {\\small\\color{white} Product Manager --- FinTech} \\\\[5pt]\n    {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[c]{0.20\\linewidth}\n    \\raggedleft\\FroggieAvatar{white}{white}\n  \\end{minipage}%\n}}\n\\vspace{12pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nPayments \\& Merchant Experience\n\\vspace{8pt}\n\nDear Hiring Committee,\n\\vspace{6pt}\n\nI am pleased to apply for the Senior Product Manager role within your Payments organization. With six years shipping B2B financial products, I combine crisp analytical rigor with empathetic customer discovery.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nRecently, I owned onboarding and instant reconciliation workflows for 45k+ merchants, lifting activation by 22\\% while collaborating tightly with engineering, compliance, and risk teams to ship cleanly ahead of regulatory deadlines.\n\nI look forward to bringing customer-obsessed execution and clear prioritization to your product roadmap.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nThank you for your consideration. I would welcome the opportunity to discuss your product vision.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1E3A8A',
  '#EFF6FF',
  true,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-plum-photo',
  'Plum Modern Studio Photo Letter',
  'Soft plum letterhead strip with circular portrait badge tailored for Design, UX Research, and Creative leads.',
  'Cover Letter • With Photo',
  null,
  '% Template: Plum Modern Studio Photo Letter
% Froggie Template ID: cl-plum-photo
% Style: Plum Tint + Portrait Cover Letter
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.6in]{geometry}
\usepackage{xcolor}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{6D28D9}
\definecolor{secondary}{HTML}{F5F3FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}
\newcommand{\FroggieAvatar}[2]{%
  \IfFileExists{assets/avatar.png}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{assets/avatar.jpg}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{avatar.png}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{avatar.jpg}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{%
    \begin{tikzpicture}\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\draw[#1, line width=1pt] (0,0) circle (0.86cm);\node[text=#1, font=\footnotesize\bfseries] at (0,0) {PHOTO};\end{tikzpicture}%
  }}}}%
}

\begin{document}
% === FROGGIE_HEADER_START ===
\setlength{\fboxsep}{12pt}
\noindent\colorbox{secondary}{\makebox[\dimexpr\textwidth-2\fboxsep\relax][l]{%
  \color{black}\hypersetup{urlcolor=black}%
  \begin{minipage}[c]{0.75\linewidth}
    {\LARGE\bfseries Your Name} \\[3pt]
    {\small\color{accent} Senior Product Designer} \\[5pt]
    {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India}
  \end{minipage}\hfill
  \begin{minipage}[c]{0.20\linewidth}
    \raggedleft\FroggieAvatar{accent}{accent}
  \end{minipage}%
}}
\vspace{12pt}
% === FROGGIE_HEADER_END ===

% Cover Letter Opening
\textbf{Hiring Manager} \\
Product Design Studio
\vspace{8pt}

Dear Design Hiring Team,
\vspace{6pt}

I am thrilled to express interest in the Lead Product Designer position. Across five years designing enterprise SaaS workflows, I have championed clean typography, intuitive IA, and close designer-engineer collaboration.
% Core Experience & Impact Highlights
In my current role, I redesigned our core workspace navigation and interactive preview journeys, improving task completion speed by 37\% across desktop and mobile cohorts while scaling a multi-theme token system.

Your brand clarity and high bar for interaction quality inspire me, and I would love to contribute directly.
% Cover Letter Closing
Warm regards and thank you for your time—I look forward to sharing my portfolio live.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Plum Modern Studio Photo Letter\n% Froggie Template ID: cl-plum-photo\n% Style: Plum Tint + Portrait Cover Letter\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.6in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{6D28D9}\n\\definecolor{secondary}{HTML}{F5F3FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n% === FROGGIE_HEADER_START ===\n\\setlength{\\fboxsep}{12pt}\n\\noindent\\colorbox{secondary}{\\makebox[\\dimexpr\\textwidth-2\\fboxsep\\relax][l]{%\n  \\color{black}\\hypersetup{urlcolor=black}%\n  \\begin{minipage}[c]{0.75\\linewidth}\n    {\\LARGE\\bfseries Your Name} \\\\[3pt]\n    {\\small\\color{accent} Senior Product Designer} \\\\[5pt]\n    {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[c]{0.20\\linewidth}\n    \\raggedleft\\FroggieAvatar{accent}{accent}\n  \\end{minipage}%\n}}\n\\vspace{12pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nProduct Design Studio\n\\vspace{8pt}\n\nDear Design Hiring Team,\n\\vspace{6pt}\n\nI am thrilled to express interest in the Lead Product Designer position. Across five years designing enterprise SaaS workflows, I have championed clean typography, intuitive IA, and close designer-engineer collaboration.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nIn my current role, I redesigned our core workspace navigation and interactive preview journeys, improving task completion speed by 37\\% across desktop and mobile cohorts while scaling a multi-theme token system.\n\nYour brand clarity and high bar for interaction quality inspire me, and I would love to contribute directly.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nWarm regards and thank you for your time—I look forward to sharing my portfolio live.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#6D28D9',
  '#F5F3FF',
  true,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();

insert into public.templates (
  id, name, description, category, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-slate-photo',
  'Ocean Slate Two-Column Photo Letter',
  'Clean light sky-blue contact rail with circular headshot paired alongside refined cover letter typography.',
  'Cover Letter • With Photo',
  null,
  '% Template: Ocean Slate Two-Column Photo Letter
% Froggie Template ID: cl-slate-photo
% Style: Two-Column Light Blue Sidebar + Photo Letter
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[11pt,a4paper]{article}
\usepackage[margin=0.5in]{geometry}
\usepackage{xcolor}
\usepackage{paracol}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{0369A1}
\definecolor{secondary}{HTML}{F0F9FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\linespread{1.15}
\AddToHook{shipout/background}{%
  \begin{tikzpicture}[remember picture,overlay]%
    \fill[secondary] (current page.north west) rectangle ([xshift=0.355\paperwidth]current page.south west);%
  \end{tikzpicture}%
}
\newcommand{\FroggieAvatar}[2]{%
  \IfFileExists{assets/avatar.png}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{assets/avatar.jpg}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{avatar.png}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{\IfFileExists{avatar.jpg}{%
    \begin{tikzpicture}\clip (0,0) circle (0.88cm);\node at (0,0) {\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\end{tikzpicture}%
  }{%
    \begin{tikzpicture}\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\draw[#1, line width=1pt] (0,0) circle (0.86cm);\node[text=#1, font=\footnotesize\bfseries] at (0,0) {PHOTO};\end{tikzpicture}%
  }}}}%
}

\begin{document}
\columnratio{0.31}
\setlength{\columnsep}{24pt}
\begin{paracol}{2}
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\begin{center}
  \FroggieAvatar{accent}{accent}
\end{center}
\vspace{4pt}
% === FROGGIE_HEADER_START ===
{\Large\bfseries Your Name} \\[3pt]
{\small\color{accent} Data Scientist \& Analytics Lead} \\[10pt]
{\small\bfseries\color{accent} CONTACT} \\[4pt]
\small
\href{mailto:you@example.com}{you@example.com} \\[2pt]
+91-98765-43210 \\[2pt]
Bengaluru, India
% === FROGGIE_HEADER_END ===
\switchcolumn
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\vspace*{2pt}
% Cover Letter Opening
\textbf{Hiring Manager} \\
Decision Science \& ML Group
\vspace{8pt}

Dear Hiring Manager,
\vspace{6pt}

I am excited to apply for the Senior Data Scientist role. My work connects causal experimentation, forecasting models, and clear executive storytelling to unlock measurable revenue and retention gains.
% Core Experience & Impact Highlights
Over recent quarters, I built churn-propensity scoring and experimentation frameworks across 800k active accounts, driving an 11\% uplift in annual renewals while automating clean monitoring pipelines in SQL and Python.

I am eager to help your Decision Science team turn rich behavioral signals into high-confidence product bets.
% Cover Letter Closing
Thank you for reviewing my letter; I look forward to connecting with your team.
\vspace{10pt}

Sincerely, \\[6pt]
\textbf{Your Name}
\end{paracol}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Ocean Slate Two-Column Photo Letter\n% Froggie Template ID: cl-slate-photo\n% Style: Two-Column Light Blue Sidebar + Photo Letter\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[11pt,a4paper]{article}\n\\usepackage[margin=0.5in]{geometry}\n\\usepackage{xcolor}\n\\usepackage{paracol}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{0369A1}\n\\definecolor{secondary}{HTML}{F0F9FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\linespread{1.15}\n\\AddToHook{shipout/background}{%\n  \\begin{tikzpicture}[remember picture,overlay]%\n    \\fill[secondary] (current page.north west) rectangle ([xshift=0.355\\paperwidth]current page.south west);%\n  \\end{tikzpicture}%\n}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n\\columnratio{0.31}\n\\setlength{\\columnsep}{24pt}\n\\begin{paracol}{2}\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\begin{center}\n  \\FroggieAvatar{accent}{accent}\n\\end{center}\n\\vspace{4pt}\n% === FROGGIE_HEADER_START ===\n{\\Large\\bfseries Your Name} \\\\[3pt]\n{\\small\\color{accent} Data Scientist \\& Analytics Lead} \\\\[10pt]\n{\\small\\bfseries\\color{accent} CONTACT} \\\\[4pt]\n\\small\n\\href{mailto:you@example.com}{you@example.com} \\\\[2pt]\n+91-98765-43210 \\\\[2pt]\nBengaluru, India\n% === FROGGIE_HEADER_END ===\n\\switchcolumn\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\vspace*{2pt}\n\\input{sections/opening}\n\\input{sections/body}\n\\input{sections/closing}\n\\end{paracol}\n\\end{document}\n"},{"path":"sections/opening.tex","content":"% Cover Letter Opening\n\\textbf{Hiring Manager} \\\\\nDecision Science \\& ML Group\n\\vspace{8pt}\n\nDear Hiring Manager,\n\\vspace{6pt}\n\nI am excited to apply for the Senior Data Scientist role. My work connects causal experimentation, forecasting models, and clear executive storytelling to unlock measurable revenue and retention gains.\n"},{"path":"sections/body.tex","content":"% Core Experience & Impact Highlights\nOver recent quarters, I built churn-propensity scoring and experimentation frameworks across 800k active accounts, driving an 11\\% uplift in annual renewals while automating clean monitoring pipelines in SQL and Python.\n\nI am eager to help your Decision Science team turn rich behavioral signals into high-confidence product bets.\n"},{"path":"sections/closing.tex","content":"% Cover Letter Closing\nThank you for reviewing my letter; I look forward to connecting with your team.\n\\vspace{10pt}\n\nSincerely, \\\\[6pt]\n\\textbf{Your Name}\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0369A1',
  '#F0F9FF',
  true,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  thumbnail_url = case when public.templates.thumbnail_url like 'http%' then public.templates.thumbnail_url else excluded.thumbnail_url end,
  tex_source = excluded.tex_source,
  files = excluded.files,
  entry_file = excluded.entry_file,
  folders = excluded.folders,
  accent_hex = excluded.accent_hex,
  secondary_hex = excluded.secondary_hex,
  supports_photo = excluded.supports_photo,
  is_published = excluded.is_published,
  updated_at = now();
