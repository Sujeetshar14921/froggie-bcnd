-- Froggie Platform — Seed 20 Diverse Resume Templates (Simple, Colored, Profile Photo)
-- Includes explicit PostgreSQL role grants so Supabase service_role and clients have table privileges.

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
  'classic',
  'Jake''s LaTeX Classic',
  'Clean single-column monochrome ATS resume layout optimized for software engineering roles.',
  'Simple & ATS',
  null,
  '% Template: Jake''s LaTeX Classic
% Froggie Template ID: classic
% Style: Single-Column Classic Monochrome
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.55in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{171D16}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\scshape}{}{0pt}{#1}[{\vspace{1.5pt}\hrule height 0.6pt}]
\titlespacing*{\section}{0pt}{8pt}{4pt}
% === FROGGIE_HEADER_START ===
\begin{center}
  {\LARGE\bfseries Your Name} \\[2pt]
  {\small Software Engineer • Backend \& Distributed Systems} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\end{center}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Software Engineer focused on building resilient APIs, low-latency backend services, and clean developer tooling.
\section*{Experience}
\textbf{Software Engineer --- CloudScale Systems} \hfill Jun 2024 -- Present
\begin{itemize}
  \item Engineered Go and PostgreSQL microservices handling 18k RPS at p99 latency under 24 ms.
  \item Automated CI/CD test pipelines with Docker and GitHub Actions, cutting release lead time by 42\%.
\end{itemize}
\section*{Projects}
\textbf{Distributed Task Queue} (Go, PostgreSQL, Docker) \hfill \href{https://github.com/example/task-queue}{Live Demo}
\begin{itemize}
  \item Built an idempotent worker scheduler with exponential backoff, dead-letter retries, and Prometheus metrics.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} TypeScript, Go, Python, SQL \\
\textbf{Frameworks:} React, Node.js, Express \\
\textbf{Tools \& Platforms:} PostgreSQL, Docker, Kubernetes, Linux, Git
\section*{Education}
\textbf{National Institute of Technology} \hfill 2020 -- 2024 \\
B.Tech in Computer Science \& Engineering \textbar{} CGPA: 8.9/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Jake''s LaTeX Classic\n% Froggie Template ID: classic\n% Style: Single-Column Classic Monochrome\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.55in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{171D16}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\scshape}{}{0pt}{#1}[{\\vspace{1.5pt}\\hrule height 0.6pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\begin{center}\n  {\\LARGE\\bfseries Your Name} \\\\[2pt]\n  {\\small Software Engineer • Backend \\& Distributed Systems} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\end{center}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nSoftware Engineer focused on building resilient APIs, low-latency backend services, and clean developer tooling.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Software Engineer --- CloudScale Systems} \\hfill Jun 2024 -- Present\n\\begin{itemize}\n  \\item Engineered Go and PostgreSQL microservices handling 18k RPS at p99 latency under 24 ms.\n  \\item Automated CI/CD test pipelines with Docker and GitHub Actions, cutting release lead time by 42\\%.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Distributed Task Queue} (Go, PostgreSQL, Docker) \\hfill \\href{https://github.com/example/task-queue}{Live Demo}\n\\begin{itemize}\n  \\item Built an idempotent worker scheduler with exponential backoff, dead-letter retries, and Prometheus metrics.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} TypeScript, Go, Python, SQL \\\\\n\\textbf{Frameworks:} React, Node.js, Express \\\\\n\\textbf{Tools \\& Platforms:} PostgreSQL, Docker, Kubernetes, Linux, Git\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{National Institute of Technology} \\hfill 2020 -- 2024 \\\\\nB.Tech in Computer Science \\& Engineering \\textbar{} CGPA: 8.9/10\n"}]'::jsonb,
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
  'minimal',
  'Swiss Typographic Minimal',
  'Left-aligned modern monochrome grid with generous whitespace and crisp hierarchy.',
  'Simple & ATS',
  null,
  '% Template: Swiss Typographic Minimal
% Froggie Template ID: minimal
% Style: Minimal Left-Aligned Sans
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.6in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{1F2937}
\definecolor{secondary}{HTML}{F9FAFB}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{#1}[{\vspace{1.5pt}\color{accent}\hrule height 0.4pt}]
\titlespacing*{\section}{0pt}{8pt}{4pt}
% === FROGGIE_HEADER_START ===
\begin{flushleft}
  {\LARGE\bfseries Your Name} \\[2pt]
  {\small Full-Stack Developer • Product Engineering} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\end{flushleft}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Product-minded Full-Stack Developer delivering accessible TypeScript interfaces and reliable cloud APIs.
\section*{Experience}
\textbf{Full-Stack Engineer --- Flowstack Labs} \hfill Jan 2024 -- Present
\begin{itemize}
  \item Led migration to React 18 and Redux Toolkit, reducing core bundle size by 31\%.
  \item Designed REST APIs with Zod validation and Postgres row-level security for 45k monthly active users.
\end{itemize}
\section*{Projects}
\textbf{Collaborative Markdown Studio} (TypeScript, React, Supabase) \hfill \href{https://github.com/example/md-studio}{Live Demo}
\begin{itemize}
  \item Implemented conflict-free document versioning, keyboard shortcuts, and PDF export.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} TypeScript, JavaScript, SQL, HTML/CSS \\
\textbf{Frameworks:} React, Next.js, Tailwind CSS, Express \\
\textbf{Tools \& Platforms:} Git, Docker, Playwright, Vite
\section*{Education}
\textbf{Delhi Technological University} \hfill 2020 -- 2024 \\
B.Tech in Software Engineering \textbar{} CGPA: 8.7/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Swiss Typographic Minimal\n% Froggie Template ID: minimal\n% Style: Minimal Left-Aligned Sans\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.6in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{1F2937}\n\\definecolor{secondary}{HTML}{F9FAFB}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{#1}[{\\vspace{1.5pt}\\color{accent}\\hrule height 0.4pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\begin{flushleft}\n  {\\LARGE\\bfseries Your Name} \\\\[2pt]\n  {\\small Full-Stack Developer • Product Engineering} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\end{flushleft}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nProduct-minded Full-Stack Developer delivering accessible TypeScript interfaces and reliable cloud APIs.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Full-Stack Engineer --- Flowstack Labs} \\hfill Jan 2024 -- Present\n\\begin{itemize}\n  \\item Led migration to React 18 and Redux Toolkit, reducing core bundle size by 31\\%.\n  \\item Designed REST APIs with Zod validation and Postgres row-level security for 45k monthly active users.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Collaborative Markdown Studio} (TypeScript, React, Supabase) \\hfill \\href{https://github.com/example/md-studio}{Live Demo}\n\\begin{itemize}\n  \\item Implemented conflict-free document versioning, keyboard shortcuts, and PDF export.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} TypeScript, JavaScript, SQL, HTML/CSS \\\\\n\\textbf{Frameworks:} React, Next.js, Tailwind CSS, Express \\\\\n\\textbf{Tools \\& Platforms:} Git, Docker, Playwright, Vite\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{Delhi Technological University} \\hfill 2020 -- 2024 \\\\\nB.Tech in Software Engineering \\textbar{} CGPA: 8.7/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1F2937',
  '#F9FAFB',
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
  'compact',
  '1-Page Dense Compact',
  'Tight-margin monochrome template tailored to fit extensive internships and projects onto 1 A4 page.',
  'Simple & ATS',
  null,
  '% Template: 1-Page Dense Compact
% Froggie Template ID: compact
% Style: Compact 1-Page ATS Monochrome
\documentclass[9pt,a4paper]{article}
\usepackage[margin=0.42in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{171D16}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\setlist[itemize]{noitemsep, topsep=1pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\scshape}{}{0pt}{#1}[{\vspace{1.5pt}\hrule height 0.6pt}]
\titlespacing*{\section}{0pt}{6pt}{3pt}
% === FROGGIE_HEADER_START ===
\begin{center}
  {\LARGE\bfseries Your Name} \\[2pt]
  {\small Backend Engineer • High-Throughput Systems} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\end{center}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Backend specialist experienced in event-driven pipelines, database indexing, and production observability.
\section*{Experience}
\textbf{Software Engineer II --- PayGrid Technologies} \hfill Jul 2023 -- Present
\begin{itemize}
  \item Optimized PostgreSQL query plans and composite indexes, improving checkout API throughput by 2.4x.
  \item Built idempotent webhook dispatchers processing 1.2M daily settlement events with 99.98\% reliability.
\end{itemize}
\section*{Projects}
\textbf{Telemetry Ingestion Pipeline} (Go, Kafka, ClickHouse) \hfill \href{https://github.com/example/telemetry}{Live Demo}
\begin{itemize}
  \item Designed batched ingestion consumers sustaining 90k events/sec on a single node.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} Go, Python, Java, SQL \\
\textbf{Frameworks:} gRPC, Express, FastAPI \\
\textbf{Tools \& Platforms:} Kafka, Docker, Kubernetes, AWS, Grafana
\section*{Education}
\textbf{IIIT Hyderabad} \hfill 2019 -- 2023 \\
B.Tech in Computer Science \textbar{} CGPA: 9.1/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: 1-Page Dense Compact\n% Froggie Template ID: compact\n% Style: Compact 1-Page ATS Monochrome\n\\documentclass[9pt,a4paper]{article}\n\\usepackage[margin=0.42in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{171D16}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\setlist[itemize]{noitemsep, topsep=1pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\scshape}{}{0pt}{#1}[{\\vspace{1.5pt}\\hrule height 0.6pt}]\n\\titlespacing*{\\section}{0pt}{6pt}{3pt}\n% === FROGGIE_HEADER_START ===\n\\begin{center}\n  {\\LARGE\\bfseries Your Name} \\\\[2pt]\n  {\\small Backend Engineer • High-Throughput Systems} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\end{center}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nBackend specialist experienced in event-driven pipelines, database indexing, and production observability.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Software Engineer II --- PayGrid Technologies} \\hfill Jul 2023 -- Present\n\\begin{itemize}\n  \\item Optimized PostgreSQL query plans and composite indexes, improving checkout API throughput by 2.4x.\n  \\item Built idempotent webhook dispatchers processing 1.2M daily settlement events with 99.98\\% reliability.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Telemetry Ingestion Pipeline} (Go, Kafka, ClickHouse) \\hfill \\href{https://github.com/example/telemetry}{Live Demo}\n\\begin{itemize}\n  \\item Designed batched ingestion consumers sustaining 90k events/sec on a single node.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Go, Python, Java, SQL \\\\\n\\textbf{Frameworks:} gRPC, Express, FastAPI \\\\\n\\textbf{Tools \\& Platforms:} Kafka, Docker, Kubernetes, AWS, Grafana\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{IIIT Hyderabad} \\hfill 2019 -- 2023 \\\\\nB.Tech in Computer Science \\textbar{} CGPA: 9.1/10\n"}]'::jsonb,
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
  'academic-cv',
  'Academic & Research CV',
  'Structured black-and-white CV layout with dedicated Publications & Research sections for MS/PhD.',
  'Simple & ATS',
  null,
  '% Template: Academic \& Research CV
% Froggie Template ID: academic-cv
% Style: Academic Research Monochrome CV
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.6in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{111827}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\scshape}{}{0pt}{#1}[{\vspace{1.5pt}\hrule height 0.6pt}]
\titlespacing*{\section}{0pt}{8pt}{4pt}
% === FROGGIE_HEADER_START ===
\begin{center}
  {\LARGE\bfseries Your Name} \\[2pt]
  {\small ML Systems Researcher • Graduate Applicant} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\end{center}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Researcher focused on efficient transformer inference, quantization benchmarks, and reproducible training pipelines.
\section*{Experience}
\textbf{Undergraduate Research Assistant --- Vision \& Language Lab} \hfill Aug 2023 -- May 2025
\begin{itemize}
  \item Co-authored sparse attention kernels reducing GPU memory footprint by 36\% across 7B-parameter models.
  \item Curated multi-domain evaluation suites covering 12k benchmark prompts with automated significance testing.
\end{itemize}
\section*{Projects}
\textbf{QuantEval Open Benchmark} (Python, PyTorch, CUDA) \hfill \href{https://github.com/example/quanteval}{Live Demo}
\begin{itemize}
  \item Open-sourced evaluation harness adopted by 400+ researchers for 4-bit LLM accuracy audits.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} Python, C++, LaTeX, SQL \\
\textbf{Frameworks:} PyTorch, JAX, HuggingFace, NumPy \\
\textbf{Tools \& Platforms:} Weights \& Biases, Slurm, Docker, Git
\section*{Education}
\textbf{Indian Institute of Technology Bombay} \hfill 2021 -- 2025 \\
B.Tech (Hons) in Computer Science \textbar{} CGPA: 9.3/10
\section*{Publications}
\textbf{Token-Aware Structured Pruning for Edge LLMs} --- Workshop Track, NeurIPS 2024 (Second Author).
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Academic \\& Research CV\n% Froggie Template ID: academic-cv\n% Style: Academic Research Monochrome CV\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.6in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{111827}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\scshape}{}{0pt}{#1}[{\\vspace{1.5pt}\\hrule height 0.6pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\begin{center}\n  {\\LARGE\\bfseries Your Name} \\\\[2pt]\n  {\\small ML Systems Researcher • Graduate Applicant} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\end{center}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\input{sections/publications}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nResearcher focused on efficient transformer inference, quantization benchmarks, and reproducible training pipelines.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Undergraduate Research Assistant --- Vision \\& Language Lab} \\hfill Aug 2023 -- May 2025\n\\begin{itemize}\n  \\item Co-authored sparse attention kernels reducing GPU memory footprint by 36\\% across 7B-parameter models.\n  \\item Curated multi-domain evaluation suites covering 12k benchmark prompts with automated significance testing.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{QuantEval Open Benchmark} (Python, PyTorch, CUDA) \\hfill \\href{https://github.com/example/quanteval}{Live Demo}\n\\begin{itemize}\n  \\item Open-sourced evaluation harness adopted by 400+ researchers for 4-bit LLM accuracy audits.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Python, C++, LaTeX, SQL \\\\\n\\textbf{Frameworks:} PyTorch, JAX, HuggingFace, NumPy \\\\\n\\textbf{Tools \\& Platforms:} Weights \\& Biases, Slurm, Docker, Git\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{Indian Institute of Technology Bombay} \\hfill 2021 -- 2025 \\\\\nB.Tech (Hons) in Computer Science \\textbar{} CGPA: 9.3/10\n"},{"path":"sections/publications.tex","content":"\\section*{Publications}\n\\textbf{Token-Aware Structured Pruning for Edge LLMs} --- Workshop Track, NeurIPS 2024 (Second Author).\n"}]'::jsonb,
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
  'fresher-clean',
  'Campus & Fresher Clean',
  'Education-first ATS-ready monochrome layout built for internships, freshers, and campus placements.',
  'Simple & ATS',
  null,
  '% Template: Campus \& Fresher Clean
% Froggie Template ID: fresher-clean
% Style: Education-First Fresher Monochrome
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.55in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{334155}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\scshape}{}{0pt}{#1}[{\vspace{1.5pt}\hrule height 0.6pt}]
\titlespacing*{\section}{0pt}{8pt}{4pt}
% === FROGGIE_HEADER_START ===
\begin{flushleft}
  {\LARGE\bfseries Your Name} \\[2pt]
  {\small Computer Science Graduate • SDE Aspirant} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\end{flushleft}
% === FROGGIE_HEADER_END ===

\section*{Summary}
2026 CS graduate with strong DSA fundamentals, 2 internships, and deployed full-stack projects.
\section*{Education}
\textbf{Vellore Institute of Technology} \hfill 2022 -- 2026 \\
B.Tech in Computer Science \& Engineering \textbar{} CGPA: 9.0/10
\section*{Experience}
\textbf{Software Engineering Intern --- finEdge Digital} \hfill May 2025 -- Jul 2025
\begin{itemize}
  \item Built React analytics dashboards integrated with Express REST endpoints for 8k SME merchants.
  \item Added Jest \& Playwright integration specs, increasing core module coverage from 48\% to 86\%.
\end{itemize}
\section*{Projects}
\textbf{Mock Interview \& ATS Grader} (TypeScript, React, Express, Supabase) \hfill \href{https://github.com/example/ats-grader}{Live Demo}
\begin{itemize}
  \item Engineered PDF/DOCX keyword parser and Web Speech voice interview loop with integrity scoring.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} C++, TypeScript, Python, SQL \\
\textbf{Frameworks:} React, Node.js, Express, Tailwind CSS \\
\textbf{Tools \& Platforms:} PostgreSQL, Git, Docker, Postman
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Campus \\& Fresher Clean\n% Froggie Template ID: fresher-clean\n% Style: Education-First Fresher Monochrome\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.55in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{334155}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\scshape}{}{0pt}{#1}[{\\vspace{1.5pt}\\hrule height 0.6pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\begin{flushleft}\n  {\\LARGE\\bfseries Your Name} \\\\[2pt]\n  {\\small Computer Science Graduate • SDE Aspirant} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\end{flushleft}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/education}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\n2026 CS graduate with strong DSA fundamentals, 2 internships, and deployed full-stack projects.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Software Engineering Intern --- finEdge Digital} \\hfill May 2025 -- Jul 2025\n\\begin{itemize}\n  \\item Built React analytics dashboards integrated with Express REST endpoints for 8k SME merchants.\n  \\item Added Jest \\& Playwright integration specs, increasing core module coverage from 48\\% to 86\\%.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Mock Interview \\& ATS Grader} (TypeScript, React, Express, Supabase) \\hfill \\href{https://github.com/example/ats-grader}{Live Demo}\n\\begin{itemize}\n  \\item Engineered PDF/DOCX keyword parser and Web Speech voice interview loop with integrity scoring.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} C++, TypeScript, Python, SQL \\\\\n\\textbf{Frameworks:} React, Node.js, Express, Tailwind CSS \\\\\n\\textbf{Tools \\& Platforms:} PostgreSQL, Git, Docker, Postman\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{Vellore Institute of Technology} \\hfill 2022 -- 2026 \\\\\nB.Tech in Computer Science \\& Engineering \\textbar{} CGPA: 9.0/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#334155',
  '#F8FAFC',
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
  'finance-consulting',
  'Consulting & Finance Classic',
  'Conservative executive black-and-white template crafted for Finance, Strategy, and Business Analysts.',
  'Simple & ATS',
  null,
  '% Template: Consulting \& Finance Classic
% Froggie Template ID: finance-consulting
% Style: Finance \& Strategy Executive Monochrome
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.55in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{1E293B}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries}{}{0pt}{\MakeUppercase{#1}}[{\vspace{1.5pt}\hrule height 1pt}]
\titlespacing*{\section}{0pt}{8pt}{4pt}
% === FROGGIE_HEADER_START ===
\begin{center}
  {\LARGE\bfseries Your Name} \\[2pt]
  {\small Business \& Financial Analyst • Strategy Operations} \\[2pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\end{center}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Analytical problem-solver skilled in financial modeling, cohort SQL analysis, and executive P\&L reporting.
\section*{Experience}
\textbf{Associate Strategy Analyst --- Apex Advisory Partners} \hfill Jul 2024 -- Present
\begin{itemize}
  \item Modeled unit economics and 3-year DCF projections across 6 SaaS buyout targets totaling \$180M EV.
  \item Automated weekly KPI reconciliation in SQL and Python, saving 11 analyst hours every week.
\end{itemize}
\section*{Projects}
\textbf{SaaS Retention \& Cohort Engine} (SQL, Python, PowerBI) \hfill \href{https://github.com/example/cohort-engine}{Live Demo}
\begin{itemize}
  \item Built net-dollar-retention forecast curves predicting churn risk 60 days in advance.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} SQL, Python, Excel VBA \\
\textbf{Frameworks:} Pandas, NumPy, Statistical Modeling \\
\textbf{Tools \& Platforms:} PowerBI, Tableau, Bloomberg Terminal, Git
\section*{Education}
\textbf{St. Xavier''s / IIM Indore IPM} \hfill 2020 -- 2024 \\
B.A. (Hons) Economics \& Quantitative Finance \textbar{} CGPA: 3.85/4.0
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Consulting \\& Finance Classic\n% Froggie Template ID: finance-consulting\n% Style: Finance \\& Strategy Executive Monochrome\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.55in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{1E293B}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{1.5pt}\\hrule height 1pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\begin{center}\n  {\\LARGE\\bfseries Your Name} \\\\[2pt]\n  {\\small Business \\& Financial Analyst • Strategy Operations} \\\\[2pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\end{center}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nAnalytical problem-solver skilled in financial modeling, cohort SQL analysis, and executive P\\&L reporting.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Associate Strategy Analyst --- Apex Advisory Partners} \\hfill Jul 2024 -- Present\n\\begin{itemize}\n  \\item Modeled unit economics and 3-year DCF projections across 6 SaaS buyout targets totaling \\$180M EV.\n  \\item Automated weekly KPI reconciliation in SQL and Python, saving 11 analyst hours every week.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{SaaS Retention \\& Cohort Engine} (SQL, Python, PowerBI) \\hfill \\href{https://github.com/example/cohort-engine}{Live Demo}\n\\begin{itemize}\n  \\item Built net-dollar-retention forecast curves predicting churn risk 60 days in advance.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} SQL, Python, Excel VBA \\\\\n\\textbf{Frameworks:} Pandas, NumPy, Statistical Modeling \\\\\n\\textbf{Tools \\& Platforms:} PowerBI, Tableau, Bloomberg Terminal, Git\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{St. Xavier''s / IIM Indore IPM} \\hfill 2020 -- 2024 \\\\\nB.A. (Hons) Economics \\& Quantitative Finance \\textbar{} CGPA: 3.85/4.0\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1E293B',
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
  'emerald-header',
  'Emerald Accent Stripe',
  'Crisp single-column A4 resume with a signature emerald top border and modern green headings.',
  'Colored Modern',
  null,
  '% Template: Emerald Accent Stripe
% Froggie Template ID: emerald-header
% Style: Single-Column Top Emerald Stripe
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.55in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{059669}
\definecolor{secondary}{HTML}{ECFDF5}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
% === FROGGIE_HEADER_START ===
\noindent\textcolor{accent}{\rule{\linewidth}{4pt}}\\[6pt]
{\LARGE\bfseries\color{accent} Your Name} \\[2pt]
{\small Senior Software Engineer • Cloud Platforms} \\[3pt]
{\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\vspace{4pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Engineer building reliable cloud infrastructure, developer platforms, and high-throughput web APIs.
\section*{Experience}
\textbf{Senior Software Engineer --- GreenGrid Cloud} \hfill Mar 2023 -- Present
\begin{itemize}
  \item Architected multi-tenant job runner scaling cleanly to 50k concurrent builds per day.
  \item Reduced AWS compute spend by 28\% through spot autoscaling and request batching.
\end{itemize}
\section*{Projects}
\textbf{Zero-Downtime Schema Migrator} (Go, PostgreSQL, GitHub Actions) \hfill \href{https://github.com/example/schema-migrator}{Live Demo}
\begin{itemize}
  \item Verified online DDL lock safety automatically before production rollout.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} Go, TypeScript, SQL, Bash \\
\textbf{Frameworks:} Node.js, React, Express \\
\textbf{Tools \& Platforms:} AWS, Terraform, Docker, Kubernetes, PostgreSQL
\section*{Education}
\textbf{NIT Surathkal} \hfill 2019 -- 2023 \\
B.Tech in Information Technology \textbar{} CGPA: 8.8/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Emerald Accent Stripe\n% Froggie Template ID: emerald-header\n% Style: Single-Column Top Emerald Stripe\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.55in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{059669}\n\\definecolor{secondary}{HTML}{ECFDF5}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]\n{\\LARGE\\bfseries\\color{accent} Your Name} \\\\[2pt]\n{\\small Senior Software Engineer • Cloud Platforms} \\\\[3pt]\n{\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\vspace{4pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nEngineer building reliable cloud infrastructure, developer platforms, and high-throughput web APIs.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Senior Software Engineer --- GreenGrid Cloud} \\hfill Mar 2023 -- Present\n\\begin{itemize}\n  \\item Architected multi-tenant job runner scaling cleanly to 50k concurrent builds per day.\n  \\item Reduced AWS compute spend by 28\\% through spot autoscaling and request batching.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Zero-Downtime Schema Migrator} (Go, PostgreSQL, GitHub Actions) \\hfill \\href{https://github.com/example/schema-migrator}{Live Demo}\n\\begin{itemize}\n  \\item Verified online DDL lock safety automatically before production rollout.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Go, TypeScript, SQL, Bash \\\\\n\\textbf{Frameworks:} Node.js, React, Express \\\\\n\\textbf{Tools \\& Platforms:} AWS, Terraform, Docker, Kubernetes, PostgreSQL\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{NIT Surathkal} \\hfill 2019 -- 2023 \\\\\nB.Tech in Information Technology \\textbar{} CGPA: 8.8/10\n"}]'::jsonb,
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
  'indigo-two-col',
  'Indigo Two-Column Split',
  'Modern 34/66 two-column layout with soft indigo sidebar for Skills & Education beside deep Experience.',
  'Colored Two-Column',
  null,
  '% Template: Indigo Two-Column Split
% Froggie Template ID: indigo-two-col
% Style: Two-Column Tinted Indigo Sidebar
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.45in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{paracol}
\usepackage{tikz}
\usepackage{hyperref}
\definecolor{accent}{HTML}{4F46E5}
\definecolor{secondary}{HTML}{EEF2FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\AddToHook{shipout/background}{%
  \begin{tikzpicture}[remember picture,overlay]%
    \fill[secondary] (current page.north west) rectangle ([xshift=0.365\paperwidth]current page.south west);%
  \end{tikzpicture}%
}

\begin{document}
\columnratio{0.33}
\setlength{\columnsep}{24pt}
\begin{paracol}{2}
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\titleformat{name=\section,numberless}{\small\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{1.5pt}\color{accent}\hrule height 0.5pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
% === FROGGIE_HEADER_START ===
{\Large\bfseries Your Name} \\[3pt]
{\small Full-Stack Architect • TypeScript \& Distributed APIs} \\[6pt]
\small
\href{mailto:you@example.com}{you@example.com} \\
+91-98765-43210 \\
Bengaluru, India \\
\href{https://github.com/username}{GitHub}
% === FROGGIE_HEADER_END ===

\section*{Technical Skills}
\textbf{Languages:} TypeScript, JavaScript, Python, SQL \\
\textbf{Frameworks:} React, Next.js, NestJS, Tailwind CSS \\
\textbf{Tools \& Platforms:} PostgreSQL, Docker, Vercel, Cloudflare
\section*{Education}
\textbf{BITS Pilani} \hfill 2019 -- 2023 \\
B.E. in Computer Science \textbar{} CGPA: 8.9/10
\switchcolumn
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{8pt}{5pt}
\section*{Summary}
Architecting responsive web applications and scalable backend systems end-to-end.
\section*{Experience}
\textbf{Lead Full-Stack Engineer --- PulseCommerce} \hfill Feb 2023 -- Present
\begin{itemize}
  \item Delivered checkout v2 across 120+ enterprise storefronts, boosting conversion by 14\%.
  \item Standardized GraphQL \& REST error contracts shared between backend and mobile teams.
\end{itemize}
\section*{Projects}
\textbf{Realtime Storefront Debugger} (TypeScript, WebSockets, React) \hfill \href{https://github.com/example/storefront-debug}{Live Demo}
\begin{itemize}
  \item Built live payload inspector tracing latency hops across edge workers and origin DB.
\end{itemize}
\end{paracol}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Indigo Two-Column Split\n% Froggie Template ID: indigo-two-col\n% Style: Two-Column Tinted Indigo Sidebar\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.45in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{paracol}\n\\usepackage{tikz}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{4F46E5}\n\\definecolor{secondary}{HTML}{EEF2FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\AddToHook{shipout/background}{%\n  \\begin{tikzpicture}[remember picture,overlay]%\n    \\fill[secondary] (current page.north west) rectangle ([xshift=0.365\\paperwidth]current page.south west);%\n  \\end{tikzpicture}%\n}\n\n\\begin{document}\n\\columnratio{0.33}\n\\setlength{\\columnsep}{24pt}\n\\begin{paracol}{2}\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\titleformat{name=\\section,numberless}{\\small\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{1.5pt}\\color{accent}\\hrule height 0.5pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n% === FROGGIE_HEADER_START ===\n{\\Large\\bfseries Your Name} \\\\[3pt]\n{\\small Full-Stack Architect • TypeScript \\& Distributed APIs} \\\\[6pt]\n\\small\n\\href{mailto:you@example.com}{you@example.com} \\\\\n+91-98765-43210 \\\\\nBengaluru, India \\\\\n\\href{https://github.com/username}{GitHub}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/skills}\n\\input{sections/education}\n\\switchcolumn\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{5pt}\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\end{paracol}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nArchitecting responsive web applications and scalable backend systems end-to-end.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Lead Full-Stack Engineer --- PulseCommerce} \\hfill Feb 2023 -- Present\n\\begin{itemize}\n  \\item Delivered checkout v2 across 120+ enterprise storefronts, boosting conversion by 14\\%.\n  \\item Standardized GraphQL \\& REST error contracts shared between backend and mobile teams.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Realtime Storefront Debugger} (TypeScript, WebSockets, React) \\hfill \\href{https://github.com/example/storefront-debug}{Live Demo}\n\\begin{itemize}\n  \\item Built live payload inspector tracing latency hops across edge workers and origin DB.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} TypeScript, JavaScript, Python, SQL \\\\\n\\textbf{Frameworks:} React, Next.js, NestJS, Tailwind CSS \\\\\n\\textbf{Tools \\& Platforms:} PostgreSQL, Docker, Vercel, Cloudflare\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{BITS Pilani} \\hfill 2019 -- 2023 \\\\\nB.E. in Computer Science \\textbar{} CGPA: 8.9/10\n"}]'::jsonb,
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
  'teal-sidebar',
  'Teal Dark Sidebar Pro',
  'Bold dark teal left sidebar showcasing Contact, Skills, & Certs alongside a clean white main column.',
  'Colored Two-Column',
  null,
  '% Template: Teal Dark Sidebar Pro
% Froggie Template ID: teal-sidebar
% Style: Two-Column Dark Teal Sidebar
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.45in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{paracol}
\usepackage{tikz}
\usepackage{hyperref}
\definecolor{accent}{HTML}{0F766E}
\definecolor{secondary}{HTML}{134E4A}
\definecolor{sidebarlink}{HTML}{E2E8F0}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\AddToHook{shipout/background}{%
  \begin{tikzpicture}[remember picture,overlay]%
    \fill[secondary] (current page.north west) rectangle ([xshift=0.365\paperwidth]current page.south west);%
  \end{tikzpicture}%
}

\begin{document}
\columnratio{0.33}
\setlength{\columnsep}{24pt}
\begin{paracol}{2}
\raggedright
\color{white}
\hypersetup{urlcolor=sidebarlink}
\titleformat{name=\section,numberless}{\small\bfseries\color{sidebarlink}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{1.5pt}\color{sidebarlink}\hrule height 0.5pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
% === FROGGIE_HEADER_START ===
{\Large\bfseries Your Name} \\[3pt]
{\small DevOps \& Site Reliability Engineer} \\[6pt]
\small
\href{mailto:you@example.com}{you@example.com} \\
+91-98765-43210 \\
Bengaluru, India \\
\href{https://github.com/username}{GitHub}
% === FROGGIE_HEADER_END ===

\section*{Technical Skills}
\textbf{Languages:} Go, Python, HCL, Bash \\
\textbf{Frameworks:} Terraform, Ansible, Prometheus \\
\textbf{Tools \& Platforms:} Kubernetes, Docker, AWS, GCP, ArgoCD
\section*{Education}
\textbf{Jadavpur University} \hfill 2019 -- 2023 \\
B.E. in Computer Science \& Engineering \textbar{} CGPA: 8.7/10
\switchcolumn
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{8pt}{5pt}
\section*{Summary}
SRE automating Kubernetes reliability, observability dashboards, and zero-trust deployments.
\section*{Experience}
\textbf{Site Reliability Engineer --- NetVault Infrastructure} \hfill Jan 2023 -- Present
\begin{itemize}
  \item Maintained 99.99\% availability across 18 EKS clusters serving global fintech traffic.
  \item Cut mean-time-to-recovery (MTTR) from 42 mins to 7 mins using automated runbooks.
\end{itemize}
\section*{Projects}
\textbf{K8s Drift Guard CLI} (Go, Kubernetes, Helm) \hfill \href{https://github.com/example/drift-guard}{Live Demo}
\begin{itemize}
  \item Detects live Helm value drift in cluster namespaces and emits Slack alerts in <5s.
\end{itemize}
\end{paracol}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Teal Dark Sidebar Pro\n% Froggie Template ID: teal-sidebar\n% Style: Two-Column Dark Teal Sidebar\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.45in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{paracol}\n\\usepackage{tikz}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{0F766E}\n\\definecolor{secondary}{HTML}{134E4A}\n\\definecolor{sidebarlink}{HTML}{E2E8F0}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\AddToHook{shipout/background}{%\n  \\begin{tikzpicture}[remember picture,overlay]%\n    \\fill[secondary] (current page.north west) rectangle ([xshift=0.365\\paperwidth]current page.south west);%\n  \\end{tikzpicture}%\n}\n\n\\begin{document}\n\\columnratio{0.33}\n\\setlength{\\columnsep}{24pt}\n\\begin{paracol}{2}\n\\raggedright\n\\color{white}\n\\hypersetup{urlcolor=sidebarlink}\n\\titleformat{name=\\section,numberless}{\\small\\bfseries\\color{sidebarlink}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{1.5pt}\\color{sidebarlink}\\hrule height 0.5pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n% === FROGGIE_HEADER_START ===\n{\\Large\\bfseries Your Name} \\\\[3pt]\n{\\small DevOps \\& Site Reliability Engineer} \\\\[6pt]\n\\small\n\\href{mailto:you@example.com}{you@example.com} \\\\\n+91-98765-43210 \\\\\nBengaluru, India \\\\\n\\href{https://github.com/username}{GitHub}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/skills}\n\\input{sections/education}\n\\switchcolumn\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{5pt}\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\end{paracol}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nSRE automating Kubernetes reliability, observability dashboards, and zero-trust deployments.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Site Reliability Engineer --- NetVault Infrastructure} \\hfill Jan 2023 -- Present\n\\begin{itemize}\n  \\item Maintained 99.99\\% availability across 18 EKS clusters serving global fintech traffic.\n  \\item Cut mean-time-to-recovery (MTTR) from 42 mins to 7 mins using automated runbooks.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{K8s Drift Guard CLI} (Go, Kubernetes, Helm) \\hfill \\href{https://github.com/example/drift-guard}{Live Demo}\n\\begin{itemize}\n  \\item Detects live Helm value drift in cluster namespaces and emits Slack alerts in <5s.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Go, Python, HCL, Bash \\\\\n\\textbf{Frameworks:} Terraform, Ansible, Prometheus \\\\\n\\textbf{Tools \\& Platforms:} Kubernetes, Docker, AWS, GCP, ArgoCD\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{Jadavpur University} \\hfill 2019 -- 2023 \\\\\nB.E. in Computer Science \\& Engineering \\textbar{} CGPA: 8.7/10\n"}]'::jsonb,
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
  'crimson-engineering',
  'Crimson Systems Engineer',
  'High-impact crimson accent stripe designed for C++, Rust, Embedded, and Backend engineers.',
  'Colored Modern',
  null,
  '% Template: Crimson Systems Engineer
% Froggie Template ID: crimson-engineering
% Style: Single-Column Top Crimson Stripe
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.55in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{B91C1C}
\definecolor{secondary}{HTML}{FEF2F2}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
% === FROGGIE_HEADER_START ===
\noindent\textcolor{accent}{\rule{\linewidth}{4pt}}\\[6pt]
{\LARGE\bfseries\color{accent} Your Name} \\[2pt]
{\small Systems \& Storage Engineer • Rust \& C++} \\[3pt]
{\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\vspace{4pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Systems engineer focused on lock-free storage engines, Linux networking, and deterministic performance.
\section*{Experience}
\textbf{Systems Software Engineer --- CoreByte Storage} \hfill Aug 2023 -- Present
\begin{itemize}
  \item Implemented WAL compaction in Rust reducing tail write amplification by 34\%.
  \item Profiled Linux eBPF packet filters lowering kernel copy overhead by 19\%.
\end{itemize}
\section*{Projects}
\textbf{MiniLSM Embedded KV Engine} (Rust, io\_uring, C++20) \hfill \href{https://github.com/example/minilsm}{Live Demo}
\begin{itemize}
  \item Built SSTable bloom filters and crash-safe WAL passing Jepsen-style fault tests.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} Rust, C++, C, Python \\
\textbf{Frameworks:} Tokio, gRPC, Catch2 \\
\textbf{Tools \& Platforms:} Linux perf, eBPF, Valgrind, CMake, Docker
\section*{Education}
\textbf{IIT Kanpur} \hfill 2019 -- 2023 \\
B.Tech in Computer Science \& Engineering \textbar{} CGPA: 9.0/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Crimson Systems Engineer\n% Froggie Template ID: crimson-engineering\n% Style: Single-Column Top Crimson Stripe\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.55in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{B91C1C}\n\\definecolor{secondary}{HTML}{FEF2F2}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]\n{\\LARGE\\bfseries\\color{accent} Your Name} \\\\[2pt]\n{\\small Systems \\& Storage Engineer • Rust \\& C++} \\\\[3pt]\n{\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\vspace{4pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nSystems engineer focused on lock-free storage engines, Linux networking, and deterministic performance.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Systems Software Engineer --- CoreByte Storage} \\hfill Aug 2023 -- Present\n\\begin{itemize}\n  \\item Implemented WAL compaction in Rust reducing tail write amplification by 34\\%.\n  \\item Profiled Linux eBPF packet filters lowering kernel copy overhead by 19\\%.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{MiniLSM Embedded KV Engine} (Rust, io\\_uring, C++20) \\hfill \\href{https://github.com/example/minilsm}{Live Demo}\n\\begin{itemize}\n  \\item Built SSTable bloom filters and crash-safe WAL passing Jepsen-style fault tests.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Rust, C++, C, Python \\\\\n\\textbf{Frameworks:} Tokio, gRPC, Catch2 \\\\\n\\textbf{Tools \\& Platforms:} Linux perf, eBPF, Valgrind, CMake, Docker\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{IIT Kanpur} \\hfill 2019 -- 2023 \\\\\nB.Tech in Computer Science \\& Engineering \\textbar{} CGPA: 9.0/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#B91C1C',
  '#FEF2F2',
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
  'royal-blue-product',
  'Royal Blue Product Manager',
  'Outcome-driven two-column royal blue template highlighting Product Strategy, Metrics, and Launches.',
  'Colored Two-Column',
  null,
  '% Template: Royal Blue Product Manager
% Froggie Template ID: royal-blue-product
% Style: Two-Column Tinted Blue Sidebar
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.45in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{paracol}
\usepackage{tikz}
\usepackage{hyperref}
\definecolor{accent}{HTML}{1D4ED8}
\definecolor{secondary}{HTML}{EFF6FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\AddToHook{shipout/background}{%
  \begin{tikzpicture}[remember picture,overlay]%
    \fill[secondary] (current page.north west) rectangle ([xshift=0.365\paperwidth]current page.south west);%
  \end{tikzpicture}%
}

\begin{document}
\columnratio{0.33}
\setlength{\columnsep}{24pt}
\begin{paracol}{2}
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\titleformat{name=\section,numberless}{\small\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{1.5pt}\color{accent}\hrule height 0.5pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
% === FROGGIE_HEADER_START ===
{\Large\bfseries Your Name} \\[3pt]
{\small Technical Product Manager • Growth \& Monetization} \\[6pt]
\small
\href{mailto:you@example.com}{you@example.com} \\
+91-98765-43210 \\
Bengaluru, India \\
\href{https://github.com/username}{GitHub}
% === FROGGIE_HEADER_END ===

\section*{Technical Skills}
\textbf{Languages:} SQL, Python, HTML/CSS \\
\textbf{Frameworks:} Mixpanel, Amplitude, Figma, Jira \\
\textbf{Tools \& Platforms:} Notion, Linear, Stripe, Supabase Analytics
\section*{Education}
\textbf{NSUT Delhi} \hfill 2018 -- 2023 \\
B.Tech + MBA Product Management Focus \textbar{} CGPA: 8.6/10
\switchcolumn
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{8pt}{5pt}
\section*{Summary}
Product Manager shipping 0-to-1 B2B workflows, experimentation frameworks, and AI-assisted UX.
\section*{Experience}
\textbf{Product Manager --- ScaleDesk SaaS} \hfill Apr 2023 -- Present
\begin{itemize}
  \item Launched usage-based billing tiers increasing expansion ARR by \$2.4M within 2 quarters.
  \item Ran 22 A/B onboarding experiments improving Day-14 activation from 31\% to 49\%.
\end{itemize}
\section*{Projects}
\textbf{Self-Serve Pricing Calculator} (Product Specs, SQL, Mixpanel) \hfill \href{https://github.com/example/pm-case-study}{Live Demo}
\begin{itemize}
  \item Defined interactive ROI calculator converting 18\% more enterprise demo leads.
\end{itemize}
\end{paracol}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Royal Blue Product Manager\n% Froggie Template ID: royal-blue-product\n% Style: Two-Column Tinted Blue Sidebar\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.45in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{paracol}\n\\usepackage{tikz}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{1D4ED8}\n\\definecolor{secondary}{HTML}{EFF6FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\AddToHook{shipout/background}{%\n  \\begin{tikzpicture}[remember picture,overlay]%\n    \\fill[secondary] (current page.north west) rectangle ([xshift=0.365\\paperwidth]current page.south west);%\n  \\end{tikzpicture}%\n}\n\n\\begin{document}\n\\columnratio{0.33}\n\\setlength{\\columnsep}{24pt}\n\\begin{paracol}{2}\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\titleformat{name=\\section,numberless}{\\small\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{1.5pt}\\color{accent}\\hrule height 0.5pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n% === FROGGIE_HEADER_START ===\n{\\Large\\bfseries Your Name} \\\\[3pt]\n{\\small Technical Product Manager • Growth \\& Monetization} \\\\[6pt]\n\\small\n\\href{mailto:you@example.com}{you@example.com} \\\\\n+91-98765-43210 \\\\\nBengaluru, India \\\\\n\\href{https://github.com/username}{GitHub}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/skills}\n\\input{sections/education}\n\\switchcolumn\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{5pt}\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\end{paracol}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nProduct Manager shipping 0-to-1 B2B workflows, experimentation frameworks, and AI-assisted UX.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Product Manager --- ScaleDesk SaaS} \\hfill Apr 2023 -- Present\n\\begin{itemize}\n  \\item Launched usage-based billing tiers increasing expansion ARR by \\$2.4M within 2 quarters.\n  \\item Ran 22 A/B onboarding experiments improving Day-14 activation from 31\\% to 49\\%.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Self-Serve Pricing Calculator} (Product Specs, SQL, Mixpanel) \\hfill \\href{https://github.com/example/pm-case-study}{Live Demo}\n\\begin{itemize}\n  \\item Defined interactive ROI calculator converting 18\\% more enterprise demo leads.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} SQL, Python, HTML/CSS \\\\\n\\textbf{Frameworks:} Mixpanel, Amplitude, Figma, Jira \\\\\n\\textbf{Tools \\& Platforms:} Notion, Linear, Stripe, Supabase Analytics\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{NSUT Delhi} \\hfill 2018 -- 2023 \\\\\nB.Tech + MBA Product Management Focus \\textbar{} CGPA: 8.6/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1D4ED8',
  '#EFF6FF',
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
  'amber-gold-executive',
  'Charcoal & Amber Leadership',
  'Refined amber-gold top accent for Staff Engineers, Engineering Managers, and Tech Leads.',
  'Colored Modern',
  null,
  '% Template: Charcoal \& Amber Leadership
% Froggie Template ID: amber-gold-executive
% Style: Single-Column Executive Amber Stripe
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.55in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{B45309}
\definecolor{secondary}{HTML}{FFFBEB}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
% === FROGGIE_HEADER_START ===
\noindent\textcolor{accent}{\rule{\linewidth}{4pt}}\\[6pt]
{\LARGE\bfseries\color{accent} Your Name} \\[2pt]
{\small Engineering Manager • Platform \& Developer Velocity} \\[3pt]
{\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\vspace{4pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Hands-on Engineering Leader scaling teams of 18+ engineers and multi-region SaaS reliability.
\section*{Experience}
\textbf{Engineering Manager --- Nexus Cloud Corp} \hfill Jan 2022 -- Present
\begin{itemize}
  \item Grew core platform org from 6 to 19 engineers while improving deployment frequency by 3x.
  \item Partnered with Security \& Finance to cut cloud unit cost per tenant by 33\% YoY.
\end{itemize}
\section*{Projects}
\textbf{Org Engineering Metrics Portal} (TypeScript, PostgreSQL, Grafana) \hfill \href{https://github.com/example/eng-metrics}{Live Demo}
\begin{itemize}
  \item Unified DORA metrics, incident postmortems, and SLA budgets across 9 squads.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} TypeScript, Go, Python, SQL \\
\textbf{Frameworks:} Node.js, React, Kubernetes Operators \\
\textbf{Tools \& Platforms:} AWS, Terraform, Datadog, Linear
\section*{Education}
\textbf{IIT Roorkee} \hfill 2015 -- 2019 \\
B.Tech in Electronics \& Computer Science \textbar{} CGPA: 8.8/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Charcoal \\& Amber Leadership\n% Froggie Template ID: amber-gold-executive\n% Style: Single-Column Executive Amber Stripe\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.55in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{B45309}\n\\definecolor{secondary}{HTML}{FFFBEB}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]\n{\\LARGE\\bfseries\\color{accent} Your Name} \\\\[2pt]\n{\\small Engineering Manager • Platform \\& Developer Velocity} \\\\[3pt]\n{\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\vspace{4pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nHands-on Engineering Leader scaling teams of 18+ engineers and multi-region SaaS reliability.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Engineering Manager --- Nexus Cloud Corp} \\hfill Jan 2022 -- Present\n\\begin{itemize}\n  \\item Grew core platform org from 6 to 19 engineers while improving deployment frequency by 3x.\n  \\item Partnered with Security \\& Finance to cut cloud unit cost per tenant by 33\\% YoY.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Org Engineering Metrics Portal} (TypeScript, PostgreSQL, Grafana) \\hfill \\href{https://github.com/example/eng-metrics}{Live Demo}\n\\begin{itemize}\n  \\item Unified DORA metrics, incident postmortems, and SLA budgets across 9 squads.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} TypeScript, Go, Python, SQL \\\\\n\\textbf{Frameworks:} Node.js, React, Kubernetes Operators \\\\\n\\textbf{Tools \\& Platforms:} AWS, Terraform, Datadog, Linear\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{IIT Roorkee} \\hfill 2015 -- 2019 \\\\\nB.Tech in Electronics \\& Computer Science \\textbar{} CGPA: 8.8/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#B45309',
  '#FFFBEB',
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
  'violet-ai-research',
  'Violet AI & Data Science',
  'Crisp violet accent theme tailored for AI/ML Engineers, LLM Builders, and Data Scientists.',
  'Colored Modern',
  null,
  '% Template: Violet AI \& Data Science
% Froggie Template ID: violet-ai-research
% Style: Single-Column Violet AI Stripe
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.55in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{hyperref}
\definecolor{accent}{HTML}{6D28D9}
\definecolor{secondary}{HTML}{F5F3FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}

\begin{document}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
% === FROGGIE_HEADER_START ===
\noindent\textcolor{accent}{\rule{\linewidth}{4pt}}\\[6pt]
{\LARGE\bfseries\color{accent} Your Name} \\[2pt]
{\small Applied AI Engineer • LLM Agents \& Retrieval} \\[3pt]
{\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\vspace{4pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Applied AI Engineer building low-latency RAG pipelines, structured tool calling, and evaluation harnesses.
\section*{Experience}
\textbf{Machine Learning Engineer --- VectorMind AI} \hfill May 2023 -- Present
\begin{itemize}
  \item Built hybrid BM25 + dense retrieval pipeline improving domain citation accuracy from 68\% to 91\%.
  \item Cut LLM inference costs 47\% via semantic prompt caching and model routing across Groq \& open weights.
\end{itemize}
\section*{Projects}
\textbf{EvalFlow Regression Suite} (Python, FastAPI, pgvector) \hfill \href{https://github.com/example/evalflow}{Live Demo}
\begin{itemize}
  \item Automated golden-set hallucination checks in CI for every prompt template revision.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} Python, TypeScript, SQL \\
\textbf{Frameworks:} PyTorch, FastAPI, HuggingFace, scikit-learn \\
\textbf{Tools \& Platforms:} pgvector, Docker, Weights \& Biases, Groq API
\section*{Education}
\textbf{IIIT Bangalore} \hfill 2021 -- 2023 \\
M.Tech in Data Science \& AI \textbar{} CGPA: 3.9/4.0
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Violet AI \\& Data Science\n% Froggie Template ID: violet-ai-research\n% Style: Single-Column Violet AI Stripe\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.55in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{6D28D9}\n\\definecolor{secondary}{HTML}{F5F3FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n% === FROGGIE_HEADER_START ===\n\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]\n{\\LARGE\\bfseries\\color{accent} Your Name} \\\\[2pt]\n{\\small Applied AI Engineer • LLM Agents \\& Retrieval} \\\\[3pt]\n{\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\vspace{4pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nApplied AI Engineer building low-latency RAG pipelines, structured tool calling, and evaluation harnesses.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Machine Learning Engineer --- VectorMind AI} \\hfill May 2023 -- Present\n\\begin{itemize}\n  \\item Built hybrid BM25 + dense retrieval pipeline improving domain citation accuracy from 68\\% to 91\\%.\n  \\item Cut LLM inference costs 47\\% via semantic prompt caching and model routing across Groq \\& open weights.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{EvalFlow Regression Suite} (Python, FastAPI, pgvector) \\hfill \\href{https://github.com/example/evalflow}{Live Demo}\n\\begin{itemize}\n  \\item Automated golden-set hallucination checks in CI for every prompt template revision.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Python, TypeScript, SQL \\\\\n\\textbf{Frameworks:} PyTorch, FastAPI, HuggingFace, scikit-learn \\\\\n\\textbf{Tools \\& Platforms:} pgvector, Docker, Weights \\& Biases, Groq API\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{IIIT Bangalore} \\hfill 2021 -- 2023 \\\\\nM.Tech in Data Science \\& AI \\textbar{} CGPA: 3.9/4.0\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#6D28D9',
  '#F5F3FF',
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
  'slate-photo-clean',
  'Slate Clean with Photo',
  'Minimalist monochrome/slate resume featuring a clean circular profile headshot at top-right.',
  'With Photo',
  null,
  '% Template: Slate Clean with Photo
% Froggie Template ID: slate-photo-clean
% Style: Simple Header with Top-Right Photo
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.55in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{334155}
\definecolor{secondary}{HTML}{F8FAFC}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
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
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.7pt}]
\titlespacing*{\section}{0pt}{9pt}{5pt}
% === FROGGIE_HEADER_START ===
\noindent\begin{minipage}[c]{0.76\textwidth}
  {\LARGE\bfseries Your Name} \\[3pt]
  {\small\color{accent} Software Engineer • Cloud \& Web Systems} \\[3pt]
  {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
\end{minipage}%
\begin{minipage}[c]{0.22\textwidth}
  \raggedleft\FroggieAvatar{accent}{accent}
\end{minipage}
\vspace{6pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Detail-focused Software Engineer combining clean UX execution with dependable backend APIs.
\section*{Experience}
\textbf{Software Engineer --- ClearView Digital} \hfill Jul 2023 -- Present
\begin{itemize}
  \item Delivered customer self-serve portal in React \& TypeScript serving 30k+ verified users.
  \item Reduced API p95 response latency by 45\% through query optimization and connection pooling.
\end{itemize}
\section*{Projects}
\textbf{Invoice OCR \& Ledger Sync} (TypeScript, Express, PostgreSQL) \hfill \href{https://github.com/example/ledger-sync}{Live Demo}
\begin{itemize}
  \item Automated line-item validation with audit logs and CSV/PDF export.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} TypeScript, Python, SQL \\
\textbf{Frameworks:} React, Express, Node.js \\
\textbf{Tools \& Platforms:} PostgreSQL, Docker, Git, Playwright
\section*{Education}
\textbf{Manipal Institute of Technology} \hfill 2019 -- 2023 \\
B.Tech in Computer Science \textbar{} CGPA: 8.8/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Slate Clean with Photo\n% Froggie Template ID: slate-photo-clean\n% Style: Simple Header with Top-Right Photo\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.55in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{334155}\n\\definecolor{secondary}{HTML}{F8FAFC}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.7pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{5pt}\n% === FROGGIE_HEADER_START ===\n\\noindent\\begin{minipage}[c]{0.76\\textwidth}\n  {\\LARGE\\bfseries Your Name} \\\\[3pt]\n  {\\small\\color{accent} Software Engineer • Cloud \\& Web Systems} \\\\[3pt]\n  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n\\end{minipage}%\n\\begin{minipage}[c]{0.22\\textwidth}\n  \\raggedleft\\FroggieAvatar{accent}{accent}\n\\end{minipage}\n\\vspace{6pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nDetail-focused Software Engineer combining clean UX execution with dependable backend APIs.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Software Engineer --- ClearView Digital} \\hfill Jul 2023 -- Present\n\\begin{itemize}\n  \\item Delivered customer self-serve portal in React \\& TypeScript serving 30k+ verified users.\n  \\item Reduced API p95 response latency by 45\\% through query optimization and connection pooling.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Invoice OCR \\& Ledger Sync} (TypeScript, Express, PostgreSQL) \\hfill \\href{https://github.com/example/ledger-sync}{Live Demo}\n\\begin{itemize}\n  \\item Automated line-item validation with audit logs and CSV/PDF export.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} TypeScript, Python, SQL \\\\\n\\textbf{Frameworks:} React, Express, Node.js \\\\\n\\textbf{Tools \\& Platforms:} PostgreSQL, Docker, Git, Playwright\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{Manipal Institute of Technology} \\hfill 2019 -- 2023 \\\\\nB.Tech in Computer Science \\textbar{} CGPA: 8.8/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#334155',
  '#F8FAFC',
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
  'navy-executive',
  'Navy Executive Photo Banner',
  'Distinguished dark navy header banner with framed profile portrait for Senior & Executive candidates.',
  'With Photo',
  null,
  '% Template: Navy Executive Photo Banner
% Froggie Template ID: navy-executive
% Style: Executive Dark Navy Header Banner + Photo
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.5in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{1E3A8A}
\definecolor{secondary}{HTML}{EFF6FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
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
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{10pt}{5pt}
% === FROGGIE_HEADER_START ===
\setlength{\fboxsep}{12pt}
\noindent\colorbox{accent}{\makebox[\dimexpr\textwidth-2\fboxsep\relax][l]{%
  \color{white}\hypersetup{urlcolor=white}%
  \begin{minipage}[c]{0.75\linewidth}
    {\LARGE\bfseries Your Name} \\[4pt]
    {\small\color{white} Principal Architect • Enterprise SaaS} \\[5pt]
    {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
  \end{minipage}\hfill
  \begin{minipage}[c]{0.20\linewidth}
    \raggedleft\FroggieAvatar{white}{white}
  \end{minipage}%
}}
\vspace{6pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Principal Architect guiding high-availability cloud migrations, security compliance, and cross-team delivery.
\section*{Experience}
\textbf{Principal Software Architect --- FinTrust Global} \hfill Feb 2021 -- Present
\begin{itemize}
  \item Spearheaded SOC-2 Type II architecture and multi-region failover with <10s RTO.
  \item Mentored 25+ senior engineers across core payments, identity, and analytics teams.
\end{itemize}
\section*{Projects}
\textbf{Multi-Region Auth Gateway} (Go, OAuth2, PostgreSQL) \hfill \href{https://github.com/example/auth-gateway}{Live Demo}
\begin{itemize}
  \item Designed zero-trust JWT/OAuth broker handling 40M+ monthly logins.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} Go, Java, TypeScript, SQL \\
\textbf{Frameworks:} Spring Boot, Node.js, gRPC \\
\textbf{Tools \& Platforms:} AWS, Kubernetes, Terraform, Vault
\section*{Education}
\textbf{IIT Madras} \hfill 2014 -- 2018 \\
B.Tech in Computer Science \textbar{} CGPA: 9.1/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Navy Executive Photo Banner\n% Froggie Template ID: navy-executive\n% Style: Executive Dark Navy Header Banner + Photo\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.5in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{1E3A8A}\n\\definecolor{secondary}{HTML}{EFF6FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{10pt}{5pt}\n% === FROGGIE_HEADER_START ===\n\\setlength{\\fboxsep}{12pt}\n\\noindent\\colorbox{accent}{\\makebox[\\dimexpr\\textwidth-2\\fboxsep\\relax][l]{%\n  \\color{white}\\hypersetup{urlcolor=white}%\n  \\begin{minipage}[c]{0.75\\linewidth}\n    {\\LARGE\\bfseries Your Name} \\\\[4pt]\n    {\\small\\color{white} Principal Architect • Enterprise SaaS} \\\\[5pt]\n    {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[c]{0.20\\linewidth}\n    \\raggedleft\\FroggieAvatar{white}{white}\n  \\end{minipage}%\n}}\n\\vspace{6pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nPrincipal Architect guiding high-availability cloud migrations, security compliance, and cross-team delivery.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Principal Software Architect --- FinTrust Global} \\hfill Feb 2021 -- Present\n\\begin{itemize}\n  \\item Spearheaded SOC-2 Type II architecture and multi-region failover with <10s RTO.\n  \\item Mentored 25+ senior engineers across core payments, identity, and analytics teams.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Multi-Region Auth Gateway} (Go, OAuth2, PostgreSQL) \\hfill \\href{https://github.com/example/auth-gateway}{Live Demo}\n\\begin{itemize}\n  \\item Designed zero-trust JWT/OAuth broker handling 40M+ monthly logins.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Go, Java, TypeScript, SQL \\\\\n\\textbf{Frameworks:} Spring Boot, Node.js, gRPC \\\\\n\\textbf{Tools \\& Platforms:} AWS, Kubernetes, Terraform, Vault\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{IIT Madras} \\hfill 2014 -- 2018 \\\\\nB.Tech in Computer Science \\textbar{} CGPA: 9.1/10\n"}]'::jsonb,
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
  'forest-photo',
  'Forest Green Photo Banner',
  'Rich forest-green executive header banner paired with circular headshot and crisp structured layout.',
  'With Photo',
  null,
  '% Template: Forest Green Photo Banner
% Froggie Template ID: forest-photo
% Style: Forest Green Executive Banner + Photo
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.5in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{065F46}
\definecolor{secondary}{HTML}{ECFDF5}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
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
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{10pt}{5pt}
% === FROGGIE_HEADER_START ===
\setlength{\fboxsep}{12pt}
\noindent\colorbox{accent}{\makebox[\dimexpr\textwidth-2\fboxsep\relax][l]{%
  \color{white}\hypersetup{urlcolor=white}%
  \begin{minipage}[c]{0.75\linewidth}
    {\LARGE\bfseries Your Name} \\[4pt]
    {\small\color{white} Solutions Architect • Sustainability \& Energy Tech} \\[5pt]
    {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
  \end{minipage}\hfill
  \begin{minipage}[c]{0.20\linewidth}
    \raggedleft\FroggieAvatar{white}{white}
  \end{minipage}%
}}
\vspace{6pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Solutions Architect designing IoT telemetry platforms, data lakes, and real-time energy dashboards.
\section*{Experience}
\textbf{Solutions Architect --- VoltSense CleanTech} \hfill Sep 2022 -- Present
\begin{itemize}
  \item Connected 120k smart grid sensors to a streaming analytics backend with sub-second alerting.
  \item Partnered with enterprise clients to lower deployment onboarding time from 6 weeks to 5 days.
\end{itemize}
\section*{Projects}
\textbf{Grid Load Forecaster} (Python, FastAPI, TimescaleDB) \hfill \href{https://github.com/example/grid-forecast}{Live Demo}
\begin{itemize}
  \item Deployed time-series peak predictor achieving 94.2\% accuracy across regional substations.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} Python, TypeScript, SQL \\
\textbf{Frameworks:} FastAPI, React, Pandas \\
\textbf{Tools \& Platforms:} TimescaleDB, Docker, AWS IoT, Grafana
\section*{Education}
\textbf{NIT Trichy} \hfill 2018 -- 2022 \\
B.Tech in Electrical \& Computer Engineering \textbar{} CGPA: 8.7/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Forest Green Photo Banner\n% Froggie Template ID: forest-photo\n% Style: Forest Green Executive Banner + Photo\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.5in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{065F46}\n\\definecolor{secondary}{HTML}{ECFDF5}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{10pt}{5pt}\n% === FROGGIE_HEADER_START ===\n\\setlength{\\fboxsep}{12pt}\n\\noindent\\colorbox{accent}{\\makebox[\\dimexpr\\textwidth-2\\fboxsep\\relax][l]{%\n  \\color{white}\\hypersetup{urlcolor=white}%\n  \\begin{minipage}[c]{0.75\\linewidth}\n    {\\LARGE\\bfseries Your Name} \\\\[4pt]\n    {\\small\\color{white} Solutions Architect • Sustainability \\& Energy Tech} \\\\[5pt]\n    {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[c]{0.20\\linewidth}\n    \\raggedleft\\FroggieAvatar{white}{white}\n  \\end{minipage}%\n}}\n\\vspace{6pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nSolutions Architect designing IoT telemetry platforms, data lakes, and real-time energy dashboards.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Solutions Architect --- VoltSense CleanTech} \\hfill Sep 2022 -- Present\n\\begin{itemize}\n  \\item Connected 120k smart grid sensors to a streaming analytics backend with sub-second alerting.\n  \\item Partnered with enterprise clients to lower deployment onboarding time from 6 weeks to 5 days.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Grid Load Forecaster} (Python, FastAPI, TimescaleDB) \\hfill \\href{https://github.com/example/grid-forecast}{Live Demo}\n\\begin{itemize}\n  \\item Deployed time-series peak predictor achieving 94.2\\% accuracy across regional substations.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Python, TypeScript, SQL \\\\\n\\textbf{Frameworks:} FastAPI, React, Pandas \\\\\n\\textbf{Tools \\& Platforms:} TimescaleDB, Docker, AWS IoT, Grafana\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{NIT Trichy} \\hfill 2018 -- 2022 \\\\\nB.Tech in Electrical \\& Computer Engineering \\textbar{} CGPA: 8.7/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#065F46',
  '#ECFDF5',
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
  'plum-modern',
  'Plum Creative Photo Split',
  'Soft tinted plum header card with portrait designed for UI/UX & Design Engineers.',
  'With Photo',
  null,
  '% Template: Plum Creative Photo Split
% Froggie Template ID: plum-modern
% Style: Creative Tinted Plum Header + Photo
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.5in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{7E22CE}
\definecolor{secondary}{HTML}{FAF5FF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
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
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{10pt}{5pt}
% === FROGGIE_HEADER_START ===
\setlength{\fboxsep}{12pt}
\noindent\colorbox{secondary}{\makebox[\dimexpr\textwidth-2\fboxsep\relax][l]{%
  \color{black}\hypersetup{urlcolor=black}%
  \begin{minipage}[c]{0.75\linewidth}
    {\LARGE\bfseries Your Name} \\[4pt]
    {\small\color{accent} Design Engineer • Design Systems \& Motion UI} \\[5pt]
    {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
  \end{minipage}\hfill
  \begin{minipage}[c]{0.20\linewidth}
    \raggedleft\FroggieAvatar{accent}{accent}
  \end{minipage}%
}}
\vspace{6pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Bridging Figma craft and production React/CSS systems with WCAG AA accessibility.
\section*{Experience}
\textbf{Senior Design Engineer --- StudioPixel} \hfill Nov 2022 -- Present
\begin{itemize}
  \item Authored a 48-component accessible UI library adopted across 5 flagship web products.
  \item Improved Lighthouse performance scores from 72 to 98 and reduced visual regression defects 65\%.
\end{itemize}
\section*{Projects}
\textbf{TokenBridge Figma Plugin} (TypeScript, React, CSS Variables) \hfill \href{https://github.com/example/tokenbridge}{Live Demo}
\begin{itemize}
  \item Syncs Figma color/spacing tokens cleanly into Tailwind v3/v4 PRs.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} TypeScript, HTML5, CSS3, JavaScript \\
\textbf{Frameworks:} React, Next.js, Tailwind CSS, Framer Motion \\
\textbf{Tools \& Platforms:} Figma, Storybook, Playwright, Vite
\section*{Education}
\textbf{IDC / IIT Guwahati} \hfill 2018 -- 2022 \\
B.Des in Interaction \& UI Engineering \textbar{} CGPA: 8.9/10
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Plum Creative Photo Split\n% Froggie Template ID: plum-modern\n% Style: Creative Tinted Plum Header + Photo\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.5in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{7E22CE}\n\\definecolor{secondary}{HTML}{FAF5FF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{10pt}{5pt}\n% === FROGGIE_HEADER_START ===\n\\setlength{\\fboxsep}{12pt}\n\\noindent\\colorbox{secondary}{\\makebox[\\dimexpr\\textwidth-2\\fboxsep\\relax][l]{%\n  \\color{black}\\hypersetup{urlcolor=black}%\n  \\begin{minipage}[c]{0.75\\linewidth}\n    {\\LARGE\\bfseries Your Name} \\\\[4pt]\n    {\\small\\color{accent} Design Engineer • Design Systems \\& Motion UI} \\\\[5pt]\n    {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[c]{0.20\\linewidth}\n    \\raggedleft\\FroggieAvatar{accent}{accent}\n  \\end{minipage}%\n}}\n\\vspace{6pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nBridging Figma craft and production React/CSS systems with WCAG AA accessibility.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Senior Design Engineer --- StudioPixel} \\hfill Nov 2022 -- Present\n\\begin{itemize}\n  \\item Authored a 48-component accessible UI library adopted across 5 flagship web products.\n  \\item Improved Lighthouse performance scores from 72 to 98 and reduced visual regression defects 65\\%.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{TokenBridge Figma Plugin} (TypeScript, React, CSS Variables) \\hfill \\href{https://github.com/example/tokenbridge}{Live Demo}\n\\begin{itemize}\n  \\item Syncs Figma color/spacing tokens cleanly into Tailwind v3/v4 PRs.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} TypeScript, HTML5, CSS3, JavaScript \\\\\n\\textbf{Frameworks:} React, Next.js, Tailwind CSS, Framer Motion \\\\\n\\textbf{Tools \\& Platforms:} Figma, Storybook, Playwright, Vite\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{IDC / IIT Guwahati} \\hfill 2018 -- 2022 \\\\\nB.Des in Interaction \\& UI Engineering \\textbar{} CGPA: 8.9/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#7E22CE',
  '#FAF5FF',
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
  'cobalt-sidebar-photo',
  'Cobalt Dark Sidebar Photo',
  'Deep cobalt two-column sidebar highlighting your circular headshot, contact info, & core stack.',
  'With Photo',
  null,
  '% Template: Cobalt Dark Sidebar Photo
% Froggie Template ID: cobalt-sidebar-photo
% Style: Two-Column Dark Cobalt Sidebar + Photo
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.45in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{paracol}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{1E40AF}
\definecolor{secondary}{HTML}{1E3A8A}
\definecolor{sidebarlink}{HTML}{E2E8F0}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\AddToHook{shipout/background}{%
  \begin{tikzpicture}[remember picture,overlay]%
    \fill[secondary] (current page.north west) rectangle ([xshift=0.365\paperwidth]current page.south west);%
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
\columnratio{0.33}
\setlength{\columnsep}{24pt}
\begin{paracol}{2}
\raggedright
\color{white}
\hypersetup{urlcolor=sidebarlink}
\titleformat{name=\section,numberless}{\small\bfseries\color{sidebarlink}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{1.5pt}\color{sidebarlink}\hrule height 0.5pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
\begin{center}
  \FroggieAvatar{white}{white}
\end{center}
\vspace{2pt}
% === FROGGIE_HEADER_START ===
{\Large\bfseries Your Name} \\[3pt]
{\small Mobile \& Cross-Platform Engineer • Flutter \& React Native} \\[6pt]
\small
\href{mailto:you@example.com}{you@example.com} \\
+91-98765-43210 \\
Bengaluru, India \\
\href{https://github.com/username}{GitHub}
% === FROGGIE_HEADER_END ===

\section*{Technical Skills}
\textbf{Languages:} TypeScript, Kotlin, Swift, Dart \\
\textbf{Frameworks:} React Native, Flutter, Jetpack Compose \\
\textbf{Tools \& Platforms:} Xcode, Android Studio, Fastlane, Sentry
\section*{Education}
\textbf{PES University} \hfill 2018 -- 2022 \\
B.Tech in Computer Science \textbar{} CGPA: 8.6/10
\switchcolumn
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{8pt}{5pt}
\section*{Summary}
Shipping smooth 60fps Android/iOS experiences with offline sync and clean native bridges.
\section*{Experience}
\textbf{Senior Mobile Engineer --- SprintPay Mobile} \hfill Jun 2022 -- Present
\begin{itemize}
  \item Led Android \& iOS UPI payment flow serving 1.8M monthly transactions at 99.94\% crash-free sessions.
  \item Cut cold startup latency by 41\% via lazy bundle splitting and SQLite local caching.
\end{itemize}
\section*{Projects}
\textbf{Offline Field Tracker SDK} (Kotlin, Swift, React Native) \hfill \href{https://github.com/example/offline-sdk}{Live Demo}
\begin{itemize}
  \item Background queue syncs encrypted telemetry reliably on intermittent 2G/3G networks.
\end{itemize}
\end{paracol}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Cobalt Dark Sidebar Photo\n% Froggie Template ID: cobalt-sidebar-photo\n% Style: Two-Column Dark Cobalt Sidebar + Photo\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.45in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{paracol}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{1E40AF}\n\\definecolor{secondary}{HTML}{1E3A8A}\n\\definecolor{sidebarlink}{HTML}{E2E8F0}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\AddToHook{shipout/background}{%\n  \\begin{tikzpicture}[remember picture,overlay]%\n    \\fill[secondary] (current page.north west) rectangle ([xshift=0.365\\paperwidth]current page.south west);%\n  \\end{tikzpicture}%\n}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n\\columnratio{0.33}\n\\setlength{\\columnsep}{24pt}\n\\begin{paracol}{2}\n\\raggedright\n\\color{white}\n\\hypersetup{urlcolor=sidebarlink}\n\\titleformat{name=\\section,numberless}{\\small\\bfseries\\color{sidebarlink}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{1.5pt}\\color{sidebarlink}\\hrule height 0.5pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n\\begin{center}\n  \\FroggieAvatar{white}{white}\n\\end{center}\n\\vspace{2pt}\n% === FROGGIE_HEADER_START ===\n{\\Large\\bfseries Your Name} \\\\[3pt]\n{\\small Mobile \\& Cross-Platform Engineer • Flutter \\& React Native} \\\\[6pt]\n\\small\n\\href{mailto:you@example.com}{you@example.com} \\\\\n+91-98765-43210 \\\\\nBengaluru, India \\\\\n\\href{https://github.com/username}{GitHub}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/skills}\n\\input{sections/education}\n\\switchcolumn\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{5pt}\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\end{paracol}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nShipping smooth 60fps Android/iOS experiences with offline sync and clean native bridges.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Senior Mobile Engineer --- SprintPay Mobile} \\hfill Jun 2022 -- Present\n\\begin{itemize}\n  \\item Led Android \\& iOS UPI payment flow serving 1.8M monthly transactions at 99.94\\% crash-free sessions.\n  \\item Cut cold startup latency by 41\\% via lazy bundle splitting and SQLite local caching.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Offline Field Tracker SDK} (Kotlin, Swift, React Native) \\hfill \\href{https://github.com/example/offline-sdk}{Live Demo}\n\\begin{itemize}\n  \\item Background queue syncs encrypted telemetry reliably on intermittent 2G/3G networks.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} TypeScript, Kotlin, Swift, Dart \\\\\n\\textbf{Frameworks:} React Native, Flutter, Jetpack Compose \\\\\n\\textbf{Tools \\& Platforms:} Xcode, Android Studio, Fastlane, Sentry\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{PES University} \\hfill 2018 -- 2022 \\\\\nB.Tech in Computer Science \\textbar{} CGPA: 8.6/10\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1E40AF',
  '#1E3A8A',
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
  'terracotta-photo-design',
  'Terracotta Creative Photo Banner',
  'Warm terracotta executive header banner with circular photo designed for Creative, Marketing, & Growth roles.',
  'With Photo',
  null,
  '% Template: Terracotta Creative Photo Banner
% Froggie Template ID: terracotta-photo-design
% Style: Terracotta Executive Banner + Photo
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.5in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{C2410C}
\definecolor{secondary}{HTML}{FFF7ED}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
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
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{10pt}{5pt}
% === FROGGIE_HEADER_START ===
\setlength{\fboxsep}{12pt}
\noindent\colorbox{accent}{\makebox[\dimexpr\textwidth-2\fboxsep\relax][l]{%
  \color{white}\hypersetup{urlcolor=white}%
  \begin{minipage}[c]{0.75\linewidth}
    {\LARGE\bfseries Your Name} \\[4pt]
    {\small\color{white} Growth Marketing \& Content Lead} \\[5pt]
    {\small \href{mailto:you@example.com}{you@example.com} \textbar{} +91-98765-43210 \textbar{} Bengaluru, India \textbar{} \href{https://github.com/username}{GitHub}}
  \end{minipage}\hfill
  \begin{minipage}[c]{0.20\linewidth}
    \raggedleft\FroggieAvatar{white}{white}
  \end{minipage}%
}}
\vspace{6pt}
% === FROGGIE_HEADER_END ===

\section*{Summary}
Full-funnel growth strategist driving organic SEO, lifecycle CRM, and high-converting B2B launches.
\section*{Experience}
\textbf{Growth Marketing Lead --- LaunchPad Studio} \hfill Aug 2022 -- Present
\begin{itemize}
  \item Scaled organic inbound pipeline 3.1x in 12 months while reducing blended CAC by 24\%.
  \item Orchestrated 14 product launches generating 95k+ waitlist signups and press coverage.
\end{itemize}
\section*{Projects}
\textbf{Interactive SaaS Benchmark Hub} (HubSpot, Webflow, GA4, SQL) \hfill \href{https://github.com/example/growth-hub}{Live Demo}
\begin{itemize}
  \item Captured 18k qualified B2B leads via gated industry calculator \& automated email drips.
\end{itemize}
\section*{Technical Skills}
\textbf{Languages:} SQL, HTML/CSS, Python Basics \\
\textbf{Frameworks:} SEO, Lifecycle CRM, Paid Acquisition \\
\textbf{Tools \& Platforms:} HubSpot, GA4, Figma, Ahrefs, Notion
\section*{Education}
\textbf{Symbiosis Institute of Media \& Comm} \hfill 2018 -- 2022 \\
BBA / MBA in Digital Marketing \& Strategy \textbar{} CGPA: 3.8/4.0
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Terracotta Creative Photo Banner\n% Froggie Template ID: terracotta-photo-design\n% Style: Terracotta Executive Banner + Photo\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.5in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{C2410C}\n\\definecolor{secondary}{HTML}{FFF7ED}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{10pt}{5pt}\n% === FROGGIE_HEADER_START ===\n\\setlength{\\fboxsep}{12pt}\n\\noindent\\colorbox{accent}{\\makebox[\\dimexpr\\textwidth-2\\fboxsep\\relax][l]{%\n  \\color{white}\\hypersetup{urlcolor=white}%\n  \\begin{minipage}[c]{0.75\\linewidth}\n    {\\LARGE\\bfseries Your Name} \\\\[4pt]\n    {\\small\\color{white} Growth Marketing \\& Content Lead} \\\\[5pt]\n    {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[c]{0.20\\linewidth}\n    \\raggedleft\\FroggieAvatar{white}{white}\n  \\end{minipage}%\n}}\n\\vspace{6pt}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\input{sections/skills}\n\\input{sections/education}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nFull-funnel growth strategist driving organic SEO, lifecycle CRM, and high-converting B2B launches.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Growth Marketing Lead --- LaunchPad Studio} \\hfill Aug 2022 -- Present\n\\begin{itemize}\n  \\item Scaled organic inbound pipeline 3.1x in 12 months while reducing blended CAC by 24\\%.\n  \\item Orchestrated 14 product launches generating 95k+ waitlist signups and press coverage.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{Interactive SaaS Benchmark Hub} (HubSpot, Webflow, GA4, SQL) \\hfill \\href{https://github.com/example/growth-hub}{Live Demo}\n\\begin{itemize}\n  \\item Captured 18k qualified B2B leads via gated industry calculator \\& automated email drips.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} SQL, HTML/CSS, Python Basics \\\\\n\\textbf{Frameworks:} SEO, Lifecycle CRM, Paid Acquisition \\\\\n\\textbf{Tools \\& Platforms:} HubSpot, GA4, Figma, Ahrefs, Notion\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{Symbiosis Institute of Media \\& Comm} \\hfill 2018 -- 2022 \\\\\nBBA / MBA in Digital Marketing \\& Strategy \\textbar{} CGPA: 3.8/4.0\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#C2410C',
  '#FFF7ED',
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
  'ocean-photo-modern',
  'Ocean Cyan Two-Column Photo',
  'Light cyan-tinted left sidebar with profile headshot alongside clean metric-focused experience cards.',
  'With Photo',
  null,
  '% Template: Ocean Cyan Two-Column Photo
% Froggie Template ID: ocean-photo-modern
% Style: Two-Column Light Cyan Sidebar + Photo
% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg
\documentclass[10pt,a4paper]{article}
\usepackage[margin=0.45in]{geometry}
\usepackage{enumitem}
\usepackage[explicit]{titlesec}
\usepackage{xcolor}
\usepackage{paracol}
\usepackage{tikz}
\usepackage{graphicx}
\graphicspath{{./}{assets/}{images/}}
\usepackage{hyperref}
\definecolor{accent}{HTML}{0E7490}
\definecolor{secondary}{HTML}{ECFEFF}
\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}
\renewcommand{\familydefault}{\sfdefault}
\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}
\pagenumbering{gobble}
\setlength{\parindent}{0pt}
\AddToHook{shipout/background}{%
  \begin{tikzpicture}[remember picture,overlay]%
    \fill[secondary] (current page.north west) rectangle ([xshift=0.365\paperwidth]current page.south west);%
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
\columnratio{0.33}
\setlength{\columnsep}{24pt}
\begin{paracol}{2}
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\titleformat{name=\section,numberless}{\small\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{1.5pt}\color{accent}\hrule height 0.5pt}]
\titlespacing*{\section}{0pt}{9pt}{4pt}
\begin{center}
  \FroggieAvatar{accent}{accent}
\end{center}
\vspace{2pt}
% === FROGGIE_HEADER_START ===
{\Large\bfseries Your Name} \\[3pt]
{\small Cybersecurity \& Cloud Security Engineer} \\[6pt]
\small
\href{mailto:you@example.com}{you@example.com} \\
+91-98765-43210 \\
Bengaluru, India \\
\href{https://github.com/username}{GitHub}
% === FROGGIE_HEADER_END ===

\section*{Technical Skills}
\textbf{Languages:} Python, Go, Rego, Bash \\
\textbf{Frameworks:} OWASP, Open Policy Agent, FastAPI \\
\textbf{Tools \& Platforms:} Burp Suite, Trivy, AWS Security Hub, Terraform
\section*{Education}
\textbf{COEP Technological University} \hfill 2018 -- 2022 \\
B.Tech in Computer Engineering \textbar{} CGPA: 8.9/10
\section*{Certifications}
AWS Certified Security -- Specialty (2024) \textbar{} Certified Kubernetes Security Specialist (CKS, 2024).
\switchcolumn
\raggedright
\color{black}
\hypersetup{urlcolor=accent}
\titleformat{name=\section,numberless}{\normalsize\bfseries\color{accent}}{}{0pt}{\MakeUppercase{#1}}[{\vspace{2pt}\color{accent}\hrule height 0.8pt}]
\titlespacing*{\section}{0pt}{8pt}{5pt}
\section*{Summary}
Application \& cloud security engineer specializing in IAM hardening, SAST/DAST automation, and threat modeling.
\section*{Experience}
\textbf{Security Engineer --- ShieldOps Security} \hfill Oct 2022 -- Present
\begin{itemize}
  \item Integrated automated SAST, dependency scanning, and secret detection across 140+ repositories.
  \item Led penetration tests \& zero-trust IAM least-privilege cleanup eliminating 100\% stale admin roles.
\end{itemize}
\section*{Projects}
\textbf{CloudIAM Drift Auditor} (Python, AWS IAM, OPA Rego) \hfill \href{https://github.com/example/iam-auditor}{Live Demo}
\begin{itemize}
  \item Flags overly permissive wildcard policies and drafts minimal scoped JSON diffs.
\end{itemize}
\end{paracol}
\end{document}
',
  '[{"path":"main.tex","content":"% Template: Ocean Cyan Two-Column Photo\n% Froggie Template ID: ocean-photo-modern\n% Style: Two-Column Light Cyan Sidebar + Photo\n% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[margin=0.45in]{geometry}\n\\usepackage{enumitem}\n\\usepackage[explicit]{titlesec}\n\\usepackage{xcolor}\n\\usepackage{paracol}\n\\usepackage{tikz}\n\\usepackage{graphicx}\n\\graphicspath{{./}{assets/}{images/}}\n\\usepackage{hyperref}\n\\definecolor{accent}{HTML}{0E7490}\n\\definecolor{secondary}{HTML}{ECFEFF}\n\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}\n\\renewcommand{\\familydefault}{\\sfdefault}\n\\setlist[itemize]{noitemsep, topsep=2pt, leftmargin=1.1em}\n\\pagenumbering{gobble}\n\\setlength{\\parindent}{0pt}\n\\AddToHook{shipout/background}{%\n  \\begin{tikzpicture}[remember picture,overlay]%\n    \\fill[secondary] (current page.north west) rectangle ([xshift=0.365\\paperwidth]current page.south west);%\n  \\end{tikzpicture}%\n}\n\\newcommand{\\FroggieAvatar}[2]{%\n  \\IfFileExists{assets/avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{assets/avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.png}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{\\IfFileExists{avatar.jpg}{%\n    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%\n  }{%\n    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%\n  }}}}%\n}\n\n\\begin{document}\n\\columnratio{0.33}\n\\setlength{\\columnsep}{24pt}\n\\begin{paracol}{2}\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\titleformat{name=\\section,numberless}{\\small\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{1.5pt}\\color{accent}\\hrule height 0.5pt}]\n\\titlespacing*{\\section}{0pt}{9pt}{4pt}\n\\begin{center}\n  \\FroggieAvatar{accent}{accent}\n\\end{center}\n\\vspace{2pt}\n% === FROGGIE_HEADER_START ===\n{\\Large\\bfseries Your Name} \\\\[3pt]\n{\\small Cybersecurity \\& Cloud Security Engineer} \\\\[6pt]\n\\small\n\\href{mailto:you@example.com}{you@example.com} \\\\\n+91-98765-43210 \\\\\nBengaluru, India \\\\\n\\href{https://github.com/username}{GitHub}\n% === FROGGIE_HEADER_END ===\n\n\\input{sections/skills}\n\\input{sections/education}\n\\input{sections/certifications}\n\\switchcolumn\n\\raggedright\n\\color{black}\n\\hypersetup{urlcolor=accent}\n\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]\n\\titlespacing*{\\section}{0pt}{8pt}{5pt}\n\\input{sections/summary}\n\\input{sections/experience}\n\\input{sections/projects}\n\\end{paracol}\n\\end{document}\n"},{"path":"sections/summary.tex","content":"\\section*{Summary}\nApplication \\& cloud security engineer specializing in IAM hardening, SAST/DAST automation, and threat modeling.\n"},{"path":"sections/experience.tex","content":"\\section*{Experience}\n\\textbf{Security Engineer --- ShieldOps Security} \\hfill Oct 2022 -- Present\n\\begin{itemize}\n  \\item Integrated automated SAST, dependency scanning, and secret detection across 140+ repositories.\n  \\item Led penetration tests \\& zero-trust IAM least-privilege cleanup eliminating 100\\% stale admin roles.\n\\end{itemize}\n"},{"path":"sections/projects.tex","content":"\\section*{Projects}\n\\textbf{CloudIAM Drift Auditor} (Python, AWS IAM, OPA Rego) \\hfill \\href{https://github.com/example/iam-auditor}{Live Demo}\n\\begin{itemize}\n  \\item Flags overly permissive wildcard policies and drafts minimal scoped JSON diffs.\n\\end{itemize}\n"},{"path":"sections/skills.tex","content":"\\section*{Technical Skills}\n\\textbf{Languages:} Python, Go, Rego, Bash \\\\\n\\textbf{Frameworks:} OWASP, Open Policy Agent, FastAPI \\\\\n\\textbf{Tools \\& Platforms:} Burp Suite, Trivy, AWS Security Hub, Terraform\n"},{"path":"sections/education.tex","content":"\\section*{Education}\n\\textbf{COEP Technological University} \\hfill 2018 -- 2022 \\\\\nB.Tech in Computer Engineering \\textbar{} CGPA: 8.9/10\n"},{"path":"sections/certifications.tex","content":"\\section*{Certifications}\nAWS Certified Security -- Specialty (2024) \\textbar{} Certified Kubernetes Security Specialist (CKS, 2024).\n"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0E7490',
  '#ECFEFF',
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
