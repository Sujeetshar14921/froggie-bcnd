-- Froggie Platform — Standardize all 92 templates onto main.tex entry & add 2 Certificate templates (ct-*)
-- Preserves every template folder & file layout while unifying entry_file = main.tex and explicit document_kind.

alter table public.templates
  add column if not exists document_kind text not null default 'resume';

alter table public.resume_projects alter column entry_file set default 'main.tex';
alter table public.resume_projects alter column document_kind set default 'document';

insert into public.templates (
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'classic',
  'Jake''s LaTeX Classic',
  'Clean single-column monochrome ATS resume layout optimized for software engineering roles.',
  'Simple & ATS',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'minimal',
  'Swiss Typographic Minimal',
  'Left-aligned modern monochrome grid with generous whitespace and crisp hierarchy.',
  'Simple & ATS',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'compact',
  '1-Page Dense Compact',
  'Tight-margin monochrome template tailored to fit extensive internships and projects onto 1 A4 page.',
  'Simple & ATS',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'academic-cv',
  'Academic & Research CV',
  'Structured black-and-white CV layout with dedicated Publications & Research sections for MS/PhD.',
  'Simple & ATS',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'fresher-clean',
  'Campus & Fresher Clean',
  'Education-first ATS-ready monochrome layout built for internships, freshers, and campus placements.',
  'Simple & ATS',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'finance-consulting',
  'Consulting & Finance Classic',
  'Conservative executive black-and-white template crafted for Finance, Strategy, and Business Analysts.',
  'Simple & ATS',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'emerald-header',
  'Emerald Accent Stripe',
  'Crisp single-column A4 resume with a signature emerald top border and modern green headings.',
  'Colored Modern',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'indigo-two-col',
  'Indigo Two-Column Split',
  'Modern 34/66 two-column layout with soft indigo sidebar for Skills & Education beside deep Experience.',
  'Colored Two-Column',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'teal-sidebar',
  'Teal Dark Sidebar Pro',
  'Bold dark teal left sidebar showcasing Contact, Skills, & Certs alongside a clean white main column.',
  'Colored Two-Column',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'crimson-engineering',
  'Crimson Systems Engineer',
  'High-impact crimson accent stripe designed for C++, Rust, Embedded, and Backend engineers.',
  'Colored Modern',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'royal-blue-product',
  'Royal Blue Product Manager',
  'Outcome-driven two-column royal blue template highlighting Product Strategy, Metrics, and Launches.',
  'Colored Two-Column',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'amber-gold-executive',
  'Charcoal & Amber Leadership',
  'Refined amber-gold top accent for Staff Engineers, Engineering Managers, and Tech Leads.',
  'Colored Modern',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'violet-ai-research',
  'Violet AI & Data Science',
  'Crisp violet accent theme tailored for AI/ML Engineers, LLM Builders, and Data Scientists.',
  'Colored Modern',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'slate-photo-clean',
  'Slate Clean with Photo',
  'Minimalist monochrome/slate resume featuring a clean circular profile headshot at top-right.',
  'With Photo',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'navy-executive',
  'Navy Executive Photo Banner',
  'Distinguished dark navy header banner with framed profile portrait for Senior & Executive candidates.',
  'With Photo',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'forest-photo',
  'Forest Green Photo Banner',
  'Rich forest-green executive header banner paired with circular headshot and crisp structured layout.',
  'With Photo',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'plum-modern',
  'Plum Creative Photo Split',
  'Soft tinted plum header card with portrait designed for UI/UX & Design Engineers.',
  'With Photo',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cobalt-sidebar-photo',
  'Cobalt Dark Sidebar Photo',
  'Deep cobalt two-column sidebar highlighting your circular headshot, contact info, & core stack.',
  'With Photo',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'terracotta-photo-design',
  'Terracotta Creative Photo Banner',
  'Warm terracotta executive header banner with circular photo designed for Creative, Marketing, & Growth roles.',
  'With Photo',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ocean-photo-modern',
  'Ocean Cyan Two-Column Photo',
  'Light cyan-tinted left sidebar with profile headshot alongside clean metric-focused experience cards.',
  'With Photo',
  'resume',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-classic',
  'Classic Formal Letter',
  'Traditional black-and-white ATS-friendly cover letter with crisp typography and structured paragraph spacing.',
  'Cover Letter • Simple',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-minimal',
  'Minimal Swiss Cover Letter',
  'Ultra-clean typographic cover letter with generous margins and effortless scannability for startups and tech teams.',
  'Cover Letter • Simple',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-executive-clean',
  'Executive Formal Monochrome',
  'Authoritative single-column executive cover letter tailored for Principal Engineer, Architect, and Consulting roles.',
  'Cover Letter • Simple',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-emerald-modern',
  'Emerald Accent Letterhead',
  'Fresh emerald header accent bar paired with clean modern letterhead styling for Software & Product applicants.',
  'Cover Letter • Colored',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-indigo-letterhead',
  'Indigo Executive Banner Letter',
  'Polished indigo letterhead styling balanced with crisp modern readability for AI, ML, and Product roles.',
  'Cover Letter • Colored',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-teal-sidebar',
  'Teal Two-Column Cover Letter',
  'Distinctive dark teal left contact sidebar paired with spacious right-hand letter body column.',
  'Cover Letter • Colored',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-crimson-tech',
  'Crimson Bold Engineering Letter',
  'Sharp crimson-accented header rule with confident contemporary typography for competitive engineering roles.',
  'Cover Letter • Colored',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-navy-photo',
  'Navy Executive Photo Letter',
  'Deep navy corporate header banner featuring circular portrait frame and authoritative letterhead balance.',
  'Cover Letter • With Photo',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-plum-photo',
  'Plum Modern Studio Photo Letter',
  'Soft plum letterhead strip with circular portrait badge tailored for Design, UX Research, and Creative leads.',
  'Cover Letter • With Photo',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'cl-slate-photo',
  'Ocean Slate Two-Column Photo Letter',
  'Clean light sky-blue contact rail with circular headshot paired alongside refined cover letter typography.',
  'Cover Letter • With Photo',
  'cover-letter',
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-ieee-two-col',
  'IEEE Conference Two-Column',
  'IEEE-inspired two-column engineering paper with system diagram, equations, and benchmark table.',
  'Research Paper • IEEE',
  'research-paper',
  null,
  '% Froggie Research Paper Template: IEEE Conference Two-Column
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{1E3A8A}
\definecolor{rpSoft}{HTML}{EFF6FF}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{center}
  {\footnotesize\bfseries\color{rpAccent} IEEE INTERNATIONAL CONFERENCE ON DISTRIBUTED SYSTEMS (PREPRINT)} \\[5pt]
  {\fontsize{17}{21}\selectfont\sffamily Adaptive Quorum Sharding for Sub-Millisecond Edge Consensus} \\[6pt]
  {\normalsize\bfseries Aarav Kulkarni, Maya Nair, and Vikram Deshmukh} \\[2pt]
  {\footnotesize\color{rpMuted} Department of Computer Science, Institute of Technology • paper@froggie.site}
\end{center}
\vspace{2pt}\noindent{\color{rpAccent}\rule{\linewidth}{1.1pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Geo-distributed state machines often incur tail-latency amplification under asymmetric WAN packet jitter. We present QuorumShard, a dynamic lease-rebalancing protocol that reduces P99 commit latency by 41\% across five continents while preserving strict serializability without synchronous disk flushes on read paths.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Consensus Protocols, Edge Sharding, Tail Latency, Raft Optimization}
\vspace{4pt}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {Client Write};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {RTT Telemetry};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {Quorum Optimizer};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {Linearizable Commit};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
Modern edge compute workloads require linearizable state reads within tens of milliseconds of end-user devices. Static Raft leadership forces cross-region hops during bursty regional traffic shifts. QuorumShard continuously monitors round-trip variance and transfers shard leadership proactively during off-peak epochs.
\section{Related Work}
Prior work including EPaxos and Flexible Paxos relax read-write quorum intersections. However, both frameworks assume uniform link symmetry and omit lease-expiry hysteresis under transient BGP rerouting events.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
QuorumShard cuts tail commit latency nearly in half with zero safety regressions across 72 hours of chaos testing. Future work integrates Byzantine fault checks.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: IEEE Conference Two-Column\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{1E3A8A}\n\\definecolor{rpSoft}{HTML}{EFF6FF}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{center}\n  {\\footnotesize\\bfseries\\color{rpAccent} IEEE INTERNATIONAL CONFERENCE ON DISTRIBUTED SYSTEMS (PREPRINT)} \\\\[5pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Adaptive Quorum Sharding for Sub-Millisecond Edge Consensus} \\\\[6pt]\n  {\\normalsize\\bfseries Aarav Kulkarni, Maya Nair, and Vikram Deshmukh} \\\\[2pt]\n  {\\footnotesize\\color{rpMuted} Department of Computer Science, Institute of Technology • paper@froggie.site}\n\\end{center}\n\\vspace{2pt}\\noindent{\\color{rpAccent}\\rule{\\linewidth}{1.1pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Geo-distributed state machines often incur tail-latency amplification under asymmetric WAN packet jitter. We present QuorumShard, a dynamic lease-rebalancing protocol that reduces P99 commit latency by 41\\% across five continents while preserving strict serializability without synchronous disk flushes on read paths.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Consensus Protocols, Edge Sharding, Tail Latency, Raft Optimization}\n\\vspace{4pt}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {Client Write};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {RTT Telemetry};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Quorum Optimizer};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Linearizable Commit};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nModern edge compute workloads require linearizable state reads within tens of milliseconds of end-user devices. Static Raft leadership forces cross-region hops during bursty regional traffic shifts. QuorumShard continuously monitors round-trip variance and transfers shard leadership proactively during off-peak epochs.\n\\section{Related Work}\nPrior work including EPaxos and Flexible Paxos relax read-write quorum intersections. However, both frameworks assume uniform link symmetry and omit lease-expiry hysteresis under transient BGP rerouting events.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nQuorumShard cuts tail commit latency nearly in half with zero safety regressions across 72 hours of chaos testing. Future work integrates Byzantine fault checks.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nEach shard maintains a sliding RTT telemetry window W\\_k over the latest N=128 heartbeats and minimizes the expected weighted commit cost:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily L(q) = sum[i in Q] w\\_i \\textperiodcentered{} mu[i](W\\_k) + lambda \\textperiodcentered{} sigma[jitter](Q)}\n\\end{tcolorbox}\n\\noindent{\\footnotesize where mu\\_i tracks median RTT and lambda=0.35 penalizes high-variance links.}\n\n\\section{Experimental Evaluation}\nWe evaluated a 50k ops/s YCSB-A workload across Mumbai, Frankfurt, Virginia, Tokyo, and Singapore nodes under synthetic 35ms WAN jitter spikes.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Multi-Region Commit Benchmark (5 Nodes)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nBaseline Raft & 84.2 ms & 192.4 ms & \\textbf{--} \\\\\nFlexible Paxos & 61.5 ms & 141.0 ms & \\textbf{-26.7\\%} \\\\\nQuorumShard (Ours) & 34.8 ms & 78.6 ms & \\textbf{-59.1\\%} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize D. Ongaro and J. Ousterhout, \"In Search of an Understandable Consensus Algorithm,\" USENIX ATC, 2014.}\n  \\item {\\scriptsize H. Howard et al., \"Flexible Paxos: Quorum Intersection Revisited,\" OPODIS, 2016.}\n  \\item {\\scriptsize M. Corbett et al., \"Spanner: Google Globally Distributed Database,\" ACM TOCS, 2013.}\n  \\item {\\scriptsize A. Kulkarni et al., \"Adaptive Edge Leases at Scale,\" IEEE ICDCS Workshop, 2026.}\n\\end{enumerate}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1E3A8A',
  '#EFF6FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-acm-chi',
  'ACM Computing & HCI Paper',
  'ACM two-column publication with empirical user-study metrics, pipeline figure, and structured references.',
  'Research Paper • ACM',
  'research-paper',
  null,
  '% Froggie Research Paper Template: ACM Computing & HCI Paper
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{0F172A}
\definecolor{rpSoft}{HTML}{F8FAFC}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{center}
  {\footnotesize\bfseries\color{rpAccent} ACM CHI CONFERENCE ON HUMAN FACTORS IN COMPUTING SYSTEMS} \\[5pt]
  {\fontsize{17}{21}\selectfont\sffamily Low-Friction Voice Command Loops for Live Document Authoring} \\[6pt]
  {\normalsize\bfseries Riya Sharma, Rohan Kapoor, and Elena Chen} \\[2pt]
  {\footnotesize\color{rpMuted} Human-AI Interaction Lab • interaction-lab@froggie.site}
\end{center}
\vspace{2pt}\noindent{\color{rpAccent}\rule{\linewidth}{1.1pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Hands-free voice interfaces in structured editors frequently suffer from 2-second transcription pauses and syntax fragility. We study a sub-10ms deterministic intent cascade paired with Whisper streaming VAD across 42 technical authors writing modular LaTeX manuscripts.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Voice User Interfaces, Human-AI Co-Authoring, LaTeX, Low-Latency NLP}
\vspace{4pt}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {Mic Pre-Roll};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {VAD Speech Gate};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {Local Matcher};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {Studio Dispatch};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
Document authoring tools remain predominantly mouse-and-keyboard bound, creating accessibility bottlenecks for repetitive navigation and file refactoring tasks. Bridging speech recognition directly to deterministic UI command buses removes LLM round-trip stalls.
\section{Related Work}
Earlier multimodal IDE assistants relied exclusively on remote transformer inference for every utterance, yielding high median turnaround (1.8s) and frequent file-path hallucinations.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Local command routing paired with fallback tool calling achieves 96.4\% task reliability while slashing perceived latency.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: ACM Computing & HCI Paper\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{0F172A}\n\\definecolor{rpSoft}{HTML}{F8FAFC}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{center}\n  {\\footnotesize\\bfseries\\color{rpAccent} ACM CHI CONFERENCE ON HUMAN FACTORS IN COMPUTING SYSTEMS} \\\\[5pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Low-Friction Voice Command Loops for Live Document Authoring} \\\\[6pt]\n  {\\normalsize\\bfseries Riya Sharma, Rohan Kapoor, and Elena Chen} \\\\[2pt]\n  {\\footnotesize\\color{rpMuted} Human-AI Interaction Lab • interaction-lab@froggie.site}\n\\end{center}\n\\vspace{2pt}\\noindent{\\color{rpAccent}\\rule{\\linewidth}{1.1pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Hands-free voice interfaces in structured editors frequently suffer from 2-second transcription pauses and syntax fragility. We study a sub-10ms deterministic intent cascade paired with Whisper streaming VAD across 42 technical authors writing modular LaTeX manuscripts.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Voice User Interfaces, Human-AI Co-Authoring, LaTeX, Low-Latency NLP}\n\\vspace{4pt}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {Mic Pre-Roll};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {VAD Speech Gate};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Local Matcher};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Studio Dispatch};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nDocument authoring tools remain predominantly mouse-and-keyboard bound, creating accessibility bottlenecks for repetitive navigation and file refactoring tasks. Bridging speech recognition directly to deterministic UI command buses removes LLM round-trip stalls.\n\\section{Related Work}\nEarlier multimodal IDE assistants relied exclusively on remote transformer inference for every utterance, yielding high median turnaround (1.8s) and frequent file-path hallucinations.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nLocal command routing paired with fallback tool calling achieves 96.4\\% task reliability while slashing perceived latency.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nUtterances pass through a 600ms ring-buffer VAD detector and a deterministic bilingual matcher before selective escalation to RAG tool calling:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily T[total] = p[local] \\textperiodcentered{} T[bus] + (1 - p[local]) \\textperiodcentered{} (T[STT] + T[LLM])}\n\\end{tcolorbox}\n\\noindent{\\footnotesize In observed sessions, local hit rate p[local] = 0.78 yielded 3.6x faster perceived response.}\n\n\\section{Experimental Evaluation}\nWithin-subject trials measured NASA-TLX cognitive load across bilingual English/Hinglish file creation, renaming, and section navigation workflows.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Authoring Task Completion (n = 42 Users)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nLLM-Only Assistant & 1,940 ms & 81.2\\% & \\textbf{Baseline} \\\\\nKeyword Macro Bar & 420 ms & 74.5\\% & \\textbf{+4.6x} \\\\\nHybrid Command Bus & 185 ms & 96.4\\% & \\textbf{+10.5x} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize A. Radford et al., \"Robust Speech Recognition via Large-Scale Weak Supervision,\" ICML, 2023.}\n  \\item {\\scriptsize S. Card, T. Moran, and A. Newell, \"The Psychology of Human-Computer Interaction,\" 1983.}\n  \\item {\\scriptsize B. Hartmann et al., \"Design Patterns for Voice Multimodal Editing,\" ACM UIST, 2024.}\n  \\item {\\scriptsize R. Sharma et al., \"Deterministic Voice Command Buses,\" ACM CHI, 2026.}\n\\end{enumerate}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0F172A',
  '#F8FAFC',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-neurips-ml',
  'NeurIPS / ML Conference Preprint',
  'Clean indigo single-column Machine Learning conference format with attention math and ablation study.',
  'Research Paper • AI/ML',
  'research-paper',
  null,
  '% Froggie Research Paper Template: NeurIPS / ML Conference Preprint
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{4F46E5}
\definecolor{rpSoft}{HTML}{EEF2FF}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\noindent{\color{rpAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{rpAccent} ADVANCES IN NEURAL INFORMATION PROCESSING SYSTEMS (NEURIPS)} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Sparse Reciprocal Routing in Long-Context Mixture-of-Experts} \\[6pt]
{\normalsize\bfseries Siddharth Verma, Linnea Lindholm, and Priya Balasubramanian} \\[2pt]
{\footnotesize\color{rpMuted} Foundation Models Group • ml-research@froggie.site}\\[4pt]
\noindent{\color{rpAccent}\rule{\linewidth}{0.7pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Routing entropy collapse degrades downstream recall when Mixture-of-Experts decoders scale past 128k tokens. We introduce Reciprocal Token Routing (RTR), a bi-level Sinkhorn load-balancing objective that stabilizes expert utilization under zero-shot extrapolation with negligible FLOP overhead.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Mixture-of-Experts, Long Context, Sparse Routing, Scaling Laws}
\vspace{4pt}
{\footnotesize
\section{Introduction}
Modern reasoning transformers rely on conditional computation to decouple parameter capacity from per-token FLOPs. At ultra-long sequence lengths, naive top-k softmax gating concentrates tokens on fewer than 20\% of specialists.
\section{Related Work}
Switch Transformers and Expert-Choice routing mitigate overflow via auxiliary loss weights, yet degrade under variable-length batched decoding.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Reciprocal routing eliminates late-stage expert collapse and consistently lifts multi-document retrieval precision across 128k context spans.
\input{sections/references.tex}
}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: NeurIPS / ML Conference Preprint\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{4F46E5}\n\\definecolor{rpSoft}{HTML}{EEF2FF}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{rpAccent} ADVANCES IN NEURAL INFORMATION PROCESSING SYSTEMS (NEURIPS)} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Sparse Reciprocal Routing in Long-Context Mixture-of-Experts} \\\\[6pt]\n{\\normalsize\\bfseries Siddharth Verma, Linnea Lindholm, and Priya Balasubramanian} \\\\[2pt]\n{\\footnotesize\\color{rpMuted} Foundation Models Group • ml-research@froggie.site}\\\\[4pt]\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Routing entropy collapse degrades downstream recall when Mixture-of-Experts decoders scale past 128k tokens. We introduce Reciprocal Token Routing (RTR), a bi-level Sinkhorn load-balancing objective that stabilizes expert utilization under zero-shot extrapolation with negligible FLOP overhead.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Mixture-of-Experts, Long Context, Sparse Routing, Scaling Laws}\n\\vspace{4pt}\n{\\footnotesize\n\\section{Introduction}\nModern reasoning transformers rely on conditional computation to decouple parameter capacity from per-token FLOPs. At ultra-long sequence lengths, naive top-k softmax gating concentrates tokens on fewer than 20\\% of specialists.\n\\section{Related Work}\nSwitch Transformers and Expert-Choice routing mitigate overflow via auxiliary loss weights, yet degrade under variable-length batched decoding.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nReciprocal routing eliminates late-stage expert collapse and consistently lifts multi-document retrieval precision across 128k context spans.\n\\input{sections/references.tex}\n}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nRTR replaces unnormalized router logits Z in R\\textasciicircum{}{T \\texttimes{} E} with reciprocal column-normalized assignment scores prior to top-k dispatch:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily A~[t,e] = (exp(Z[t,e]/tau))/(sum[e''] exp(Z[t,e'']/tau)) \\textperiodcentered{} ((E)/(T) sum[t''] p[t'',e])\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont -alpha}}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Temperature tau=0.7 and damping alpha=0.5 enforce balanced token load without dropping tokens.}\n\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {128k Sequence};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {Router Logits};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Sinkhorn Norm};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Top-2 Experts};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\section{Experimental Evaluation}\nEvaluated on LongBench, GSM8K-CoT, and multi-hop Needle-in-a-Haystack retrieval across 128k sequence windows on H100 nodes.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: 128k Context Needle \\& Reasoning Benchmarks}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nDense 24B Baseline & 68.4\\% & 48 ms/tok & \\textbf{--} \\\\\nTop-2 MoE (Aux Loss) & 71.9\\% & 21 ms/tok & \\textbf{+3.5\\%} \\\\\nRTR-MoE (Ours) & 79.6\\% & 22 ms/tok & \\textbf{+11.2\\%} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize W. Fedus, B. Zoph, and N. Shazeer, \"Switch Transformers: Scaling to Trillion Parameter Models,\" JMLR, 2022.}\n  \\item {\\scriptsize A. Vaswani et al., \"Attention Is All You Need,\" NeurIPS, 2017.}\n  \\item {\\scriptsize Y. Zhou et al., \"Mixture-of-Experts with Expert Choice Routing,\" NeurIPS, 2022.}\n  \\item {\\scriptsize S. Verma et al., \"Reciprocal Token Routing at 128k Scale,\" arXiv:2601.04192, 2026.}\n\\end{enumerate}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-springer-lncs',
  'Springer LNCS Academic Paper',
  'Springer Lecture Notes in Computer Science layout with formal definitions, proofs, and algorithmic clarity.',
  'Research Paper • Springer',
  'research-paper',
  null,
  '% Froggie Research Paper Template: Springer LNCS Academic Paper
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{1D4ED8}
\definecolor{rpSoft}{HTML}{EFF6FF}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\noindent{\color{rpAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{rpAccent} SPRINGER LECTURE NOTES IN COMPUTER SCIENCE (LNCS VOL. 14820)} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Certified Deterministic Replay for Concurrent WebAssembly Runtimes} \\[6pt]
{\normalsize\bfseries Karan Mehta and Dr. Hanna Weber} \\[2pt]
{\footnotesize\color{rpMuted} Formal Verification Lab • lncs-authors@froggie.site}\\[4pt]
\noindent{\color{rpAccent}\rule{\linewidth}{0.7pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Reproducing Heisenbugs inside multi-threaded WebAssembly sandboxes requires intercepting shared atomic reads with bounded overhead. We formalize deterministic epoch logging and prove soundness against weak memory reorderings across 40+ benchmark workloads.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} WebAssembly, Formal Verification, Record-Replay, Deterministic Systems}
\vspace{4pt}
{\footnotesize
\section{Introduction}
Serverless edge runtimes increasingly host untrusted multi-tenant WebAssembly modules. Auditing transient concurrency failures post-deployment demands bit-exact execution replay.
\section{Related Work}
Hardware trace tools such as Intel PT introduce gigabyte-scale logs per minute, whereas language-level instrumation historically struggled with lock-free CAS loops.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Lightweight epoch instrumentation achieves deterministic thread schedules within 14\% runtime overhead inside unprivileged sandboxes.
\input{sections/references.tex}
}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: Springer LNCS Academic Paper\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{1D4ED8}\n\\definecolor{rpSoft}{HTML}{EFF6FF}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{rpAccent} SPRINGER LECTURE NOTES IN COMPUTER SCIENCE (LNCS VOL. 14820)} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Certified Deterministic Replay for Concurrent WebAssembly Runtimes} \\\\[6pt]\n{\\normalsize\\bfseries Karan Mehta and Dr. Hanna Weber} \\\\[2pt]\n{\\footnotesize\\color{rpMuted} Formal Verification Lab • lncs-authors@froggie.site}\\\\[4pt]\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Reproducing Heisenbugs inside multi-threaded WebAssembly sandboxes requires intercepting shared atomic reads with bounded overhead. We formalize deterministic epoch logging and prove soundness against weak memory reorderings across 40+ benchmark workloads.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} WebAssembly, Formal Verification, Record-Replay, Deterministic Systems}\n\\vspace{4pt}\n{\\footnotesize\n\\section{Introduction}\nServerless edge runtimes increasingly host untrusted multi-tenant WebAssembly modules. Auditing transient concurrency failures post-deployment demands bit-exact execution replay.\n\\section{Related Work}\nHardware trace tools such as Intel PT introduce gigabyte-scale logs per minute, whereas language-level instrumation historically struggled with lock-free CAS loops.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nLightweight epoch instrumentation achieves deterministic thread schedules within 14\\% runtime overhead inside unprivileged sandboxes.\n\\input{sections/references.tex}\n}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nEvery shared memory fence increments a logical thread clock C\\_theta, bounding log entropy strictly to synchronization points:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily for all t\\_1 < [hb] t\\_2: C(t\\_1) < C(t\\_2) => Replay(t\\_1) -> Replay(t\\_2)}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Guarantees identical happens-before schedules without serializing pure thread-local arithmetic.}\n\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {Wasm IR};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {Epoch Inject};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Fence Log};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Exact Replay};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\section{Experimental Evaluation}\nBenchmarked across 16-core server instances executing parallel Rust/C++ Wasm cryptography, raytracing, and SQLite workloads.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Record \\& Replay Runtime Overhead (SPEC-Wasm)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nLockstep Global Mutex & 3.82x & 4.1 MB/s & \\textbf{High stall} \\\\\nRR Kernel Trace & 1.94x & 28.5 MB/s & \\textbf{Privileged} \\\\\nEpoch-Wasm (Ours) & 1.14x & 0.9 MB/s & \\textbf{-70\\% size} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize A. Haas et al., \"Bringing the Web Up to Speed with WebAssembly,\" ACM PLDI, 2017.}\n  \\item {\\scriptsize R. O''Callahan et al., \"Engineering Record and Replay for Deployability,\" USENIX ATC, 2017.}\n  \\item {\\scriptsize C. Watt et al., \"Weakening WebAssembly Memory Models,\" OOPSLA, 2019.}\n  \\item {\\scriptsize K. Mehta and H. Weber, \"Certified Replay in Wasm,\" Springer LNCS, 2026.}\n\\end{enumerate}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-elsevier-journal',
  'Elsevier Journal & Highlights',
  'Elsevier-inspired engineering journal with Research Highlights card, graphical diagram, and two-column text.',
  'Research Paper • Elsevier',
  'research-paper',
  null,
  '% Froggie Research Paper Template: Elsevier Journal & Highlights
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{B45309}
\definecolor{rpSoft}{HTML}{FFFBEB}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]
  {\scriptsize\bfseries\color{rpAccent} JOURNAL OF CLEAN ENERGY \& SMART GRIDS — ELSEVIER ARTICLE IN PRESS} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily Physics-Informed Neural Forecasting for Microgrid Battery Dispatch} \\[4pt]
  {\small Neha Choudhary, Arjun Sengupta, and Lukas Novak \textemdash{} \color{rpMuted}Smart Energy Systems Institute • energy@froggie.site}
\end{tcolorbox}
\begin{tcolorbox}[colback=white,colframe=rpMuted!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=5pt,bottom=5pt]
  \textbf{\small Abstract:} {\footnotesize Renewable-heavy microgrids suffer thermal stress when model-free battery controllers violate electrochemical degradation constraints. We embed linearized Equivalent Circuit ODEs directly inside a quantile forecasting network across 18 months of campus telemetry.} \\[3pt]
  \textbf{\scriptsize Index Terms:} {\scriptsize\color{rpMuted} Microgrid Dispatch, Physics-Informed ML, Battery Degradation, Forecasting}
\end{tcolorbox}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {PV Telemetry};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {PINN Quantiles};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {ODE Guard};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {Optimal Dispatch};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
Solar generation volatility induces sharp peak-ramp deficits during evening demand surges. Unconstrained reinforcement schedules cycle lithium-iron-phosphate packs outside safe state-of-charge envelopes.
\section{Related Work}
Pure ARIMA and Gradient Boosted models capture diurnal seasonality well, yet fail to generalize under sudden cloud-cover transients without physical regularization.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Physics-informed quantile penalties cut battery capacity fade nearly in half while lowering grid peak import tariffs by 22\%.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: Elsevier Journal & Highlights\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{B45309}\n\\definecolor{rpSoft}{HTML}{FFFBEB}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]\n  {\\scriptsize\\bfseries\\color{rpAccent} JOURNAL OF CLEAN ENERGY \\& SMART GRIDS — ELSEVIER ARTICLE IN PRESS} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Physics-Informed Neural Forecasting for Microgrid Battery Dispatch} \\\\[4pt]\n  {\\small Neha Choudhary, Arjun Sengupta, and Lukas Novak \\textemdash{} \\color{rpMuted}Smart Energy Systems Institute • energy@froggie.site}\n\\end{tcolorbox}\n\\begin{tcolorbox}[colback=white,colframe=rpMuted!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=5pt,bottom=5pt]\n  \\textbf{\\small Abstract:} {\\footnotesize Renewable-heavy microgrids suffer thermal stress when model-free battery controllers violate electrochemical degradation constraints. We embed linearized Equivalent Circuit ODEs directly inside a quantile forecasting network across 18 months of campus telemetry.} \\\\[3pt]\n  \\textbf{\\scriptsize Index Terms:} {\\scriptsize\\color{rpMuted} Microgrid Dispatch, Physics-Informed ML, Battery Degradation, Forecasting}\n\\end{tcolorbox}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {PV Telemetry};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {PINN Quantiles};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {ODE Guard};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Optimal Dispatch};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nSolar generation volatility induces sharp peak-ramp deficits during evening demand surges. Unconstrained reinforcement schedules cycle lithium-iron-phosphate packs outside safe state-of-charge envelopes.\n\\section{Related Work}\nPure ARIMA and Gradient Boosted models capture diurnal seasonality well, yet fail to generalize under sudden cloud-cover transients without physical regularization.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nPhysics-informed quantile penalties cut battery capacity fade nearly in half while lowering grid peak import tariffs by 22\\%.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nWe add an ordinary differential residual penalty coupling cell current I\\_t and thermal rise T\\_t directly into training loss:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily L[phys] = ||(dSoC\\_t)/(dt) + (eta I\\_t)/(Q[nom])||\\_2\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 2} + beta max(0, T\\_t - T[max])}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Enforces coulombic conservation and thermal bounds throughout 24-hour lookahead horizons.}\n\n\\section{Experimental Evaluation}\nValidated on 15-minute metering traces from a 4.2 MWh solar-storage installation over four distinct monsoon and summer seasons.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: 12-Month Microgrid Dispatch Performance}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nRule-Based Threshold & 14.8\\% MAE & 9.2\\% Fade & \\textbf{Baseline} \\\\\nPure LSTM Dispatch & 7.9\\% MAE & 6.4\\% Fade & \\textbf{+18\\% life} \\\\\nPI-Quantile (Ours) & 4.1\\% MAE & 3.1\\% Fade & \\textbf{+49\\% life} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize M. Raissi et al., \"Physics-Informed Neural Networks,\" J. Comput. Phys., 2019.}\n  \\item {\\scriptsize K. Severson et al., \"Data-Driven Prediction of Battery Cycle Life,\" Nature Energy, 2019.}\n  \\item {\\scriptsize N. Choudhary et al., \"Physics-Constrained Microgrid Control,\" Applied Energy, 2026.}\n  \\item {\\scriptsize L. Novak et al., \"Quantile Solar Forecasting Benchmarks,\" IEEE PES, 2025.}\n\\end{enumerate}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-nature-letters',
  'Nature / Science Editorial Letter',
  'High-impact crimson editorial journal banner with structured concise findings and two-column results.',
  'Research Paper • Science',
  'research-paper',
  null,
  '% Froggie Research Paper Template: Nature / Science Editorial Letter
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{991B1B}
\definecolor{rpSoft}{HTML}{FEF2F2}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]
  {\scriptsize\bfseries\color{rpAccent} LETTERS IN COMPUTATIONAL BIOLOGY \& SYNTHETIC SCIENCE} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily Zero-Shot Variant Effect Mapping via Structural Protein Graphs} \\[4pt]
  {\small Dr. Kavita Iyer, Prof. David Okafor, and Mei-Ling Zhou \textemdash{} \color{rpMuted}Centre for Structural Genomics • bio-letters@froggie.site}
\end{tcolorbox}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Predicting pathogenic missense mutations across under-studied human proteins remains constrained by sparse multiple-sequence alignments. By fusing 3D residue contact graphs with masked backbone embeddings, we improve clinical variant discrimination AUC from 0.86 to 0.94 without supervised clinical labels.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Protein Language Models, Variant Effect, Geometric Deep Learning, Genomics}
\vspace{4pt}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {PDB 3D Graph};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {SE(3) Attention};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {Mask Log-Odds};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {ClinVar Score};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
Over 40\% of rare clinical missense variants remain classified as Variants of Uncertain Significance (VUS), delaying targeted diagnostics. Pure sequence-only transformers overlook long-range 3D pocket contacts.
\section{Related Work}
Alignment-based conservation metrics falter on fast-evolving disordered loops, motivating structure-conditioned geometric attention.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Injecting local 3D geometric frames closes key blind spots in missense variant scoring and accelerates rare-disease annotation.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: Nature / Science Editorial Letter\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{991B1B}\n\\definecolor{rpSoft}{HTML}{FEF2F2}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]\n  {\\scriptsize\\bfseries\\color{rpAccent} LETTERS IN COMPUTATIONAL BIOLOGY \\& SYNTHETIC SCIENCE} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Zero-Shot Variant Effect Mapping via Structural Protein Graphs} \\\\[4pt]\n  {\\small Dr. Kavita Iyer, Prof. David Okafor, and Mei-Ling Zhou \\textemdash{} \\color{rpMuted}Centre for Structural Genomics • bio-letters@froggie.site}\n\\end{tcolorbox}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Predicting pathogenic missense mutations across under-studied human proteins remains constrained by sparse multiple-sequence alignments. By fusing 3D residue contact graphs with masked backbone embeddings, we improve clinical variant discrimination AUC from 0.86 to 0.94 without supervised clinical labels.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Protein Language Models, Variant Effect, Geometric Deep Learning, Genomics}\n\\vspace{4pt}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {PDB 3D Graph};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {SE(3) Attention};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Mask Log-Odds};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {ClinVar Score};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nOver 40\\% of rare clinical missense variants remain classified as Variants of Uncertain Significance (VUS), delaying targeted diagnostics. Pure sequence-only transformers overlook long-range 3D pocket contacts.\n\\section{Related Work}\nAlignment-based conservation metrics falter on fast-evolving disordered loops, motivating structure-conditioned geometric attention.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nInjecting local 3D geometric frames closes key blind spots in missense variant scoring and accelerates rare-disease annotation.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nGiven Calpha coordinate frames (R\\_i, t\\_i), edge attention weights modulate log-odds mutation scores across 12-Angstrom shells:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily Delta LLR(i -> m) = log (P(m | G[3D], x[ / i]))/(P(w\\_i | G[3D], x[ / i]))}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Computed identically in single forward pass across full quaternary complexes.}\n\n\\section{Experimental Evaluation}\nBenchmarked across 217 deep mutational scanning assays and 18,400 curated pathogenic/benign human ClinVar alleles.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: ProteinGym \\& ClinVar Zero-Shot AUROC}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nSequence ESM-650M & 0.861 & 0.43 rho & \\textbf{--} \\\\\nMSA Conservation & 0.842 & 0.39 rho & \\textbf{-2.2\\%} \\\\\nGeoGraph-PLM (Ours) & 0.941 & 0.56 rho & \\textbf{+9.3\\%} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize J. Jumper et al., \"Highly Accurate Protein Structure Prediction with AlphaFold,\" Nature, 2021.}\n  \\item {\\scriptsize J. Meier et al., \"Language Models Enable Zero-Shot Prediction of Protein Function,\" NeurIPS, 2021.}\n  \\item {\\scriptsize P. Notin et al., \"ProteinGym: Large-Scale Benchmarks for Protein Fitness,\" NeurIPS, 2023.}\n  \\item {\\scriptsize K. Iyer et al., \"3D Graph Conditioning for Missense Variants,\" BioLetters, 2026.}\n\\end{enumerate}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#991B1B',
  '#FEF2F2',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-arxiv-preprint',
  'arXiv Clean Technical Preprint',
  'Minimal slate arXiv preprint format with mathematical derivations, clear sections, and clean tables.',
  'Research Paper • arXiv',
  'research-paper',
  null,
  '% Froggie Research Paper Template: arXiv Clean Technical Preprint
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{334155}
\definecolor{rpSoft}{HTML}{F8FAFC}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\noindent{\color{rpAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{rpAccent} ARXIV PREPRINT • CS.DB / CS.LG WORKING MANUSCRIPT} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Hybrid Reciprocal Rank Fusion over Quantized Vector \& GIN Indexes} \\[6pt]
{\normalsize\bfseries Sujeet Kumar and Ananya Deshmukh} \\[2pt]
{\footnotesize\color{rpMuted} Froggie Retrieval Systems Lab • retrieval@froggie.site}\\[4pt]
\noindent{\color{rpAccent}\rule{\linewidth}{0.7pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Pure dense embeddings frequently miss exact identifiers, library versions, and acronyms inside personal technical workspaces, while BM25 alone misses semantic paraphrases. We benchmark an in-database PostgreSQL HNSW + GIN tsvector RRF pipeline running under 18ms at zero external vector-DB cost.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Hybrid Search, pgvector, Full-Text Search, Reciprocal Rank Fusion, RAG}
\vspace{4pt}
{\footnotesize
\section{Introduction}
Retrieval-Augmented Generation pipelines over developer resumes, build logs, and job descriptions demand high recall on both exact symbols (e.g., K8s, PostgreSQL) and high-level semantic intent.
\section{Related Work}
Dedicated external vector databases complicate transactional consistency with user-level Row-Level Security (RLS) deletions and incur dual-write drift.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Keeping HNSW and GIN indexing transactional inside PostgreSQL simplifies tenant security while delivering 0.94 Recall@5.
\input{sections/references.tex}
}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: arXiv Clean Technical Preprint\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{334155}\n\\definecolor{rpSoft}{HTML}{F8FAFC}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{rpAccent} ARXIV PREPRINT • CS.DB / CS.LG WORKING MANUSCRIPT} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Hybrid Reciprocal Rank Fusion over Quantized Vector \\& GIN Indexes} \\\\[6pt]\n{\\normalsize\\bfseries Sujeet Kumar and Ananya Deshmukh} \\\\[2pt]\n{\\footnotesize\\color{rpMuted} Froggie Retrieval Systems Lab • retrieval@froggie.site}\\\\[4pt]\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Pure dense embeddings frequently miss exact identifiers, library versions, and acronyms inside personal technical workspaces, while BM25 alone misses semantic paraphrases. We benchmark an in-database PostgreSQL HNSW + GIN tsvector RRF pipeline running under 18ms at zero external vector-DB cost.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Hybrid Search, pgvector, Full-Text Search, Reciprocal Rank Fusion, RAG}\n\\vspace{4pt}\n{\\footnotesize\n\\section{Introduction}\nRetrieval-Augmented Generation pipelines over developer resumes, build logs, and job descriptions demand high recall on both exact symbols (e.g., K8s, PostgreSQL) and high-level semantic intent.\n\\section{Related Work}\nDedicated external vector databases complicate transactional consistency with user-level Row-Level Security (RLS) deletions and incur dual-write drift.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nKeeping HNSW and GIN indexing transactional inside PostgreSQL simplifies tenant security while delivering 0.94 Recall@5.\n\\input{sections/references.tex}\n}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nCandidate pools unify normalized 768-d cosine similarity ranks r[vec] with English GIN ts\\_rank\\_cd ranks r[fts] in one SQL CTE:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily RRF(d, q) = (1)/(k\\_0 + r[vec](d, q)) + (1.2)/(k\\_0 + r[fts](d, q)) + 0.25 \\textperiodcentered{} max(0, cos(e\\_d, e\\_q))}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Setting k\\_0 = 60 smoothly balances lexical exact matches alongside semantic vector neighbors.}\n\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {Query Embed + TS};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {HNSW Cosine};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {GIN FTS Rank};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {RRF Top-K};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\section{Experimental Evaluation}\nMeasured across 25,000 multi-tenant resume, ATS report, and job pipeline chunks backed by PostgreSQL 16 + pgvector.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Workspace RAG Retrieval Recall@5 \\& P95 Latency}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nDense Cosine Only & 0.78 & 14.1 ms & \\textbf{Misses codes} \\\\\nPostgres GIN FTS Only & 0.81 & 4.2 ms & \\textbf{Misses synonyms} \\\\\nIn-DB Hybrid RRF & 0.94 & 17.4 ms & \\textbf{+16\\% Recall} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize G. V. Cormack et al., \"Reciprocal Rank Fusion Outperforms Condorcet and Rank Learning,\" SIGIR, 2009.}\n  \\item {\\scriptsize Y. Malkov and D. Yashunin, \"Efficient and Robust HNSW Graph Search,\" IEEE TPAMI, 2018.}\n  \\item {\\scriptsize P. Lewis et al., \"Retrieval-Augmented Generation for Knowledge-Intensive NLP,\" NeurIPS, 2020.}\n  \\item {\\scriptsize S. Kumar and A. Deshmukh, \"Unified In-DB Hybrid RAG,\" Froggie Tech Report, 2026.}\n\\end{enumerate}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-cvpr-vision',
  'CVPR Computer Vision Paper',
  'Ocean-blue vision conference two-column style featuring perceptual metrics and vision pipeline diagram.',
  'Research Paper • Vision',
  'research-paper',
  null,
  '% Froggie Research Paper Template: CVPR Computer Vision Paper
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{0369A1}
\definecolor{rpSoft}{HTML}{F0F9FF}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{center}
  {\footnotesize\bfseries\color{rpAccent} IEEE / CVF CONFERENCE ON COMPUTER VISION \& PATTERN RECOGNITION} \\[5pt]
  {\fontsize{17}{21}\selectfont\sffamily Real-Time Document Layout Parsing via Multi-Scale Token Pyramids} \\[6pt]
  {\normalsize\bfseries Ishita Banerjee, Carlos Mendez, and Kenji Takahashi} \\[2pt]
  {\footnotesize\color{rpMuted} Document Vision Lab • cvpr-paper@froggie.site}
\end{center}
\vspace{2pt}\noindent{\color{rpAccent}\rule{\linewidth}{1.1pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Multi-column academic PDFs and cluttered resumes degrade naive OCR reading orders. We present LayoutPyramid, an anchor-free multi-scale token decoder achieving 97.2\% mAP reading-order accuracy at 48 FPS on single-GPU inference.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Document Layout Analysis, Vision Transformers, OCR Reading Order}
\vspace{4pt}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {PDF Raster};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {FPN Tokens};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {Cross-Scale Pair};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {Ordered JSON};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
Automated ATS parsers and screen readers regularly scramble sidebars, nested tables, and mathematical equations into interleaved streams of unparseable prose.
\section{Related Work}
Heavy two-stage Faster-RCNN pipelines struggle with dense small-font footnotes due to fixed 16px patch strides.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Deformable multi-scale queries cut inference latency by 2.5x while resolving overlapping sidebar columns reliably.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: CVPR Computer Vision Paper\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{0369A1}\n\\definecolor{rpSoft}{HTML}{F0F9FF}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{center}\n  {\\footnotesize\\bfseries\\color{rpAccent} IEEE / CVF CONFERENCE ON COMPUTER VISION \\& PATTERN RECOGNITION} \\\\[5pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Real-Time Document Layout Parsing via Multi-Scale Token Pyramids} \\\\[6pt]\n  {\\normalsize\\bfseries Ishita Banerjee, Carlos Mendez, and Kenji Takahashi} \\\\[2pt]\n  {\\footnotesize\\color{rpMuted} Document Vision Lab • cvpr-paper@froggie.site}\n\\end{center}\n\\vspace{2pt}\\noindent{\\color{rpAccent}\\rule{\\linewidth}{1.1pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Multi-column academic PDFs and cluttered resumes degrade naive OCR reading orders. We present LayoutPyramid, an anchor-free multi-scale token decoder achieving 97.2\\% mAP reading-order accuracy at 48 FPS on single-GPU inference.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Document Layout Analysis, Vision Transformers, OCR Reading Order}\n\\vspace{4pt}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {PDF Raster};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {FPN Tokens};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Cross-Scale Pair};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Ordered JSON};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nAutomated ATS parsers and screen readers regularly scramble sidebars, nested tables, and mathematical equations into interleaved streams of unparseable prose.\n\\section{Related Work}\nHeavy two-stage Faster-RCNN pipelines struggle with dense small-font footnotes due to fixed 16px patch strides.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nDeformable multi-scale queries cut inference latency by 2.5x while resolving overlapping sidebar columns reliably.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nWe fuse hierarchical feature maps P\\_2 ... P\\_5 via cross-scale deformable queries predicting reading precedence pairs:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily P(b\\_i < b\\_j) = sigma(w\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T} [f\\_i || f\\_j || Delta bbox[ij]])}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Enables topological reading-order sorting invariant to page column density.}\n\n\\section{Experimental Evaluation}\nTested across 80k annotated scientific journals, financial filings, and multi-column LaTeX resumes.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: DocLayNet \\& PubLayNet Evaluation}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nLayoutLMv3 Base & 93.1 mAP & 19 FPS & \\textbf{--} \\\\\nDiT-Large & 94.8 mAP & 11 FPS & \\textbf{-42\\% FPS} \\\\\nLayoutPyramid (Ours) & 97.2 mAP & 48 FPS & \\textbf{+2.5x speed} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize B. Pfitzmann et al., \"DocLayNet: A Large Human-Annotated Dataset for Layout,\" KDD, 2022.}\n  \\item {\\scriptsize Y. Huang et al., \"LayoutLMv3: Pre-training for Document AI,\" ACM MM, 2022.}\n  \\item {\\scriptsize X. Zhong et al., \"PubLayNet: Largest Dataset for Document Understanding,\" ICDAR, 2019.}\n  \\item {\\scriptsize I. Banerjee et al., \"Multi-Scale Reading-Order Transformers,\" CVPR, 2026.}\n\\end{enumerate}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0369A1',
  '#F0F9FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-systems-osdi',
  'OSDI / SOSP Distributed Systems',
  'Emerald green systems conference layout highlighting P99 latency, fault recovery, and cluster architecture.',
  'Research Paper • Systems',
  'research-paper',
  null,
  '% Froggie Research Paper Template: OSDI / SOSP Distributed Systems
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{059669}
\definecolor{rpSoft}{HTML}{ECFDF5}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\noindent{\color{rpAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{rpAccent} USENIX SYMPOSIUM ON OPERATING SYSTEMS DESIGN \& IMPLEMENTATION} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Zero-Copy Snapshot Streaming for Ephemeral Container Compilers} \\[6pt]
{\normalsize\bfseries Pranav Joshi and Elena Novak} \\[2pt]
{\footnotesize\color{rpMuted} Cloud Infrastructure Group • systems@froggie.site}\\[4pt]
\noindent{\color{rpAccent}\rule{\linewidth}{0.7pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Cold-starting isolated sandbox containers for compiler workloads spends 70\% of wall time re-hydrating read-only package caches. We design SnapCache, a user-space overlay page-cache prewarmer shrinking container LaTeX compile cold starts from 3.4s to 210ms.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Containers, Cold Start Optimization, OverlayFS, Sandboxed Compilers}
\vspace{4pt}
{\footnotesize
\section{Introduction}
On-demand compilation backends (TeX, Rust, Wasm) run untrusted code in ephemeral temp directories, sacrificing hot OS page-cache locality unless caches are memory-mapped upfront.
\section{Related Work}
Full VM snapshot restore solutions such as Firecracker reduce startup time yet impose high hypervisor memory overhead on multi-tenant nodes.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Deterministic bundle pre-warming eliminates cold-start network bottlenecks cleanly with zero security relaxation.
\input{sections/references.tex}
}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: OSDI / SOSP Distributed Systems\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{059669}\n\\definecolor{rpSoft}{HTML}{ECFDF5}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{rpAccent} USENIX SYMPOSIUM ON OPERATING SYSTEMS DESIGN \\& IMPLEMENTATION} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Zero-Copy Snapshot Streaming for Ephemeral Container Compilers} \\\\[6pt]\n{\\normalsize\\bfseries Pranav Joshi and Elena Novak} \\\\[2pt]\n{\\footnotesize\\color{rpMuted} Cloud Infrastructure Group • systems@froggie.site}\\\\[4pt]\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Cold-starting isolated sandbox containers for compiler workloads spends 70\\% of wall time re-hydrating read-only package caches. We design SnapCache, a user-space overlay page-cache prewarmer shrinking container LaTeX compile cold starts from 3.4s to 210ms.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Containers, Cold Start Optimization, OverlayFS, Sandboxed Compilers}\n\\vspace{4pt}\n{\\footnotesize\n\\section{Introduction}\nOn-demand compilation backends (TeX, Rust, Wasm) run untrusted code in ephemeral temp directories, sacrificing hot OS page-cache locality unless caches are memory-mapped upfront.\n\\section{Related Work}\nFull VM snapshot restore solutions such as Firecracker reduce startup time yet impose high hypervisor memory overhead on multi-tenant nodes.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nDeterministic bundle pre-warming eliminates cold-start network bottlenecks cleanly with zero security relaxation.\n\\input{sections/references.tex}\n}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nWe hash the immutable bundle prefix H(B) once at build time and bind read-only pages via CoW overlay mounts:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily T[compile] = T[mmap](H(B)) + T[pass](L[tex]) ~ 210 ms}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Eliminates network fetches across --untrusted sandboxed compiler invocations.}\n\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {Base Layer};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {TeX Warm Cache};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {tmpfs Workdir};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {PDF Binary};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\section{Experimental Evaluation}\nMeasured under 200 concurrent compile HTTP requests on 4-vCPU Linux containers using Tectonic 0.17.0.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Sandbox Compile Latency Breakdown (A4 Project)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nUncached Container & 3,420 ms & 185 MB Net & \\textbf{Baseline} \\\\\nNFS Shared Bundle & 890 ms & 0 MB Net & \\textbf{I/O contention} \\\\\nSnapCache Prewarmed & 210 ms & 0 MB Net & \\textbf{16.2x faster} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize A. Agache et al., \"Firecracker: Lightweight Virtualization for Serverless,\" NSDI, 2020.}\n  \\item {\\scriptsize T. Harter et al., \"Slacker: Fast Distribution with Lazy Docker Containers,\" FAST, 2016.}\n  \\item {\\scriptsize P. Williams et al., \"Tectonic: Modernizing TeX Package Delivery,\" TUGboat, 2022.}\n  \\item {\\scriptsize P. Joshi and E. Novak, \"Zero-Copy Sandbox Caches,\" OSDI, 2026.}\n\\end{enumerate}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-bioinformatics',
  'Bioinformatics & Genomics Journal',
  'Teal academic journal two-column layout with pipeline flowchart and clinical cohort statistics.',
  'Research Paper • Bio/Med',
  'research-paper',
  null,
  '% Froggie Research Paper Template: Bioinformatics & Genomics Journal
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{0F766E}
\definecolor{rpSoft}{HTML}{F0FDFA}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]
  {\scriptsize\bfseries\color{rpAccent} OXFORD BIOINFORMATICS — GENOME ANALYSIS \& COMPUTATIONAL PIPELINES} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily Fast Single-Cell Trajectory Alignment Using Optimal Transport} \\[4pt]
  {\small Dr. Meera Subramanian, Aditya Rao, and Sofia Morales \textemdash{} \color{rpMuted}Computational Biomedicine Unit • genomics@froggie.site}
\end{tcolorbox}
\begin{tcolorbox}[colback=white,colframe=rpMuted!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=5pt,bottom=5pt]
  \textbf{\small Abstract:} {\footnotesize Single-cell RNA sequencing datasets now exceed one million cells, making quadratic pairwise Wasserstein distances intractable during trajectory inference. We formulate a sparse Nystrom-accelerated Sinkhorn solver scaling linearly to 1.2M transcriptomes in 42 seconds.} \\[3pt]
  \textbf{\scriptsize Index Terms:} {\scriptsize\color{rpMuted} scRNA-seq, Optimal Transport, Trajectory Inference, Computational Biology}
\end{tcolorbox}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {UMI Matrix};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {Landmark PCA};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {Sparse Sinkhorn};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {Lineage Tree};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
Mapping cellular differentiation branches across time-series embryos requires aligning sparse, high-dimensional count matrices under technical batch noise.
\section{Related Work}
Graph-based diffusion pseudotime struggles across discontinuous lineage bifurcations observed in perturbation screens.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Sparse low-rank optimal transport scales single-cell lineage reconstruction cleanly onto workstation GPUs.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: Bioinformatics & Genomics Journal\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{0F766E}\n\\definecolor{rpSoft}{HTML}{F0FDFA}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]\n  {\\scriptsize\\bfseries\\color{rpAccent} OXFORD BIOINFORMATICS — GENOME ANALYSIS \\& COMPUTATIONAL PIPELINES} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Fast Single-Cell Trajectory Alignment Using Optimal Transport} \\\\[4pt]\n  {\\small Dr. Meera Subramanian, Aditya Rao, and Sofia Morales \\textemdash{} \\color{rpMuted}Computational Biomedicine Unit • genomics@froggie.site}\n\\end{tcolorbox}\n\\begin{tcolorbox}[colback=white,colframe=rpMuted!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=5pt,bottom=5pt]\n  \\textbf{\\small Abstract:} {\\footnotesize Single-cell RNA sequencing datasets now exceed one million cells, making quadratic pairwise Wasserstein distances intractable during trajectory inference. We formulate a sparse Nystrom-accelerated Sinkhorn solver scaling linearly to 1.2M transcriptomes in 42 seconds.} \\\\[3pt]\n  \\textbf{\\scriptsize Index Terms:} {\\scriptsize\\color{rpMuted} scRNA-seq, Optimal Transport, Trajectory Inference, Computational Biology}\n\\end{tcolorbox}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {UMI Matrix};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {Landmark PCA};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Sparse Sinkhorn};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Lineage Tree};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nMapping cellular differentiation branches across time-series embryos requires aligning sparse, high-dimensional count matrices under technical batch noise.\n\\section{Related Work}\nGraph-based diffusion pseudotime struggles across discontinuous lineage bifurcations observed in perturbation screens.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nSparse low-rank optimal transport scales single-cell lineage reconstruction cleanly onto workstation GPUs.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nLandmarks K << N factorize the Gibbs kernel K ~ U V\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T}, preserving entropic transport cost bounds:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily min[Pi in U(a, b)] < Pi, C >\\_F - eps H(Pi)}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Solved in O(NK) time per Sinkhorn scaling step.}\n\n\\section{Experimental Evaluation}\nTested across human hematopoietic differentiation and mouse organogenesis single-cell atlases.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Large Atlas Trajectory Benchmark (1.2M Cells)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nFull Sinkhorn OT & OOM (>64 GB) & -- & \\textbf{Fails >250k} \\\\\nPAGA Graph Diffusion & 194 s & 0.79 ARI & \\textbf{--} \\\\\nSparse Nystrom OT & 42 s & 0.91 ARI & \\textbf{4.6x faster} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize G. Schiebinger et al., \"Optimal-Transport Analysis of Single-Cell Gene Expression,\" Cell, 2019.}\n  \\item {\\scriptsize M. Cuturi, \"Sinkhorn Distances: Lightspeed Computation of Optimal Transport,\" NeurIPS, 2013.}\n  \\item {\\scriptsize F. A. Wolf et al., \"PAGA: Graph Abstraction Reconciles Clustering with Trajectories,\" Genome Biol., 2019.}\n  \\item {\\scriptsize M. Subramanian et al., \"Nystrom OT for Million-Cell Atlases,\" Bioinformatics, 2026.}\n\\end{enumerate}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0F766E',
  '#F0FDFA',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-quant-finance',
  'Quantitative Finance & Econometrics',
  'Charcoal executive paper style with stochastic differential math, Sharpe metrics, and empirical table.',
  'Research Paper • Finance',
  'research-paper',
  null,
  '% Froggie Research Paper Template: Quantitative Finance & Econometrics
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{1E293B}
\definecolor{rpSoft}{HTML}{F1F5F9}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\noindent{\color{rpAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{rpAccent} JOURNAL OF COMPUTATIONAL FINANCE \& ECONOMETRIC METHODS} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Vol-Managed Cross-Sectional Momentum Under Transaction Friction} \\[6pt]
{\normalsize\bfseries Raghavendra Singhania and Claire Beaumont} \\[2pt]
{\footnotesize\color{rpMuted} Quantitative Asset Pricing Group • quant@froggie.site}\\[4pt]
\noindent{\color{rpAccent}\rule{\linewidth}{0.7pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Standard equity momentum strategies suffer severe left-tail crashes during volatility regime switches. Incorporating realized bipower-variation scaling and L1 turnover penalties boosts net out-of-sample Sharpe ratio from 0.64 to 1.18 across 25 years of global equity panels.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Quantitative Finance, Momentum Crashes, Convex Optimization, Microstructure}
\vspace{4pt}
{\footnotesize
\section{Introduction}
Market-neutral momentum portfolios accumulate hidden short-volatility convexity after prolonged market drawdowns, exposing funds to sharp rebound losses.
\section{Related Work}
Classical Barroso-Santa-Clara inverse-variance targeting improves gross returns yet incurs high turnover slippage in mid-cap universes.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Convex turnover regularization converts gross volatility management into durable net outperformance after costs.
\input{sections/references.tex}
}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: Quantitative Finance & Econometrics\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{1E293B}\n\\definecolor{rpSoft}{HTML}{F1F5F9}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{rpAccent} JOURNAL OF COMPUTATIONAL FINANCE \\& ECONOMETRIC METHODS} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Vol-Managed Cross-Sectional Momentum Under Transaction Friction} \\\\[6pt]\n{\\normalsize\\bfseries Raghavendra Singhania and Claire Beaumont} \\\\[2pt]\n{\\footnotesize\\color{rpMuted} Quantitative Asset Pricing Group • quant@froggie.site}\\\\[4pt]\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Standard equity momentum strategies suffer severe left-tail crashes during volatility regime switches. Incorporating realized bipower-variation scaling and L1 turnover penalties boosts net out-of-sample Sharpe ratio from 0.64 to 1.18 across 25 years of global equity panels.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Quantitative Finance, Momentum Crashes, Convex Optimization, Microstructure}\n\\vspace{4pt}\n{\\footnotesize\n\\section{Introduction}\nMarket-neutral momentum portfolios accumulate hidden short-volatility convexity after prolonged market drawdowns, exposing funds to sharp rebound losses.\n\\section{Related Work}\nClassical Barroso-Santa-Clara inverse-variance targeting improves gross returns yet incurs high turnover slippage in mid-cap universes.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nConvex turnover regularization converts gross volatility management into durable net outperformance after costs.\n\\input{sections/references.tex}\n}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nPortfolio weights w\\_t solve a daily quadratic program penalizing turnover against estimated slippage vector c:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily max[w\\_t] w\\_t\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T} alpha\\_t - (gamma)/(2) w\\_t\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T} Sigma\\_t w\\_t - c\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T} |w\\_t - w[t-1]|}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Yields a closed-form no-trade zone mitigating noisy signal reversals.}\n\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {Order Book};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {Bipower Vol};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Convex QP Solver};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Net Alpha};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\section{Experimental Evaluation}\nEvaluated on top-1500 liquid equities incorporating dynamic bid-ask spreads and realistic square-root market impact.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Out-of-Sample Equity Backtest (2001--2025, Net bps)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nUnscaled 12-1 Mom & 0.64 & -46.2\\% MaxDD & \\textbf{142\\% Turn} \\\\\nInv-Vol Scaled & 0.92 & -21.8\\% MaxDD & \\textbf{118\\% Turn} \\\\\nFriction-Aware QP & 1.18 & -12.4\\% MaxDD & \\textbf{64\\% Turn} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize P. Barroso and P. Santa-Clara, \"Momentum Has Its Moments,\" J. Financial Economics, 2015.}\n  \\item {\\scriptsize K. Daniel and T. Moskowitz, \"Momentum Crashes,\" J. Financial Economics, 2016.}\n  \\item {\\scriptsize N. Gârleanu and L. Pedersen, \"Dynamic Trading with Predictable Returns,\" J. Finance, 2013.}\n  \\item {\\scriptsize R. Singhania and C. Beaumont, \"Convex Momentum Regularization,\" JCF, 2026.}\n\\end{enumerate}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1E293B',
  '#F1F5F9',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-robotics-icra',
  'ICRA Robotics & Control Paper',
  'Terracotta robotics conference two-column paper with control loop architecture and hardware benchmarks.',
  'Research Paper • Robotics',
  'research-paper',
  null,
  '% Froggie Research Paper Template: ICRA Robotics & Control Paper
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{C2410C}
\definecolor{rpSoft}{HTML}{FFF7ED}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{center}
  {\footnotesize\bfseries\color{rpAccent} IEEE INTERNATIONAL CONFERENCE ON ROBOTICS AND AUTOMATION (ICRA)} \\[5pt]
  {\fontsize{17}{21}\selectfont\sffamily Whole-Body MPC for Bipedal Stairs Traversal on Uncertain Terrain} \\[6pt]
  {\normalsize\bfseries Devansh Patel, Hiroshi Sato, and Laura Rossi} \\[2pt]
  {\footnotesize\color{rpMuted} Autonomous Locomotion Lab • robotics@froggie.site}
\end{center}
\vspace{2pt}\noindent{\color{rpAccent}\rule{\linewidth}{1.1pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Legged robots traversing wet or uneven staircases face sudden foot-slip impulses that destabilize open-loop ZMP planners. We pair an embedded 500 Hz centroidal MPC with IMU slip estimation, achieving 98.5\% traversal success across unmapped concrete and gravel steps.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Legged Locomotion, Model Predictive Control, Whole-Body Dynamics}
\vspace{4pt}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {IMU + Force};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {Slip Observer};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {500Hz MPC QP};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {Joint Torques};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
Dynamic bipedal locomotion outside curated laboratories demands tight coupling between proprioceptive state estimation and receding-horizon torque optimization.
\section{Related Work}
Pure Reinforcement Learning policies exhibit jittery contact transitions without explicit friction-cone inequality constraints.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Combining explicit contact friction constraints with sub-2ms MPC enables agile outdoor traversal on unseen stair geometry.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: ICRA Robotics & Control Paper\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{C2410C}\n\\definecolor{rpSoft}{HTML}{FFF7ED}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{center}\n  {\\footnotesize\\bfseries\\color{rpAccent} IEEE INTERNATIONAL CONFERENCE ON ROBOTICS AND AUTOMATION (ICRA)} \\\\[5pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Whole-Body MPC for Bipedal Stairs Traversal on Uncertain Terrain} \\\\[6pt]\n  {\\normalsize\\bfseries Devansh Patel, Hiroshi Sato, and Laura Rossi} \\\\[2pt]\n  {\\footnotesize\\color{rpMuted} Autonomous Locomotion Lab • robotics@froggie.site}\n\\end{center}\n\\vspace{2pt}\\noindent{\\color{rpAccent}\\rule{\\linewidth}{1.1pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Legged robots traversing wet or uneven staircases face sudden foot-slip impulses that destabilize open-loop ZMP planners. We pair an embedded 500 Hz centroidal MPC with IMU slip estimation, achieving 98.5\\% traversal success across unmapped concrete and gravel steps.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Legged Locomotion, Model Predictive Control, Whole-Body Dynamics}\n\\vspace{4pt}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {IMU + Force};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {Slip Observer};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {500Hz MPC QP};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Joint Torques};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nDynamic bipedal locomotion outside curated laboratories demands tight coupling between proprioceptive state estimation and receding-horizon torque optimization.\n\\section{Related Work}\nPure Reinforcement Learning policies exhibit jittery contact transitions without explicit friction-cone inequality constraints.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nCombining explicit contact friction constraints with sub-2ms MPC enables agile outdoor traversal on unseen stair geometry.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nCentroidal momentum rate balances contact reaction wrenches f\\_j constrained inside linearized friction pyramids:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily d(h)/dt\\_G = sum[j=1]\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont n\\_c} f\\_j ; (p\\_j - c) \\texttimes{} f\\_j + tau\\_j - mg ; 0}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Solved via warm-started Riccati QP within a strict 1.6ms real-time cycle budget.}\n\n\\section{Experimental Evaluation}\nHardware experiments ran on a 22-DoF torque-controlled humanoid over variable 14–21 cm risers with wet epoxy treads.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Physical Bipedal Hardware Trials (100 Stair Runs)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nRL Blind Policy & 82\\% & 0.38 m/s & \\textbf{18 slips} \\\\\nNominal ZMP & 89\\% & 0.45 m/s & \\textbf{9 slips} \\\\\nSlip-Aware MPC & 98.5\\% & 0.62 m/s & \\textbf{1 slip} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize J. Di Carlo et al., \"Dynamic Locomotion in the MIT Cheetah 3 via Convex MPC,\" IROS, 2018.}\n  \\item {\\scriptsize R. Tedrake, \"Underactuated Robotics: Algorithms for Walking and Balancing,\" MIT Press, 2024.}\n  \\item {\\scriptsize D. Patel et al., \"Slip-Compensated Centroidal MPC for Bipeds,\" IEEE ICRA, 2026.}\n  \\item {\\scriptsize S. Kuindersma et al., \"Optimization-Based Locomotion Control,\" Auton. Robots, 2016.}\n\\end{enumerate}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#C2410C',
  '#FFF7ED',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-cybersecurity-sp',
  'IEEE Security & Privacy Paper',
  'Deep rose cybersecurity conference paper covering threat models, rate-limit defense, and security bounds.',
  'Research Paper • Security',
  'research-paper',
  null,
  '% Froggie Research Paper Template: IEEE Security & Privacy Paper
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{BE123C}
\definecolor{rpSoft}{HTML}{FFF1F2}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]
  {\scriptsize\bfseries\color{rpAccent} IEEE SYMPOSIUM ON SECURITY AND PRIVACY — APPLIED CRYPTO \& AUTH} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily Multi-Bucket Progressive Lockouts Against Distributed Credential Stuffing} \\[4pt]
  {\small Tanvi Deshpande and Marcus Thorne \textemdash{} \color{rpMuted}Application Security Group • security-paper@froggie.site}
\end{tcolorbox}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Low-and-slow credential stuffing rotates residential proxies cleanly past single-IP rate limiters while per-account lockouts enable targeted Denial-of-Service. We design a triple-bucket atomic PostgreSQL RPC gate that halts both vector classes with sub-2ms query overhead and zero false lockouts.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Authentication Security, Rate Limiting, Credential Stuffing, PostgreSQL RPC}
\vspace{4pt}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {Login Request};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {3-Bucket RPC};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {Turnstile Gate};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {3h Lockout};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
Automated credential replay attacks leverage breached username-password pairs distributed across thousands of rotating edge proxies.
\section{Related Work}
Single-dimension sliding windows either miss distributed attacks spread over wide IP subnets or permit legitimate corporate NAT gateways to lock out innocent users.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Atomic multi-bucket scoring combined with adaptive challenge thresholds blocks 99.4\% of stuffing waves without degrading UX.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: IEEE Security & Privacy Paper\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{BE123C}\n\\definecolor{rpSoft}{HTML}{FFF1F2}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]\n  {\\scriptsize\\bfseries\\color{rpAccent} IEEE SYMPOSIUM ON SECURITY AND PRIVACY — APPLIED CRYPTO \\& AUTH} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Multi-Bucket Progressive Lockouts Against Distributed Credential Stuffing} \\\\[4pt]\n  {\\small Tanvi Deshpande and Marcus Thorne \\textemdash{} \\color{rpMuted}Application Security Group • security-paper@froggie.site}\n\\end{tcolorbox}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Low-and-slow credential stuffing rotates residential proxies cleanly past single-IP rate limiters while per-account lockouts enable targeted Denial-of-Service. We design a triple-bucket atomic PostgreSQL RPC gate that halts both vector classes with sub-2ms query overhead and zero false lockouts.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Authentication Security, Rate Limiting, Credential Stuffing, PostgreSQL RPC}\n\\vspace{4pt}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {Login Request};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {3-Bucket RPC};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Turnstile Gate};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {3h Lockout};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nAutomated credential replay attacks leverage breached username-password pairs distributed across thousands of rotating edge proxies.\n\\section{Related Work}\nSingle-dimension sliding windows either miss distributed attacks spread over wide IP subnets or permit legitimate corporate NAT gateways to lock out innocent users.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nAtomic multi-bucket scoring combined with adaptive challenge thresholds blocks 99.4\\% of stuffing waves without degrading UX.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nEvery sign-in evaluates exact (email, ip), email-only, and ip-only buckets atomically, surfacing Turnstile at threshold T\\_1=4 and locking at T\\_2=7:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily B(e, ip) = max(C[e,ip], I[unique(e) >= tau], C[e])}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Atomic database row locks prevent race conditions across horizontally scaled API replicas.}\n\n\\section{Experimental Evaluation}\nSimulated realistic corporate proxy traffic interleaved with botnet proxy credential stuffing bursts in PostgreSQL.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Simulated Attack Mitigation (1M Login Stream)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nIP-Only Limiter & 44.1\\% Blocked & 4.2\\% FP & \\textbf{Bypassed by NAT} \\\\\nEmail-Only Lock & 79.3\\% Blocked & 8.7\\% DoS & \\textbf{Account lock DoS} \\\\\n3-Bucket RPC Gate & 99.4\\% Blocked & 0.3\\% FP & \\textbf{<1.8ms DB RPC} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize J. Bonneau et al., \"The Quest to Replace Passwords,\" IEEE S\\&P, 2012.}\n  \\item {\\scriptsize P. Wang et al., \"Anatomy of Distributed Credential Stuffing Campaigns,\" USENIX Security, 2023.}\n  \\item {\\scriptsize OWASP Foundation, \"Credential Stuffing Prevention Cheat Sheet,\" 2025.}\n  \\item {\\scriptsize T. Deshpande and M. Thorne, \"Triple-Bucket Progressive Auth Lockouts,\" IEEE S\\&P, 2026.}\n\\end{enumerate}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-physics-revtex',
  'Physical Review Letters Style',
  'High-density monochrome theoretical & experimental physics manuscript with equations and uncertainty data.',
  'Research Paper • Physics',
  'research-paper',
  null,
  '% Froggie Research Paper Template: Physical Review Letters Style
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{171D16}
\definecolor{rpSoft}{HTML}{F4F4F5}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\begin{center}
  {\footnotesize\bfseries\color{rpAccent} LETTERS IN CONDENSED MATTER \& QUANTUM OPTICS} \\[5pt]
  {\fontsize{17}{21}\selectfont\sffamily Floquet Topological Edge States in Driven Photonic Waveguides} \\[6pt]
  {\normalsize\bfseries Aditi Chatterjee and Dr. Henrik Lindqvist} \\[2pt]
  {\footnotesize\color{rpMuted} Quantum Photonics Laboratory • physics@froggie.site}
\end{center}
\vspace{2pt}\noindent{\color{rpAccent}\rule{\linewidth}{1.1pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Periodic refractive-index modulation induces robust unidirectional edge modes resilient against structural fabrication disorder. We measure protected transmission across a 42-resonator silicon-nitride ring array at telecommunication wavelengths with sub-0.2 dB scattering loss.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Floquet Photonics, Topological Insulators, Silicon Nitride, Quantum Optics}
\vspace{4pt}
\begin{center}
\begin{tikzpicture}[scale=0.72, transform shape]
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (a) at (0,0) {1550nm Pump};
  \node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (b) at (2.8,0) {EO Phase Mod};
  \node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (c) at (5.6,0) {Chern Lattice};
  \node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\scriptsize\bfseries] (d) at (8.4,0) {Chiral Output};
  \draw[->, thick, rpAccent] (a) -- (b);
  \draw[->, thick, rpAccent] (b) -- (c);
  \draw[->, thick, rpAccent] (c) -- (d);
\end{tikzpicture}
\end{center}
\begin{multicols}{2}
{\footnotesize
\section{Introduction}
On-chip optical isolators traditionally require magneto-optic garnets that resist monolithic CMOS integration. Time-periodic synthetic gauge fields offer an integrable alternative.
\section{Related Work}
Static coupled-resonator arrays suffer backscattering above lambda/20 sidewall roughness without topological protection.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Experimental verification establishes defect-immune optical routing cleanly compatible with silicon-nitride foundry processes.
\input{sections/references.tex}
}
\end{multicols}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: Physical Review Letters Style\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{171D16}\n\\definecolor{rpSoft}{HTML}{F4F4F5}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\begin{center}\n  {\\footnotesize\\bfseries\\color{rpAccent} LETTERS IN CONDENSED MATTER \\& QUANTUM OPTICS} \\\\[5pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Floquet Topological Edge States in Driven Photonic Waveguides} \\\\[6pt]\n  {\\normalsize\\bfseries Aditi Chatterjee and Dr. Henrik Lindqvist} \\\\[2pt]\n  {\\footnotesize\\color{rpMuted} Quantum Photonics Laboratory • physics@froggie.site}\n\\end{center}\n\\vspace{2pt}\\noindent{\\color{rpAccent}\\rule{\\linewidth}{1.1pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Periodic refractive-index modulation induces robust unidirectional edge modes resilient against structural fabrication disorder. We measure protected transmission across a 42-resonator silicon-nitride ring array at telecommunication wavelengths with sub-0.2 dB scattering loss.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Floquet Photonics, Topological Insulators, Silicon Nitride, Quantum Optics}\n\\vspace{4pt}\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {1550nm Pump};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {EO Phase Mod};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Chern Lattice};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Chiral Output};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\begin{multicols}{2}\n{\\footnotesize\n\\section{Introduction}\nOn-chip optical isolators traditionally require magneto-optic garnets that resist monolithic CMOS integration. Time-periodic synthetic gauge fields offer an integrable alternative.\n\\section{Related Work}\nStatic coupled-resonator arrays suffer backscattering above lambda/20 sidewall roughness without topological protection.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nExperimental verification establishes defect-immune optical routing cleanly compatible with silicon-nitride foundry processes.\n\\input{sections/references.tex}\n}\n\\end{multicols}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nUnder harmonic driving amplitude Omega, the effective Floquet Hamiltonian acquires an artificial Peierls phase phi[ij]:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily H[eff] = -J sum[< i,j >] e\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont i phi[ij]} a*\\_i\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont +} a*\\_j + sum\\_i Delta\\_i a*\\_i\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont +} a*\\_i}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Yields a bulk Chern number C = +1 invariant across modulation frequency detunings.}\n\n\\section{Experimental Evaluation}\nContinuous-wave tunable laser sweeps around 1550nm confirmed chiral edge propagation even across two intentionally severed perimeter sites.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Waveguide Transmission \\& Disorder Tolerance}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nTrivial Ring Array & 11.4 dB Loss & No Gap & \\textbf{High backscatter} \\\\\nStatic SSH Chain & 4.1 dB Loss & 42 GHz & \\textbf{Edge sensitive} \\\\\nFloquet Chern Lattice & 0.18 dB Loss & 96 GHz & \\textbf{Immune to defect} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize M. C. Rechtsman et al., \"Photonic Floquet Topological Insulators,\" Nature, 2013.}\n  \\item {\\scriptsize T. Ozawa et al., \"Topological Photonics,\" Rev. Mod. Phys., 2019.}\n  \\item {\\scriptsize S. Mittal et al., \"Topological Source of Quantum Photons,\" Nature, 2018.}\n  \\item {\\scriptsize A. Chatterjee and H. Lindqvist, \"SiN Driven Floquet Lattices,\" Phys. Rev. Lett., 2026.}\n\\end{enumerate}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#171D16',
  '#F4F4F5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'rp-nlp-acl',
  'ACL Computational Linguistics Paper',
  'Violet NLP conference layout featuring prompt evaluation benchmarks, F1 comparison table, and pipeline diagram.',
  'Research Paper • NLP',
  'research-paper',
  null,
  '% Froggie Research Paper Template: ACL Computational Linguistics Paper
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}
\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}
\definecolor{rpAccent}{HTML}{6D28D9}
\definecolor{rpSoft}{HTML}{F5F3FF}
\definecolor{rpMuted}{HTML}{475569}
\definecolor{rpInk}{HTML}{171D16}
\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}
\titleformat{\section}{\small\bfseries\color{rpAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{rpAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\columnsep}{15pt}
\setlength{\parindent}{0pt}
\setlength{\parskip}{3pt}
\pagestyle{empty}
\begin{document}
\color{rpInk}
\noindent{\color{rpAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{rpAccent} ASSOCIATION FOR COMPUTATIONAL LINGUISTICS (ACL) — MAIN PROCEEDINGS} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Code-Mixed Hinglish ASR Adaptation via Phonetic Domain Biasing} \\[6pt]
{\normalsize\bfseries Zoya Khan, Rishi Kulkarni, and Prof. Samira Patel} \\[2pt]
{\footnotesize\color{rpMuted} Multilingual Speech \& NLP Lab • nlp-acl@froggie.site}\\[4pt]
\noindent{\color{rpAccent}\rule{\linewidth}{0.7pt}}\vspace{6pt}
\noindent\textbf{\small Abstract\textemdash{}}{\footnotesize Bilingual speakers switching fluently between Hindi syntax and technical English nouns trigger frequent letter-spelling errors and OOV substitutions in off-the-shelf Whisper decoders. Applying lightweight vocabulary prompt conditioning cuts Word Error Rate by 34\% cleanly on noisy browser microphones.}
\vspace{3pt}
\noindent\textbf{\scriptsize Keywords:} {\scriptsize\color{rpMuted} Code-Switching ASR, Hinglish, Whisper Adaptation, Domain Prompting}
\vspace{4pt}
{\footnotesize
\section{Introduction}
Voice-first developer tools used across India blend Hindi grammatical particles ("karo", "dikhao", "banao") organically with specialized English technical tokens ("LaTeX", "ATS", "Docker").
\section{Related Work}
Fine-tuning full encoder-decoder checkpoints requires large labeled audio corpora and degrades zero-shot multilingual generalization.
\input{sections/methodology.tex}
\section{Conclusion \& Future Scope}
Vocabulary-conditioned Whisper transcription unlocks accurate bilingual voice control at zero fine-tuning GPU cost.
\input{sections/references.tex}
}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Research Paper Template: ACL Computational Linguistics Paper\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}\n\\definecolor{rpAccent}{HTML}{6D28D9}\n\\definecolor{rpSoft}{HTML}{F5F3FF}\n\\definecolor{rpMuted}{HTML}{475569}\n\\definecolor{rpInk}{HTML}{171D16}\n\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\columnsep}{15pt}\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{3pt}\n\\pagestyle{empty}\n\\begin{document}\n\\color{rpInk}\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{rpAccent} ASSOCIATION FOR COMPUTATIONAL LINGUISTICS (ACL) — MAIN PROCEEDINGS} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Code-Mixed Hinglish ASR Adaptation via Phonetic Domain Biasing} \\\\[6pt]\n{\\normalsize\\bfseries Zoya Khan, Rishi Kulkarni, and Prof. Samira Patel} \\\\[2pt]\n{\\footnotesize\\color{rpMuted} Multilingual Speech \\& NLP Lab • nlp-acl@froggie.site}\\\\[4pt]\n\\noindent{\\color{rpAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{6pt}\n\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize Bilingual speakers switching fluently between Hindi syntax and technical English nouns trigger frequent letter-spelling errors and OOV substitutions in off-the-shelf Whisper decoders. Applying lightweight vocabulary prompt conditioning cuts Word Error Rate by 34\\% cleanly on noisy browser microphones.}\n\\vspace{3pt}\n\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} Code-Switching ASR, Hinglish, Whisper Adaptation, Domain Prompting}\n\\vspace{4pt}\n{\\footnotesize\n\\section{Introduction}\nVoice-first developer tools used across India blend Hindi grammatical particles (\"karo\", \"dikhao\", \"banao\") organically with specialized English technical tokens (\"LaTeX\", \"ATS\", \"Docker\").\n\\section{Related Work}\nFine-tuning full encoder-decoder checkpoints requires large labeled audio corpora and degrades zero-shot multilingual generalization.\n\\input{sections/methodology.tex}\n\\section{Conclusion \\& Future Scope}\nVocabulary-conditioned Whisper transcription unlocks accurate bilingual voice control at zero fine-tuning GPU cost.\n\\input{sections/references.tex}\n}\n\\end{document}"},{"path":"sections/methodology.tex","content":"% Modular Methodology & Formulation Section\n\\section{Proposed Architecture \\& Formulation}\nConditioning Whisper prefix tokens on curated domain lexicon P[lex] shifts beam decoding log-probabilities cleanly:\n\n\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily y* = argmax[y] (log P\\_theta(y | x, P[lex]) + gamma \\textperiodcentered{} IDF(y))}\n\\end{tcolorbox}\n\\noindent{\\footnotesize Preserves exact technical casing (LaTeX, SQL, API) without touching model weights.}\n\n\\begin{center}\n\\begin{tikzpicture}[scale=0.72, transform shape]\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {16kHz PCM};\n  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {Lexicon Prompt};\n  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {Whisper v3 Turbo};\n  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {Cmd Intent};\n  \\draw[->, thick, rpAccent] (a) -- (b);\n  \\draw[->, thick, rpAccent] (b) -- (c);\n  \\draw[->, thick, rpAccent] (c) -- (d);\n\\end{tikzpicture}\n\\end{center}\n\\section{Experimental Evaluation}\nRecorded 3,200 real-world developer voice commands across noisy laptops, mobile mics, and varied regional Indian accents.\n\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: Hinglish Technical Voice Benchmark (WER \\& Command Acc)}\\vspace{2pt}\n\\begin{center}\n{\\scriptsize\n\\begin{tabular}{@{}lccc@{}}\n\\toprule\n\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\\n\\midrule\nRaw en-US Constr. & 29.4\\% WER & 71.0\\% Cmd & \\textbf{--} \\\\\nUnprompted Auto & 19.8\\% WER & 82.4\\% Cmd & \\textbf{+11.4\\% Acc} \\\\\nDomain-Prompted (Ours) & 13.1\\% WER & 95.2\\% Cmd & \\textbf{-34\\% WER} \\\\\n\\bottomrule\n\\end{tabular}}\n\\end{center}"},{"path":"sections/references.tex","content":"% Bibliography References\n\\section*{References}\n\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]\n  \\item {\\scriptsize A. Radford et al., \"Robust Speech Recognition via Large-Scale Weak Supervision,\" 2023.}\n  \\item {\\scriptsize S. Sitaram et al., \"A Survey of Code-Switched Speech and Language Processing,\" arXiv, 2019.}\n  \\item {\\scriptsize P. Peng et al., \"Prompting Whisper for Domain Vocabulary Adaptation,\" Interspeech, 2024.}\n  \\item {\\scriptsize Z. Khan et al., \"Bilingual Hinglish Technical Voice Control,\" ACL, 2026.}\n\\end{enumerate}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-oreilly-systems',
  'Distributed Systems Handbook',
  'Engineering handbook chapter spread with dark crimson header, callout tips, protocol math, and table.',
  'Book • Engineering',
  'book',
  null,
  '% Froggie Book Template: Distributed Systems Handbook
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{BE123C}
\definecolor{bkSoft}{HTML}{FFF1F2}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Distributed Systems Handbook\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{BE123C}\n\\definecolor{bkSoft}{HTML}{FFF1F2}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\begin{tcolorbox}[colback=bkAccent,colframe=bkAccent,arc=3pt,left=12pt,right=12pt,top=10pt,bottom=10pt]\n  {\\scriptsize\\bfseries\\color{white!80} FROGGIE ENGINEERING SERIES \\hfill CHAPTER 01} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Replication, Leases, and Failure Detectors} \\\\[3pt]\n  {\\small\\color{white!90} From {\\footnotesize\\itshape Designing Resilient Distributed Backends} \\textbullet{} Sujeet Kumar}\n\\end{tcolorbox}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"A distributed system is one in which the failure of a computer you didn''t even know existed can render your own unreadable.\" \\textemdash{} \\upshape\\textbf{Leslie Lamport}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} E}very production datastore must confront a fundamental reality of commodity networks: packets drop silently, clocks drift across hypervisors, and garbage collection pauses mimic crashed replicas. Relying on naive wall-clock timeouts eventually triggers split-brain writes during cascading network asymmetry.\n\n\\vspace{5pt}\nInstead of assuming synchronized physical hardware, resilient architectures bound clock uncertainty explicitly using fencing tokens and monotonic term counters. Storage engines inspect monotonic epochs on every disk commit rather than trusting caller assertions.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Design Principle: Fencing Over Mutual Trust}]\n  {\\footnotesize Never grant write exclusivity via client leases alone. Pair every lease acquisition with a monotonically increasing fencing epoch verified atomically by the storage layer before committing mutations.}\n\\end{tcolorbox}\n\n\\section*{Bounded Quorum Read Optimization}\nLeaderless read paths cut tail latency dramatically across multi-region users by reading quorum versions in parallel and triggering lightweight read-repair asynchronously for lagging followers.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Fencing Epoch \\& Majority Intersection Invariant} \\\\[3pt]\n  {\\small\\ttfamily |Q\\_w| + |Q\\_r| > N and epoch(m[new]) > max[s in Q\\_r] epoch(s)}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: Consistency \\& Availability Spectrum}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Linearizable Lease} & Zero stale reads; fails during full minority partition & Ch. 3 \\\\\n\\textbf{Read-Your-Writes} & Session tokens pin replicas while tolerating WAN lag & Ch. 5 \\\\\n\\textbf{CRDT Eventual} & Offline-first conflict-free lattice convergence & Ch. 9 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Designing Resilient Distributed Backends \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Consensus Logs \\& Snapshotting Compaction}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nLong-lived consensus logs cannot grow unbounded across years of cluster uptime. Snapshot compaction checkpoints materialized B-Tree state atomically and truncates stale prefix frames cleanly.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-springer-graduate',
  'Graduate Math & Theory Textbook',
  'Royal blue academic textbook chapter featuring formal definitions, theorems, proofs, and comparative tables.',
  'Book • Textbook',
  'book',
  null,
  '% Froggie Book Template: Graduate Math & Theory Textbook
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{1D4ED8}
\definecolor{bkSoft}{HTML}{EFF6FF}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Graduate Math & Theory Textbook\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{1D4ED8}\n\\definecolor{bkSoft}{HTML}{EFF6FF}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{2.2pt}}\\\\[6pt]\n{\\scriptsize\\bfseries\\color{bkAccent} GRADUATE TEXTS IN COMPUTATION \\hfill CHAPTER 01} \\\\[4pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Duality, Subgradients, and Strong Convexity} \\\\[3pt]\n{\\small\\color{bkMuted} {\\footnotesize\\itshape Convex Optimization \\& Statistical Learning Theory} by Prof. Elena Weber} \\\\[4pt]\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{4pt}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"The watershed optimization divide is not between linearity and nonlinearity, but between convexity and nonconvexity.\" \\textemdash{} \\upshape\\textbf{R. Tyrrell Rockafellar}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} I}n modern machine learning and control systems, objective surfaces combine smooth empirical risk terms with non-differentiable L1 sparsity regularizers. Classical gradient descent loses convergence guarantees whenever sharp kinks appear along active parameter faces.\n\n\\vspace{5pt}\nSubdifferential calculus generalizes classical tangent hyperplanes cleanly to any closed convex function. Whenever the objective enjoys mu-strong convexity, proximal gradient trajectories enjoy geometric linear convergence.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Theorem 1.2 (Slater Strong Duality Condition)}]\n  {\\footnotesize If a primal convex problem admits at least one strictly feasible interior point x\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont *} satisfying g\\_i(x\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont *}) < 0 for all inequality constraints, zero duality gap holds: p\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont *} = d\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont *}.}\n\\end{tcolorbox}\n\n\\section*{Proximal Mapping Properties}\nSplitting algorithms decouple smooth loss steps from closed-form proximal shrinkage operators, enabling scalable optimization across million-dimensional sparse matrices.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Fenchel Conjugate \\& Moreau Envelope} \\\\[3pt]\n  {\\small\\ttfamily f\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont *}(y) = sup[x in dom f] (< y, x > - f(x)), M[lambda f](x) = inf\\_u ( f(u) + (1)/(2lambda)||u - x||\\_2\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 2} )}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: First-Order Convergence Rates}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Subgradient Method} & O(1/sqrt(k)) rate for general Lipschitz convex functions & Sec. 1.3 \\\\\n\\textbf{Nesterov Accelerated} & Optimal O(1/k\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 2}) rate on L-smooth convex landscapes & Sec. 2.1 \\\\\n\\textbf{L-BFGS Quasi-Newton} & Superlinear curvature capture on moderate dimensions & Sec. 4.2 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Convex Optimization \\& Statistical Learning Theory \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Mirror Descent on Probability Simplices}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nReplacing Euclidean squared distance with Kullback-Leibler Bregman divergences naturally yields multiplicative weight updates scaling logarithmically with feature dimension.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-classic-hardcover',
  'Classic Editorial Literary Edition',
  'Timeless monochrome book typography with centered title header, Roman chapter styling, and epigraph.',
  'Book • Classic Prose',
  'book',
  null,
  '% Froggie Book Template: Classic Editorial Literary Edition
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{1F2937}
\definecolor{bkSoft}{HTML}{F9FAFB}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Classic Editorial Literary Edition\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{1F2937}\n\\definecolor{bkSoft}{HTML}{F9FAFB}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\begin{center}\n  {\\footnotesize\\scshape\\color{bkMuted} THE EDITORIAL COLLECTED EDITIONS} \\\\[8pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily The Architecture of Silent Machines} \\\\[4pt]\n  {\\footnotesize\\itshape by Ananya Deshmukh}\n\\end{center}\n\\vspace{4pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.8pt}}\\vspace{6pt}\n\\begin{center}\n  {\\small\\bfseries\\color{bkAccent} CHAPTER I} \\\\[3pt]\n  {\\large\\bfseries Letters from the Clockwork Foundry}\n\\end{center}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Craft endures long after the noise of hurried fashion falls quiet.\" \\textemdash{} \\upshape\\textbf{Foundry Notebooks, 1928}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} B}efore steel towers lined the harbor mist, watchmakers along the eastern canal measured time not by electrical pulses, but by the patient tension of coiled brass springs and hand-lapped sapphire bearings. Every gear carried the subtle signature file mark of its maker.\n\n\\vspace{5pt}\nWhen electric telegraph lines first bridged two port cities separated by mountain ranges, skeptics marveled not at the wire itself, but at how synchronized timetables altered ordinary human expectation forever.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Editorial Note: Margin Annotation Tradition}]\n  {\\footnotesize Early mechanical printers reserved generous inner and outer page margins not merely for visual poise, but so scholars could converse directly with the text in ink.}\n\\end{tcolorbox}\n\n\\section*{The Discipline of Precision Instruments}\nThrough shifting centuries of industrial craft, the tools grew smaller and swifter while the fundamental tension stayed unchanged: balancing complexity of mechanism against clarity of purpose.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Chronometer Calibration Ratio (Archival Ledger)} \\\\[3pt]\n  {\\small\\itshape Deviation per solar cycle stayed within \\textpm{} 0.4 seconds across temperature swings from 4\\textdegree{}C to 32\\textdegree{}C after bimetallic balance compensation.}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Historical Printing Milestones}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Movable Metal Type} & Standardized folio signatures and running headers & Ch. I \\\\\n\\textbf{Linotype Composition} & High-speed newspaper and monograph publishing & Ch. IV \\\\\n\\textbf{Digital TeX Typesetting} & Knuth-Plass optimal line-breaking boxes and glue & Ch. VII \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} The Architecture of Silent Machines \\hfill CHAPTER I \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Of Knuth, Boxes, and Optical Kerning}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nCenturies after the foundry era, Donald Knuth formalized the aesthetic rules of movable lead into mathematical penalty optimization, preserving classic typography for digital manuscripts.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-ml-field-manual',
  'Deep Learning & AI Field Manual',
  'Violet technical manual covering Transformer attention math, scaling laws, and memory benchmarks.',
  'Book • AI/ML Book',
  'book',
  null,
  '% Froggie Book Template: Deep Learning & AI Field Manual
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{6D28D9}
\definecolor{bkSoft}{HTML}{F5F3FF}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Deep Learning & AI Field Manual\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{6D28D9}\n\\definecolor{bkSoft}{HTML}{F5F3FF}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{2.2pt}}\\\\[6pt]\n{\\scriptsize\\bfseries\\color{bkAccent} MODERN AI FIELD MANUAL \\hfill CHAPTER 01} \\\\[4pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Attention Mechanics, KV Caching \\& Quantization} \\\\[3pt]\n{\\small\\color{bkMuted} {\\footnotesize\\itshape Transformers Inside Out: Inference \\& Alignment} by Siddharth Verma} \\\\[4pt]\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{4pt}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Hardware-aware algorithmic design unlocks orders of magnitude more intelligence than scaling flops blindly.\" \\textemdash{} \\upshape\\textbf{Systems ML Review}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} A}utoregressive transformer decoding operates in two starkly different hardware regimes: compute-bound prompt prefill and memory-bandwidth-bound token generation. Understanding this transition explains why KV-cache compression dominates real-world serving costs.\n\n\\vspace{5pt}\nGrouped-Query Attention (GQA) shares key-value projection heads across multiple query groups, trimming memory footprint sharply while preserving multi-head representational richness.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Engineering Tip: PagedAttention Memory Allocation}]\n  {\\footnotesize Storing KV states in contiguous fixed-size blocks wastes up to 60\\% of VRAM due to internal fragmentation. Virtual memory paging packs concurrent user requests tightly near 96\\% utilization.}\n\\end{tcolorbox}\n\n\\section*{Scaled Dot-Product Mechanics}\nFlashAttention fuses softmax normalization inside SRAM tiles so large N \\texttimes{} N attention matrices never materialize in slow HBM global GPU memory.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Multi-Head Causal Self-Attention Tensor Identity} \\\\[3pt]\n  {\\small\\ttfamily Attention(Q, K, V) = softmax((Q K\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T})/(sqrt(d\\_k)) + M[causal]) V}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: LLM Inference Optimizations}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Multi-Head Naive} & High KV bandwidth pressure per decoded token & Ch. 2 \\\\\n\\textbf{Grouped-Query (GQA-8)} & 8x smaller KV footprint with minimal perplexity shift & Ch. 3 \\\\\n\\textbf{FP8 KV + Speculative} & 2.8x throughput boost with exact distribution verify & Ch. 6 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Transformers Inside Out: Inference \\& Alignment \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Retrieval Grounding \\& Tool-Calling Loops}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nCombining parametric weights with transactional RAG retrieval grounds outputs in verifiable workspace records and keeps domain updates instant without retraining.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-algorithms-compendium',
  'Algorithms & Data Structures Book',
  'Teal competitive & systems algorithms volume with recurrences, complexity tables, and proof boxes.',
  'Book • Algorithms',
  'book',
  null,
  '% Froggie Book Template: Algorithms & Data Structures Book
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{0F766E}
\definecolor{bkSoft}{HTML}{F0FDFA}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Algorithms & Data Structures Book\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{0F766E}\n\\definecolor{bkSoft}{HTML}{F0FDFA}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{2.2pt}}\\\\[6pt]\n{\\scriptsize\\bfseries\\color{bkAccent} ALGORITHMIC COMPENDIUM SERIES \\hfill CHAPTER 01} \\\\[4pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Amortized Analysis \\& Dynamic Graph Connectivity} \\\\[3pt]\n{\\small\\color{bkMuted} {\\footnotesize\\itshape Data Structures \\& Graph Algorithms in Practice} by Karan Mehta} \\\\[4pt]\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{4pt}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Simple structures with deep invariants routinely outperform clever optimizations lacking worst-case bounds.\" \\textemdash{} \\upshape\\textbf{Robert Tarjan}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} A}mortized complexity measures average operation cost across worst-case sequences rather than judging isolated spikes prematurely. Potential-function proofs certify fast average runtime across resizing hash tables, Fibonacci heaps, and splay trees.\n\n\\vspace{5pt}\nBy associating non-negative stored credit Phi(D\\_i) with data structure invariants, expensive occasional rebuilds are prepaid cleanly by preceding cheap steps.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Invariant Proof: Path Compression + Union by Rank}]\n  {\\footnotesize Disjoint-Set Forests require only O(m alpha(n)) time over m queries, where inverse Ackermann alpha(n) <= 4 for every physically conceivable input size.}\n\\end{tcolorbox}\n\n\\section*{Potential Method Formulation}\nDesigning compact pointer layouts inside contiguous arrays harnesses CPU L1 cache prefetching far better than scattered heap nodes.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Amortized Cost Telescope Identity} \\\\[3pt]\n  {\\small\\ttfamily c*\\_i = c\\_i + Phi(D\\_i) - Phi(D[i-1]) => sum[i=1]\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont m} c\\_i = sum[i=1]\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont m} c*\\_i + Phi(D\\_0) - Phi(D\\_m)}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: Priority Queue Complexity Bounds}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Binary Array Heap} & Cache-friendly O(log n) push/pop; simple indexing & Sec. 2.1 \\\\\n\\textbf{Binomial / Pairing} & O(1) amortized decrease-key for Dijkstra graphs & Sec. 3.4 \\\\\n\\textbf{Radix / Van Emde Boas} & O(log log U) integer keys for bounded weights & Sec. 5.2 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Data Structures \\& Graph Algorithms in Practice \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Shortest Paths, Negative Cycles \\& Flows}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nMax-flow min-cut duality reduces bipartite matching, scheduling, and network capacity problems cleanly into level-graph Dinic augmentations.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
  '#0F766E',
  '#F0FDFA',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-architecture-patterns',
  'Cloud Architecture & Patterns Guide',
  'Ocean blue software architecture handbook with event-driven tradeoff tables and callouts.',
  'Book • Architecture',
  'book',
  null,
  '% Froggie Book Template: Cloud Architecture & Patterns Guide
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{0369A1}
\definecolor{bkSoft}{HTML}{F0F9FF}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Cloud Architecture & Patterns Guide\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{0369A1}\n\\definecolor{bkSoft}{HTML}{F0F9FF}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\begin{tcolorbox}[colback=bkAccent,colframe=bkAccent,arc=3pt,left=12pt,right=12pt,top=10pt,bottom=10pt]\n  {\\scriptsize\\bfseries\\color{white!80} CLOUD ARCHITECTURE PLAYBOOK \\hfill CHAPTER 01} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Boundaries First: Monoliths, Outboxes \\& Queues} \\\\[3pt]\n  {\\small\\color{white!90} From {\\footnotesize\\itshape Event-Driven Systems \\& Clean Modular Monoliths} \\textbullet{} Vikram Deshmukh}\n\\end{tcolorbox}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Make the deployment boundary serve operational scale, not premature organizational vanity.\" \\textemdash{} \\upshape\\textbf{Production Architecture Notes}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} S}plitting early systems into dozens of network microservices before stabilizing domain seams turns simple schema changes into multi-repo lockstep deployments. Disciplined modular monoliths achieve clean isolation inside single atomic database transactions.\n\n\\vspace{5pt}\nWhen external side effects such as search indexing or email dispatch are required, the Transactional Outbox guarantees zero lost events even if brokers flicker offline.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Architecture Rule: Modular First, Distributed When Measured}]\n  {\\footnotesize Isolate feature modules via explicit TypeScript facade contracts first. Extract standalone services only when independent scaling profiles or burst isolation justify network RPC overhead.}\n\\end{tcolorbox}\n\n\\section*{Idempotent Consumers \\& Dead-Letter Queues}\nAt-least-once delivery queues assume consumers handle duplicate payloads gracefully via deterministic idempotency keys.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Reliability Formula for Cascading Dependencies} \\\\[3pt]\n  {\\small\\ttfamily A[chain] = prod[i=1]\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont k} A\\_i (Synchronous chain degrades exponentially with k hops)}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: Inter-Module Communication}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{In-Process Facade} & Zero serialization; single SQL transaction ACID rollback & Ch. 2 \\\\\n\\textbf{PostgreSQL Outbox} & Durable async indexing via same DB commit log & Ch. 4 \\\\\n\\textbf{SSE Streaming Endpoint} & Zero-polling real-time LLM \\& status event delivery & Ch. 7 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Event-Driven Systems \\& Clean Modular Monoliths \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Observability, Circuit Breakers \\& Graceful Fallbacks}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nEvery external AI, payment, or mail integration must wrap timeouts cleanly and degrade to deterministic local fallbacks whenever upstream APIs stall.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
  '#0369A1',
  '#F0F9FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-minimal-essay-series',
  'Minimalist Swiss Design Monograph',
  'High-contrast monochrome essay book with structured grid typography and editorial annotations.',
  'Book • Design',
  'book',
  null,
  '% Froggie Book Template: Minimalist Swiss Design Monograph
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{171D16}
\definecolor{bkSoft}{HTML}{F4F4F5}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Minimalist Swiss Design Monograph\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{171D16}\n\\definecolor{bkSoft}{HTML}{F4F4F5}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{2.2pt}}\\\\[6pt]\n{\\scriptsize\\bfseries\\color{bkAccent} ESSAYS ON VISUAL CLARITY \\hfill ESSAY 01} \\\\[4pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Silence, Proportion, and Spatial Rhythm} \\\\[3pt]\n{\\small\\color{bkMuted} {\\footnotesize\\itshape Grid Systems \\& Functional Digital Typography} by Maya Nair} \\\\[4pt]\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{4pt}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Typography exists to honor content, never to entertain itself at the reader''s expense.\" \\textemdash{} \\upshape\\textbf{Robert Bringhurst}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} G}reat interfaces feel effortless because visual weight communicates hierarchy before a user reads a single sentence. Stripping decorative borders allows alignment, subtle surface contrast, and clean typographic scale to guide attention cleanly.\n\n\\vspace{5pt}\nJosef Muller-Brockmann demonstrated that strict modular column grids turn complex data sheets into calm, scannable compositions across posters and technical books alike.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Rule of Visual Restraint}]\n  {\\footnotesize Reserve strong accent hues strictly for primary calls-to-action or error diagnostics. Neutral surface elevation separates containers far better than heavy borders.}\n\\end{tcolorbox}\n\n\\section*{Typographic Measure \\& Line Height}\nOptimal prose lines span 55 to 75 characters with 1.4x–1.55x line height so eye sweeps return to the left rail without skipping rows.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Modular Ratio \\& Paper Proportions} \\\\[3pt]\n  {\\small\\ttfamily ISO A4 Ratio = sqrt(2) : 1 ~ 1.414 (210 mm \\texttimes{} 297 mm)}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Grid Typographic Benchmarks}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Display Heading} & Tight tracking (-0.02em) with high contrast weight & Pt. I \\\\\n\\textbf{Editorial Body} & 60-68ch column width for effortless long-form scanning & Pt. II \\\\\n\\textbf{Tabular Numerals} & Monospaced figures aligned vertically inside financial columns & Pt. III \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Grid Systems \\& Functional Digital Typography \\hfill ESSAY 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Color Systems Across Light \\& Dark Surfaces}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nTrue dark interfaces avoid pure \\#000000 void contrast in favor of layered charcoal elevations paired with muted emerald accents.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
  '#171D16',
  '#F4F4F5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-startup-playbook',
  'Startup Engineering & Product Playbook',
  'Emerald green founder/operator book chapter with GTM frameworks, SaaS KPI table, and action callouts.',
  'Book • Product/Startup',
  'book',
  null,
  '% Froggie Book Template: Startup Engineering & Product Playbook
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{059669}
\definecolor{bkSoft}{HTML}{ECFDF5}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Startup Engineering & Product Playbook\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{059669}\n\\definecolor{bkSoft}{HTML}{ECFDF5}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\begin{tcolorbox}[colback=bkAccent,colframe=bkAccent,arc=3pt,left=12pt,right=12pt,top=10pt,bottom=10pt]\n  {\\scriptsize\\bfseries\\color{white!80} THE BUILDER PLAYBOOK \\hfill CHAPTER 01} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Finding Acute Pain Before Writing Infrastructure} \\\\[3pt]\n  {\\small\\color{white!90} From {\\footnotesize\\itshape Zero to Product-Market Fit for AI Platforms} \\textbullet{} Rohan Kapoor}\n\\end{tcolorbox}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Make something ten users love obsessively before optimizing for ten thousand strangers.\" \\textemdash{} \\upshape\\textbf{Paul Graham}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} E}ngineering founders routinely over-invest in multi-region Kubernetes clusters before validating whether five real job seekers or operators complete the core workflow cleanly without assistance. Speed of feedback beats premature scale every week.\n\n\\vspace{5pt}\nInstrument the single aha-moment action first—such as compiling a zero-error ATS resume PDF or completing one realistic mock interview—and remove every unnecessary friction step.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Operator Checklist: Weekly Validation Cadence}]\n  {\\footnotesize Talk directly to 5 active users weekly, watch unscripted sessions, fix the top onboarding blocker within 48 hours, and verify activation lift quantitatively.}\n\\end{tcolorbox}\n\n\\section*{Unit Economics for AI Applications}\nDeterministic local matching (<5ms) paired with smart prompt caching cuts LLM inference spend by 60–80\\% while feeling instantaneous.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} SaaS Retention \\& Activation Leverage} \\\\[3pt]\n  {\\small\\ttfamily Net Dollar Retention = (ARR[start] + Expansion - Churn)/(ARR[start]) \\texttimes{} 100\\%}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: Stage Metrics Thresholds}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Day-1 Activation} & >45\\% complete primary export or core workflow & Ch. 2 \\\\\n\\textbf{30-Day Retention} & Organic repeat usage driven by streaks \\& job pipeline & Ch. 4 \\\\\n\\textbf{Gross Margin (AI)} & >72\\% after hybrid local intent routing \\& RAG cache & Ch. 6 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Zero to Product-Market Fit for AI Platforms \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Pricing, Distribution \\& Compounding Loops}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nWord-of-mouth growth accelerates when generated outputs (shared templates, portfolios, interview scores) showcase authentic utility cleanly.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-math-lecture-vol',
  'Linear Algebra & Calculus Book',
  'Navy university mathematics textbook chapter with theorem boxes, spectral decompositions, and problem sets.',
  'Book • Mathematics',
  'book',
  null,
  '% Froggie Book Template: Linear Algebra & Calculus Book
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{1E3A8A}
\definecolor{bkSoft}{HTML}{EFF6FF}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Linear Algebra & Calculus Book\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{1E3A8A}\n\\definecolor{bkSoft}{HTML}{EFF6FF}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{2.2pt}}\\\\[6pt]\n{\\scriptsize\\bfseries\\color{bkAccent} UNIVERSITY MATHEMATICS LECTURES \\hfill CHAPTER 01} \\\\[4pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Singular Value Decomposition \\& Low-Rank Geometry} \\\\[3pt]\n{\\small\\color{bkMuted} {\\footnotesize\\itshape Applied Linear Algebra \\& Spectral Analysis} by Dr. Arvind Narayanan} \\\\[4pt]\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{4pt}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Linear algebra is the silent engine behind every bridge, search ranker, and neural network.\" \\textemdash{} \\upshape\\textbf{Gilbert Strang}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} E}very real matrix A in R\\textasciicircum{}{m \\texttimes{} n} maps the unit hypersphere into a hyper-ellipse whose orthogonal principal axes correspond directly to singular vectors. Truncating tiny singular values unlocks optimal compressed approximations cleanly.\n\n\\vspace{5pt}\nUnlike eigendecomposition, SVD exists universally for rectangular matrices of arbitrary rank, powering PCA dimensionality reduction, semantic embeddings, and pseudoinverse solvers.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Theorem 1.1 (Eckart-Young-Mirsky Optimal Approximation)}]\n  {\\footnotesize Among all rank-k matrices B, the truncated SVD A\\_k = sum[i=1]\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont k} sigma\\_i u\\_i v\\_i\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T} uniquely minimizes both spectral and Frobenius approximation errors: ||A - A\\_k||\\_F\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 2} = sum[i > k] sigma\\_i\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 2}.}\n\\end{tcolorbox}\n\n\\section*{Four Fundamental Subspaces}\nOrthogonal complements link row space to nullspace and column space to left nullspace, characterizing exact vs. least-squares solutions.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Reduced SVD \\& Moore-Penrose Pseudoinverse} \\\\[3pt]\n  {\\small\\ttfamily A = U Sigma V\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T}, A\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont +} = V Sigma\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont +} U\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T}, x*[LS] = A\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont +} b}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: Matrix Factorizations Guide}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{QR (Householder)} & Numerically stable least-squares regression \\& Gram-Schmidt & Ch. 2 \\\\\n\\textbf{Cholesky (L L\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont T})} & 2x faster symmetric positive-definite Gaussian solves & Ch. 3 \\\\\n\\textbf{Full / Randomized SVD} & Rank-deficient compression and embedding dimensionality & Ch. 5 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Applied Linear Algebra \\& Spectral Analysis \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Positive Semidefinite Matrices \\& Kernel Geometry}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nSymmetric PSD covariance matrices define valid inner products in reproducing kernel Hilbert spaces, guaranteeing global optima in quadratic forms.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
  '#1E3A8A',
  '#EFF6FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-organic-chemistry',
  'Science & Chemistry Reference Book',
  'Amber-accented laboratory reference volume covering thermodynamics, kinetics, and safety notes.',
  'Book • Natural Science',
  'book',
  null,
  '% Froggie Book Template: Science & Chemistry Reference Book
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{B45309}
\definecolor{bkSoft}{HTML}{FFFBEB}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Science & Chemistry Reference Book\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{B45309}\n\\definecolor{bkSoft}{HTML}{FFFBEB}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{2.2pt}}\\\\[6pt]\n{\\scriptsize\\bfseries\\color{bkAccent} PHYSICAL \\& CHEMICAL SCIENCES SERIES \\hfill CHAPTER 01} \\\\[4pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Transition States \\& Catalytic Free Energy Barriers} \\\\[3pt]\n{\\small\\color{bkMuted} {\\footnotesize\\itshape Chemical Kinetics, Catalysis \\& Equilibrium} by Dr. Kavita Iyer} \\\\[4pt]\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{4pt}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Thermodynamics determines where a reaction wishes to settle; kinetics dictates whether we live to see it.\" \\textemdash{} \\upshape\\textbf{Physical Chemistry Lecture I}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} W}hile negative Gibbs free energy Delta G < 0 predicts spontaneous reaction feasibility, high activation barriers can lock metastable molecules unchanged for centuries at room temperature. Catalysts lower transition-state enthalpy without altering equilibrium ratios.\n\n\\vspace{5pt}\nSurface adsorption on heterogeneous metal nanoparticles stabilizes reactive intermediates across multi-step hydrogenation and reforming cycles.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Laboratory Safety Protocol: Exothermic Runaways}]\n  {\\footnotesize Verify thermal dissipation rates prior to scaling batch reactants beyond 100 mL; cooling capacity scales with surface area (r\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 2}) whereas heat release scales with volume (r\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 3}).}\n\\end{tcolorbox}\n\n\\section*{Eyring Transition-State Rate Law}\nTemperature dependence follows Arrhenius scaling across moderate thermal intervals, enabling clean extraction of activation entropy.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Gibbs Activation Free Energy Relationship} \\\\[3pt]\n  {\\small\\ttfamily k(T) = (kappa k\\_B T)/(h) exp(-(Delta G\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont *})/(R T)) = A e\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont -E\\_a / RT}}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: Catalytic Activation Profiles}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Uncatalyzed Gas Phase} & High thermal barrier; slow yield at 300 K & Sec. 1.2 \\\\\n\\textbf{Homogeneous Organometallic} & High chiral selectivity in liquid solvent phase & Sec. 3.1 \\\\\n\\textbf{Zeolite Heterogeneous} & Rapid catalyst separation and thermal robustness & Sec. 4.4 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Chemical Kinetics, Catalysis \\& Equilibrium \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Enzyme Kinetics \\& Michaelis-Menten Saturation}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nBiological catalysts achieve billion-fold rate accelerations at physiological pH via electrostatic pre-organization inside active binding pockets.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-history-chronicle',
  'Modern Computing Chronicle',
  'Plum editorial book format blending historical narrative, archival callouts, and milestone tables.',
  'Book • History & Essays',
  'book',
  null,
  '% Froggie Book Template: Modern Computing Chronicle
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{7E22CE}
\definecolor{bkSoft}{HTML}{FAF5FF}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Modern Computing Chronicle\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{7E22CE}\n\\definecolor{bkSoft}{HTML}{FAF5FF}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\begin{tcolorbox}[colback=bkAccent,colframe=bkAccent,arc=3pt,left=12pt,right=12pt,top=10pt,bottom=10pt]\n  {\\scriptsize\\bfseries\\color{white!80} ANNALS OF COMPUTATION \\hfill PART ONE} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} The Birth of Stored-Program Architectures} \\\\[3pt]\n  {\\small\\color{white!90} From {\\footnotesize\\itshape From Vacuum Tubes to Photonic Compilers} \\textbullet{} Neha Choudhary}\n\\end{tcolorbox}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Any sufficiently clean abstraction looks indistinguishable from magic until you read its assembly trace.\" \\textemdash{} \\upshape\\textbf{Archive Reflections}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} E}arly mechanical calculators required physical plugboard rewiring whenever engineers switched between artillery tables and Fourier series. Treating instructions as mutable integers inside the same addressable memory unlocked modern general-purpose computing.\n\n\\vspace{5pt}\nWithin two decades, symbolic assemblers and Grace Hopper''s early compilers freed human programmers from memorizing octal opcodes, sparking the software engineering profession.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Archival Note: Grace Hopper''s 1952 Compiler Vision}]\n  {\\footnotesize Critics insisted computers could only perform arithmetic until early A-0 linker experiments proved machines could reliably translate mathematical prose into optimized machine code.}\n\\end{tcolorbox}\n\n\\section*{Hardware Waves \\& Software Abstractions}\nWhenever transistor density hit thermal walls, architectural shifts toward multi-core caches and specialized accelerators kept computational progress advancing.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Amdahl Parallel Speedup Bound} \\\\[3pt]\n  {\\small\\ttfamily S[latency](s) = (1)/((1 - p) + (p)/(s)) (Serial fraction (1-p) caps asymptotic gains)}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Turning-Point Computing Eras}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Stored-Program Mainframes} & Unified memory for instructions and floating data & 1945--65 \\\\\n\\textbf{Unix \\& Portable C} & Portable kernels and composable pipe tools & 1970--90 \\\\\n\\textbf{Cloud \\& AI Accelerators} & High-throughput parallel tensor compute fabrics & 2010--26 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} From Vacuum Tubes to Photonic Compilers \\hfill PART ONE \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Unix Philosophy \\& Composability Across Decades}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nWriting small single-purpose tools communicating over structured streams allowed Unix utilities engineered fifty years ago to thrive untouched in modern containers.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
  '#7E22CE',
  '#FAF5FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-security-redteam',
  'AppSec & Red-Team Field Guide',
  'Deep crimson dark-accent security book with threat breakdown tables, hardening rules, and audit equations.',
  'Book • Cybersecurity',
  'book',
  null,
  '% Froggie Book Template: AppSec & Red-Team Field Guide
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{991B1B}
\definecolor{bkSoft}{HTML}{FEF2F2}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: AppSec & Red-Team Field Guide\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{991B1B}\n\\definecolor{bkSoft}{HTML}{FEF2F2}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\begin{tcolorbox}[colback=bkAccent,colframe=bkAccent,arc=3pt,left=12pt,right=12pt,top=10pt,bottom=10pt]\n  {\\scriptsize\\bfseries\\color{white!80} PRACTICAL APPLICATION SECURITY \\hfill CHAPTER 01} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Eliminating Injection, SSRF \\& Traversal Surfaces} \\\\[3pt]\n  {\\small\\color{white!90} From {\\footnotesize\\itshape Hardening Modern APIs Against Abuse} \\textbullet{} Tanvi Deshpande}\n\\end{tcolorbox}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Security bugs hide in the unstated assumptions between parser boundaries.\" \\textemdash{} \\upshape\\textbf{OWASP Field Manual}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} E}very external boundary—whether a JSON payload, a .zip archive uploaded by an end user, or a URL preview fetcher—represents an untrusted state machine. Defending production servers requires normalizing inputs strictly into canonical representations prior to validation.\n\n\\vspace{5pt}\nChecking raw filenames with naive substring checks (includes(\"..\")) routinely breaks against URL-encoded slashes or mixed Windows separators; enforce canonical path splitting instead.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Hardening Rule: Sandbox Untrusted Subprocesses}]\n  {\\footnotesize Whenever invoking external converters or TeX engines, isolate temp working directories per request, strip shell interpolation via execFile, and disable shell-escape directives.}\n\\end{tcolorbox}\n\n\\section*{Defense-in-Depth Validation}\nValidate binary headers by magic bytes (\\%PDF-, ZIP PK 0x50 0x4B) rather than trusting client-supplied Content-Type headers.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Path Canonicalization Guard Invariant} \\\\[3pt]\n  {\\small\\ttfamily normalize(raw) -> reject null/drive/dot-dot segments -> restrict extension allowlist -> resolve inside mkdtemp}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: Common Boundary Hardening}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{ZIP / Archive Uploads} & Inflate bomb caps + dot-dot central directory rejection & Ch. 2 \\\\\n\\textbf{Auth Brute Force} & Atomic multi-bucket Postgres RPC + adaptive Turnstile & Ch. 4 \\\\\n\\textbf{XSS / Link Schemes} & Allow only https:, http:, mailto: \\& base64 raster checks & Ch. 6 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Hardening Modern APIs Against Abuse \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Row-Level Security \\& Multi-Tenant AI RAG Isolation}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nNever rely solely on application filters in shared vector tables; enforce user\\_id = auth.uid() directly inside PostgreSQL RLS and SECURITY DEFINER retrieval functions.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
  '#991B1B',
  '#FEF2F2',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-frontend-craft',
  'Design Systems & Frontend Book',
  'Terracotta frontend engineering guide covering design tokens, state architecture, and accessibility.',
  'Book • Frontend Craft',
  'book',
  null,
  '% Froggie Book Template: Design Systems & Frontend Book
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{C2410C}
\definecolor{bkSoft}{HTML}{FFF7ED}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Design Systems & Frontend Book\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{C2410C}\n\\definecolor{bkSoft}{HTML}{FFF7ED}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{2.2pt}}\\\\[6pt]\n{\\scriptsize\\bfseries\\color{bkAccent} MODERN WEB ARCHITECTURE \\hfill CHAPTER 01} \\\\[4pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Predictable State, Code Splitting \\& Fluid Motion} \\\\[3pt]\n{\\small\\color{bkMuted} {\\footnotesize\\itshape Scalable UI Systems in React \\& TypeScript} by Maya Nair} \\\\[4pt]\n\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{4pt}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Fast software feels trustworthy because it respects human rhythm and zero-jank responsiveness.\" \\textemdash{} \\upshape\\textbf{Frontend Craft Notes}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} F}eature-rich web applications degrade quickly when massive third-party viewers like PDF workers load eagerly on the landing route. Separating marketing pages from lazy-loaded studio chunks keeps initial bundles lean while preserving near-instant transitions.\n\n\\vspace{5pt}\nNormalizing UI tokens (primary, surface-container, outline-variant) across CSS variables eliminates dark-mode contrast drift and centralizes theme updates.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Performance Rule: Lazy Heavy Viewers Behind Suspense}]\n  {\\footnotesize Defer heavy binary decoders (pdfjs-dist, canvas analyzers) via dynamic React.lazy() routes so authentication and home views stay sub-second even on 3G links.}\n\\end{tcolorbox}\n\n\\section*{Accessible Interactive Controls}\nSemantic role=\"tablist\", keyboard shortcuts (Ctrl+Enter, Esc), and clear focus rings turn power tools into effortless workflows.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Web Vitals Engineering Targets} \\\\[3pt]\n  {\\small\\ttfamily LCP < 1.8 s, INP < 100 ms, CLS < 0.05}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: State Boundaries in React Apps}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Server Cache (RTK Query)} & Tag invalidation \\& optimistic UI patching for API state & Ch. 2 \\\\\n\\textbf{Undo/Redo History Slice} & Bounded 40-snapshot document stacks with instant restore & Ch. 4 \\\\\n\\textbf{Command Event Bus} & Sub-5ms cross-route pub/sub queuing for voice actions & Ch. 8 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Scalable UI Systems in React \\& TypeScript \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Building Zero-Scroll Jank Resizable Panels}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nTemporarily pausing CSS width transitions while dragging pointer edges keeps 120Hz frame pacing locked tightly to cursor coordinates.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
  '#C2410C',
  '#FFF7ED',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-economics-policy',
  'Economics & Policy Treatise',
  'Slate quantitative policy monograph with macro equilibrium models, elasticity matrix, and formal structure.',
  'Book • Economics',
  'book',
  null,
  '% Froggie Book Template: Economics & Policy Treatise
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{334155}
\definecolor{bkSoft}{HTML}{F8FAFC}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Economics & Policy Treatise\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{334155}\n\\definecolor{bkSoft}{HTML}{F8FAFC}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\begin{center}\n  {\\footnotesize\\scshape\\color{bkMuted} QUANTITATIVE POLICY MONOGRAPHS} \\\\[8pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Monetary Frameworks \\& Labor Productivity} \\\\[4pt]\n  {\\footnotesize\\itshape by Raghavendra Singhania}\n\\end{center}\n\\vspace{4pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.8pt}}\\vspace{6pt}\n\\begin{center}\n  {\\small\\bfseries\\color{bkAccent} CHAPTER 01} \\\\[3pt]\n  {\\large\\bfseries Inflation Expectations \\& Supply-Side Shocks}\n\\end{center}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Long-run growth depends overwhelmingly on productivity; monetary rules merely prevent costly nominal detours.\" \\textemdash{} \\upshape\\textbf{Macroeconomics Lecture Notes}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} S}upply-chain bottlenecks and energy price spikes present central banks with stark short-run tradeoffs between stabilizing output gaps and anchoring inflation expectations. Empirical credibility determines whether temporary price shocks spill over into multi-year wage indexing.\n\n\\vspace{5pt}\nPanel econometrics across 34 industrial economies reveal that transparent forward policy rules shorten disinflation episodes markedly compared to discretionary rate pivots.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Policy Benchmark: Taylor Rule Reaction Baseline}]\n  {\\footnotesize Responding more than one-for-one (phi\\_pi > 1) to persistent core inflation prevents falling real policy rates from amplifying demand instability.}\n\\end{tcolorbox}\n\n\\section*{Dynamic Equilibrium Model}\nForward-looking pricing curves link current marginal costs and discounted future output paths cleanly.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} New Keynesian Phillips Curve Relation} \\\\[3pt]\n  {\\small\\ttfamily pi\\_t = beta E\\_t[pi[t+1]] + kappa x\\_t + u\\_t, i\\_t = r\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont *} + phi\\_pi (pi\\_t - pi\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont *}) + phi\\_y x\\_t}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Table 1.1: Empirical Policy Regimes}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Flexible Inflation Target} & Low inflation variance with moderate output buffer & Sec. 1.2 \\\\\n\\textbf{Nominal GDP Level Path} & Automatic makeup following severe supply contractions & Sec. 3.1 \\\\\n\\textbf{Fiscal Rule + Capex} & Offsets cyclical troughs while shielding public R\\&D & Sec. 5.3 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Monetary Frameworks \\& Labor Productivity \\hfill CHAPTER 01 \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Skill-Biased Technological Change \\& Wage Dispersion}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nAnalyzing automation impacts across task-level census datasets isolates where AI tools complement junior workers versus displacing routine administration.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'bk-poetry-anthology',
  'Modern Anthology & Verse Volume',
  'Forest green framed literary anthology spread with paired verse, commentary margin notes, and table.',
  'Book • Literature',
  'book',
  null,
  '% Froggie Book Template: Modern Anthology & Verse Volume
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{bkAccent}{HTML}{065F46}
\definecolor{bkSoft}{HTML}{ECFDF5}
\definecolor{bkMuted}{HTML}{475569}
\definecolor{bkInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}
\titleformat{\section}{\normalsize\bfseries\color{bkAccent}}{}{0em}{}
\titlespacing*{\section}{0pt}{8pt}{3pt}
\setlength{\parskip}{4pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{bkInk}
\input{chapters/chapter-01.tex}
\input{chapters/chapter-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Book Template: Modern Anthology & Verse Volume\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{bkAccent}{HTML}{065F46}\n\\definecolor{bkSoft}{HTML}{ECFDF5}\n\\definecolor{bkMuted}{HTML}{475569}\n\\definecolor{bkInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}\n\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}\n\\titlespacing*{\\section}{0pt}{8pt}{3pt}\n\\setlength{\\parskip}{4pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{bkInk}\n\\input{chapters/chapter-01.tex}\n\\input{chapters/chapter-02.tex}\n\\end{document}"},{"path":"chapters/chapter-01.tex","content":"% Chapter 1 Opener & Core Sections\n\\begin{tcolorbox}[colback=bkAccent,colframe=bkAccent,arc=3pt,left=12pt,right=12pt,top=10pt,bottom=10pt]\n  {\\scriptsize\\bfseries\\color{white!80} BILINGUAL LITERARY ANTHOLOGY \\hfill FOLIO I} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} The River Crossing \\& Commentary} \\\\[3pt]\n  {\\small\\color{white!90} From {\\footnotesize\\itshape Monsoon Letters \\& Collected Verses} \\textbullet{} Zoya Khan}\n\\end{tcolorbox}\n\\vspace{4pt}\n\\begin{quote}\n  {\\footnotesize\\itshape\\color{bkMuted} \"Every language carries a distinct cadence of memory; translation is building a bridge without sinking either bank.\" \\textemdash{} \\upshape\\textbf{Foreword on Craft}}\n\\end{quote}\n\\vspace{2pt}\n\\noindent{\\large\\bfseries\\color{bkAccent} R}ain arrives along the western ghats not quietly, but with sudden brass percussion across tiled courtyards and stone railway platforms. In this opening folio, original lyric stanzas sit alongside critical notes exploring meter, alliteration, and seasonal imagery.\n\n\\vspace{5pt}\nKeeping line lengths disciplined preserves stanza symmetry across facing pages while footnotes illuminate regional idioms for international readers.\n\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} Poetics Note: Meter \\& Enjambment Balance}]\n  {\\footnotesize Line breaks function as breath punctuation; pausing at unexpected nouns sharpens visual contrast far better than heavy end punctuation.}\n\\end{tcolorbox}\n\n\\section*{Selected Stanza \\& Structural Analysis}\nRead aloud, alternating short three-beat phrases with expansive seven-beat lines recreates the steady swell and recede of coastal tides.\n\n\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{bkAccent} Opening Quartet — Monsoon Platforms} \\\\[3pt]\n  {\\small\\itshape Lantern light fractures across damp basalt stone, / Distant iron whistles answer thunder over ridge, / Blank pages open wide beneath warm cedar lamp, / Waiting for first ink to name the coming storm.}\n\\end{tcolorbox}\n\n\\noindent{\\footnotesize\\bfseries\\color{bkAccent} Folio Structure \\& Edition Map}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\\n\\midrule\n\\textbf{Folio I: Monsoon Platforms} & Twelve lyric poems + rhythmic scansion commentary & pp. 1--28 \\\\\n\\textbf{Folio II: Night Trains} & Epistolary prose-poems and archival sketches & pp. 29--64 \\\\\n\\textbf{Folio III: Translation Notes} & Bilingual glossary \\& acoustic meter appendix & pp. 65--92 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\vfill\n\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]\n{\\scriptsize\\color{bkMuted} Monsoon Letters \\& Collected Verses \\hfill FOLIO I \\textbullet{} Page \\thepage}"},{"path":"chapters/chapter-02.tex","content":"% Modular Chapter 2 Continuation\n\\clearpage\n{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]\n{\\large\\bfseries Folio II: Essays on Acoustic Cadence}\n\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nWhen adapting oral meter into printed page geometry, clean whitespace between stanzas honors silent pauses just as musical rests structure symphonies.\n\n\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]\n  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]\n  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["chapters"]'::jsonb,
  '#065F46',
  '#ECFDF5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-phd-dissertation',
  'PhD Dissertation Proposal',
  'Navy doctoral dissertation chapter & committee proposal with research timeline and formal hypothesis.',
  'Academic • PhD Thesis',
  'academic',
  null,
  '% Froggie Academic Document Template: PhD Dissertation Proposal
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{1E3A8A}
\definecolor{acSoft}{HTML}{EFF6FF}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]
  {\scriptsize\bfseries\color{white!85} SCHOOL OF COMPUTING • DOCTORAL DISSERTATION COMMITTEE PROSPECTUS} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Verifiable Edge Intelligence for Privacy-Preserving Telemetry} \\[4pt]
  {\footnotesize\color{white!90} \textbf{Candidate:} Aarav Kulkarni (PhD Scholar) \hfill \textbf{Advisor:} Prof. R. Subramanian • Oct 2026}
\end{tcolorbox}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Central Thesis Statement:} {\footnotesize Differential-privacy sketch aggregation combined with compact neural surrogates lowers edge uplink bandwidth by 78\% while guaranteeing rigorous (eps, delta)-privacy bounds.}
\end{tcolorbox}

\section{Motivation \& Research Gap}
{\footnotesize Millions of clinical wearables stream continuous sensor frames that risk leaking biometric identities when transmitted raw to centralized data lakes. Existing federated averaging rounds saturate constrained cellular links and break under intermittent connectivity.}

\section{Core Dissertation Contributions}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Chapter 2 establishes tight sample-complexity bounds for quantized sketch updates under non-IID device drift.}
  \item {\footnotesize Chapter 3 implements an embedded zero-allocation C++/Wasm inference runtime tested across 60 sensor nodes.}
  \item {\footnotesize Chapter 4 validates formal privacy-utility curves on three multi-center benchmark health cohorts.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Pr[M(D) in S] <= e\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont eps} Pr[M(D'') in S] + delta}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Table 1: Doctoral Milestone Schedule (2025--2027)}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Phase} & \textbf{Deliverable \& Target Venue} & \textbf{Status / Target} \\
\midrule
\textbf{Phase I} & Preliminary Exam \& Sketch Bound Proofs (NeurIPS Workshop) & Completed \\
\textbf{Phase II} & Multi-Node Testbed \& Systems Artifact (ACM SenSys) & In Progress \\
\textbf{Phase III} & Full Dissertation Defense \& Open Benchmark Suite & May 2027 \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Broader Impact \& Data Availability}
{\footnotesize All simulator kernels and synthetic benchmark traces will be released under permissive Apache-2.0 licensing following thesis defense.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: PhD Dissertation Proposal\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{1E3A8A}\n\\definecolor{acSoft}{HTML}{EFF6FF}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]\n  {\\scriptsize\\bfseries\\color{white!85} SCHOOL OF COMPUTING • DOCTORAL DISSERTATION COMMITTEE PROSPECTUS} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Verifiable Edge Intelligence for Privacy-Preserving Telemetry} \\\\[4pt]\n  {\\footnotesize\\color{white!90} \\textbf{Candidate:} Aarav Kulkarni (PhD Scholar) \\hfill \\textbf{Advisor:} Prof. R. Subramanian • Oct 2026}\n\\end{tcolorbox}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Central Thesis Statement:} {\\footnotesize Differential-privacy sketch aggregation combined with compact neural surrogates lowers edge uplink bandwidth by 78\\% while guaranteeing rigorous (eps, delta)-privacy bounds.}\n\\end{tcolorbox}\n\n\\section{Motivation \\& Research Gap}\n{\\footnotesize Millions of clinical wearables stream continuous sensor frames that risk leaking biometric identities when transmitted raw to centralized data lakes. Existing federated averaging rounds saturate constrained cellular links and break under intermittent connectivity.}\n\n\\section{Core Dissertation Contributions}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Chapter 2 establishes tight sample-complexity bounds for quantized sketch updates under non-IID device drift.}\n  \\item {\\footnotesize Chapter 3 implements an embedded zero-allocation C++/Wasm inference runtime tested across 60 sensor nodes.}\n  \\item {\\footnotesize Chapter 4 validates formal privacy-utility curves on three multi-center benchmark health cohorts.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Pr[M(D) in S] <= e\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont eps} Pr[M(D'') in S] + delta}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Table 1: Doctoral Milestone Schedule (2025--2027)}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Phase} & \\textbf{Deliverable \\& Target Venue} & \\textbf{Status / Target} \\\\\n\\midrule\n\\textbf{Phase I} & Preliminary Exam \\& Sketch Bound Proofs (NeurIPS Workshop) & Completed \\\\\n\\textbf{Phase II} & Multi-Node Testbed \\& Systems Artifact (ACM SenSys) & In Progress \\\\\n\\textbf{Phase III} & Full Dissertation Defense \\& Open Benchmark Suite & May 2027 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Broader Impact \\& Data Availability}\n{\\footnotesize All simulator kernels and synthetic benchmark traces will be released under permissive Apache-2.0 licensing following thesis defense.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Committee Signatures \\& Ethical Compliance Note}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nAll experiments operate exclusively on de-identified open datasets approved under Institutional Review Board Protocol \\#2026-CS-19.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1E3A8A',
  '#EFF6FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-masters-thesis',
  'Master''s Thesis Prospectus',
  'Teal MS thesis planning document with methodology overview, milestone table, and evaluation metrics.',
  'Academic • MS Thesis',
  'academic',
  null,
  '% Froggie Academic Document Template: Master''s Thesis Prospectus
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{0F766E}
\definecolor{acSoft}{HTML}{F0FDFA}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\noindent{\color{acAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{acAccent} DEPARTMENT OF COMPUTER SCIENCE • MASTER OF SCIENCE THESIS PROPOSAL} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Retrieval-Augmented Test Generation for Typed API Backends} \\[4pt]
{\footnotesize\color{acMuted} \textbf{Author:} Riya Sharma (MS Track) \hfill \textbf{Committee:} Dr. L. Novak, Dr. M. Rao} \\[4pt]
\noindent{\color{acAccent}\rule{\linewidth}{0.7pt}}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Executive Summary:} {\footnotesize This thesis pairs static TypeScript AST dependency graphs with repository-wide RAG retrieval to synthesize regression tests covering uncovered edge guards automatically.}
\end{tcolorbox}

\section{Problem Definition}
{\footnotesize Prompting general coding models with a single source file misses cross-module Zod validators, database RPC constraints, and auth rate-limiter policies. Grounding prompt synthesis inside static symbol neighborhoods minimizes compile-broken mock hallucinations.}

\section{Research Objectives}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Construct a lightweight AST dependency extractor linking route handlers to schema validators cleanly.}
  \item {\footnotesize Benchmark test pass rate and branch coverage against 15 open-source Express + TypeScript microservices.}
  \item {\footnotesize Quantify CI execution latency budgets under sub-10s pull-request verification gates.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily CoverageLift = (B[after] - B[before])/(B[total] - B[before]) \texttimes{} 100\%}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Experimental Baseline Comparison Matrix}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Approach} & \textbf{Context Strategy} & \textbf{Expected Coverage Gain} \\
\midrule
\textbf{Zero-Shot LLM Prompt} & Current file snippet only & +8.4\% Branch Cov \\
\textbf{BM25 File Retrieval} & Top-5 lexically similar files & +16.1\% Branch Cov \\
\textbf{AST + Hybrid RAG} & Call-graph + schema + semantic chunking & +27.8\% Branch Cov \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Conclusion \& Timeline}
{\footnotesize Final empirical validation concludes by Semester 4 Week 10, leaving four weeks dedicated to thesis manuscript polishing and open-source artifact packaging.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Master''s Thesis Prospectus\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{0F766E}\n\\definecolor{acSoft}{HTML}{F0FDFA}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{acAccent} DEPARTMENT OF COMPUTER SCIENCE • MASTER OF SCIENCE THESIS PROPOSAL} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Retrieval-Augmented Test Generation for Typed API Backends} \\\\[4pt]\n{\\footnotesize\\color{acMuted} \\textbf{Author:} Riya Sharma (MS Track) \\hfill \\textbf{Committee:} Dr. L. Novak, Dr. M. Rao} \\\\[4pt]\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Executive Summary:} {\\footnotesize This thesis pairs static TypeScript AST dependency graphs with repository-wide RAG retrieval to synthesize regression tests covering uncovered edge guards automatically.}\n\\end{tcolorbox}\n\n\\section{Problem Definition}\n{\\footnotesize Prompting general coding models with a single source file misses cross-module Zod validators, database RPC constraints, and auth rate-limiter policies. Grounding prompt synthesis inside static symbol neighborhoods minimizes compile-broken mock hallucinations.}\n\n\\section{Research Objectives}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Construct a lightweight AST dependency extractor linking route handlers to schema validators cleanly.}\n  \\item {\\footnotesize Benchmark test pass rate and branch coverage against 15 open-source Express + TypeScript microservices.}\n  \\item {\\footnotesize Quantify CI execution latency budgets under sub-10s pull-request verification gates.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily CoverageLift = (B[after] - B[before])/(B[total] - B[before]) \\texttimes{} 100\\%}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Experimental Baseline Comparison Matrix}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Approach} & \\textbf{Context Strategy} & \\textbf{Expected Coverage Gain} \\\\\n\\midrule\n\\textbf{Zero-Shot LLM Prompt} & Current file snippet only & +8.4\\% Branch Cov \\\\\n\\textbf{BM25 File Retrieval} & Top-5 lexically similar files & +16.1\\% Branch Cov \\\\\n\\textbf{AST + Hybrid RAG} & Call-graph + schema + semantic chunking & +27.8\\% Branch Cov \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Conclusion \\& Timeline}\n{\\footnotesize Final empirical validation concludes by Semester 4 Week 10, leaving four weeks dedicated to thesis manuscript polishing and open-source artifact packaging.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Extended Experimental Datasets}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nTarget repositories encompass authentication gateways, payment webhooks, and document pipeline workers with deterministic seed tests.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0F766E',
  '#F0FDFA',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-engineering-lab',
  'Engineering Lab Experiment Report',
  'Ocean blue laboratory experiment report with apparatus details, measured readings table, and error propagation.',
  'Academic • Lab Report',
  'academic',
  null,
  '% Froggie Academic Document Template: Engineering Lab Experiment Report
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{0369A1}
\definecolor{acSoft}{HTML}{F0F9FF}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\noindent{\color{acAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{acAccent} FACULTY OF ELECTRICAL \& SYSTEMS ENGINEERING • LAB EXPERIMENT \#04} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Step-Response \& PID Damping Characterization of DC Servo Loops} \\[4pt]
{\footnotesize\color{acMuted} \textbf{Lab Group:} Team B4 (Roll: 24CS108, 24CS112) \hfill \textbf{Course Code:} EE-304 Control Systems Lab} \\[4pt]
\noindent{\color{acAccent}\rule{\linewidth}{0.7pt}}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Experiment Objective:} {\footnotesize Identify electromechanical armature time constants empirically and tune discrete PID gains achieving under 5\% overshoot with settling time below 180 ms.}
\end{tcolorbox}

\section{Apparatus \& Experimental Setup}
{\footnotesize A 24V brushed permanent-magnet servo coupled to a 2,048-PPR optical quadrature encoder was sampled at 1 kHz through a hardware Timer ISR. Step reference inputs (0 -> 60 rad/s) were logged cleanly over USB serial telemetry.}

\section{Key Laboratory Observations}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Pure proportional control (K\_p = 1.4) produced 24.6\% overshoot and persistent steady-state offset under friction.}
  \item {\footnotesize Adding derivative filtering (K\_d = 0.08) damped high-frequency encoder quantization jitter smoothly.}
  \item {\footnotesize Integral anti-windup clamping prevented saturation rebound after brief external torque stalls.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily u[k] = K\_p e[k] + K\_i T\_s sum[j=0]\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont k} e[j] + K\_d (e[k] - e[k-1])/(T\_s)}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Table 1: Closed-Loop Step Response Readings (Target = 60 rad/s)}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Controller Tuning} & \textbf{Measured Metrics} & \textbf{Overshoot / Settle} \\
\midrule
\textbf{P-Only (K\_p=1.4)} & Rise 48ms; steady error 2.8 rad/s & 24.6\% / 410 ms \\
\textbf{PI (K\_p=1.1, K\_i=3.8)} & Zero steady error; mild ringing & 14.2\% / 290 ms \\
\textbf{Tuned PID + Anti-Windup} & Critically damped smooth settle & 3.8\% / 145 ms \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Error Analysis \& Conclusion}
{\footnotesize Experimental overshoot matched simulated second-order transfer models within 1.2\%, confirming parameter calibration accuracy.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Engineering Lab Experiment Report\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{0369A1}\n\\definecolor{acSoft}{HTML}{F0F9FF}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{acAccent} FACULTY OF ELECTRICAL \\& SYSTEMS ENGINEERING • LAB EXPERIMENT \\#04} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Step-Response \\& PID Damping Characterization of DC Servo Loops} \\\\[4pt]\n{\\footnotesize\\color{acMuted} \\textbf{Lab Group:} Team B4 (Roll: 24CS108, 24CS112) \\hfill \\textbf{Course Code:} EE-304 Control Systems Lab} \\\\[4pt]\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Experiment Objective:} {\\footnotesize Identify electromechanical armature time constants empirically and tune discrete PID gains achieving under 5\\% overshoot with settling time below 180 ms.}\n\\end{tcolorbox}\n\n\\section{Apparatus \\& Experimental Setup}\n{\\footnotesize A 24V brushed permanent-magnet servo coupled to a 2,048-PPR optical quadrature encoder was sampled at 1 kHz through a hardware Timer ISR. Step reference inputs (0 -> 60 rad/s) were logged cleanly over USB serial telemetry.}\n\n\\section{Key Laboratory Observations}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Pure proportional control (K\\_p = 1.4) produced 24.6\\% overshoot and persistent steady-state offset under friction.}\n  \\item {\\footnotesize Adding derivative filtering (K\\_d = 0.08) damped high-frequency encoder quantization jitter smoothly.}\n  \\item {\\footnotesize Integral anti-windup clamping prevented saturation rebound after brief external torque stalls.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily u[k] = K\\_p e[k] + K\\_i T\\_s sum[j=0]\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont k} e[j] + K\\_d (e[k] - e[k-1])/(T\\_s)}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Table 1: Closed-Loop Step Response Readings (Target = 60 rad/s)}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Controller Tuning} & \\textbf{Measured Metrics} & \\textbf{Overshoot / Settle} \\\\\n\\midrule\n\\textbf{P-Only (K\\_p=1.4)} & Rise 48ms; steady error 2.8 rad/s & 24.6\\% / 410 ms \\\\\n\\textbf{PI (K\\_p=1.1, K\\_i=3.8)} & Zero steady error; mild ringing & 14.2\\% / 290 ms \\\\\n\\textbf{Tuned PID + Anti-Windup} & Critically damped smooth settle & 3.8\\% / 145 ms \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Error Analysis \\& Conclusion}\n{\\footnotesize Experimental overshoot matched simulated second-order transfer models within 1.2\\%, confirming parameter calibration accuracy.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Raw Sensor Calibration Logs}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nEncoder quadrature counts verified against tachometer strobe reference across 200--3,000 RPM steady states.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0369A1',
  '#F0F9FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-course-syllabus',
  'University Course Syllabus',
  'Emerald green faculty course syllabus with instructor office hours, weekly schedule, and grading rubric.',
  'Academic • Syllabus',
  'academic',
  null,
  '% Froggie Academic Document Template: University Course Syllabus
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{059669}
\definecolor{acSoft}{HTML}{ECFDF5}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]
  {\scriptsize\bfseries\color{white!85} DEPARTMENT OF COMPUTER SCIENCE • AUTUMN SEMESTER 2026} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} CS-412: Distributed Systems, Consensus \& AI Infrastructure} \\[4pt]
  {\footnotesize\color{white!90} \textbf{Instructor:} Prof. Vikram Deshmukh \hfill \textbf{Schedule:} Tue/Thu 10:30 AM • Room LH-204}
\end{tcolorbox}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Course Description \& Prerequisites:} {\footnotesize Covers network partitions, Raft consensus, storage engines, vector indexing, and fault-tolerant backend design. Prerequisites: Operating Systems (CS-301) and Data Structures.}
\end{tcolorbox}

\section{Learning Outcomes}
{\footnotesize Students build a replicated fault-tolerant key-value engine and an observability pipeline from scratch, mastering deterministic simulation testing and strict failure-mode analysis.}

\section{Course Policies \& Academic Integrity}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Programming labs may be discussed conceptually; submitted source code and proofs must be original individual work.}
  \item {\footnotesize Late lab budget grants 3 cumulative slip days across the term with zero penalty prior to final exam week.}
  \item {\footnotesize Weekly office hours run Wednesday 4:00--6:00 PM in CSE-312 and via department discussion forum.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Final Score = 0.25 L + 0.30 M + 0.45 (P + F)}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Semester Modules \& Grading Breakdown}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Week / Module} & \textbf{Core Topics \& Readings} & \textbf{Weight} \\
\midrule
\textbf{Weeks 1--4} & RPCs, Logical Clocks, Lamport Timestamps \& Labs 1--2 & 25\% (Labs) \\
\textbf{Weeks 5--9} & Raft Consensus, Leases, Compaction \& Midterm Exam & 30\% (Midterm) \\
\textbf{Weeks 10--14} & Sharded Transactions, Hybrid RAG Indexing \& Capstone Project & 45\% (Project/Final) \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Required Texts \& Resources}
{\footnotesize Core readings follow Kleppmann (Designing Data-Intensive Applications) plus original SOSP/OSDI papers posted weekly on the portal.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: University Course Syllabus\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{059669}\n\\definecolor{acSoft}{HTML}{ECFDF5}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]\n  {\\scriptsize\\bfseries\\color{white!85} DEPARTMENT OF COMPUTER SCIENCE • AUTUMN SEMESTER 2026} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} CS-412: Distributed Systems, Consensus \\& AI Infrastructure} \\\\[4pt]\n  {\\footnotesize\\color{white!90} \\textbf{Instructor:} Prof. Vikram Deshmukh \\hfill \\textbf{Schedule:} Tue/Thu 10:30 AM • Room LH-204}\n\\end{tcolorbox}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Course Description \\& Prerequisites:} {\\footnotesize Covers network partitions, Raft consensus, storage engines, vector indexing, and fault-tolerant backend design. Prerequisites: Operating Systems (CS-301) and Data Structures.}\n\\end{tcolorbox}\n\n\\section{Learning Outcomes}\n{\\footnotesize Students build a replicated fault-tolerant key-value engine and an observability pipeline from scratch, mastering deterministic simulation testing and strict failure-mode analysis.}\n\n\\section{Course Policies \\& Academic Integrity}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Programming labs may be discussed conceptually; submitted source code and proofs must be original individual work.}\n  \\item {\\footnotesize Late lab budget grants 3 cumulative slip days across the term with zero penalty prior to final exam week.}\n  \\item {\\footnotesize Weekly office hours run Wednesday 4:00--6:00 PM in CSE-312 and via department discussion forum.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Final Score = 0.25 L + 0.30 M + 0.45 (P + F)}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Semester Modules \\& Grading Breakdown}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Week / Module} & \\textbf{Core Topics \\& Readings} & \\textbf{Weight} \\\\\n\\midrule\n\\textbf{Weeks 1--4} & RPCs, Logical Clocks, Lamport Timestamps \\& Labs 1--2 & 25\\% (Labs) \\\\\n\\textbf{Weeks 5--9} & Raft Consensus, Leases, Compaction \\& Midterm Exam & 30\\% (Midterm) \\\\\n\\textbf{Weeks 10--14} & Sharded Transactions, Hybrid RAG Indexing \\& Capstone Project & 45\\% (Project/Final) \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Required Texts \\& Resources}\n{\\footnotesize Core readings follow Kleppmann (Designing Data-Intensive Applications) plus original SOSP/OSDI papers posted weekly on the portal.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Lab Submission Environment Guide}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nAll automated grading tests run inside deterministic Linux containers targeting Go 1.23 and TypeScript Node 22.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-problem-set',
  'STEM Problem Set & Solutions',
  'Clean monochrome homework & assignment sheet with student metadata header, proofs, and rubric.',
  'Academic • Assignment',
  'academic',
  null,
  '% Froggie Academic Document Template: STEM Problem Set & Solutions
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{1F2937}
\definecolor{acSoft}{HTML}{F9FAFB}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\begin{tcolorbox}[colback=white,colframe=acAccent,boxrule=1.2pt,arc=0pt,left=10pt,right=10pt,top=8pt,bottom=8pt]
  {\scriptsize\bfseries\color{acAccent} MATH-302 • PROBABILITY, RANDOM PROCESSES \& GRAPH THEORY} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily Problem Set 3: Markov Chains, Martingales \& Tail Bounds} \\[5pt]
  {\footnotesize \textbf{Student / ID:} Name: \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ (ID: \_\_\_\_\_\_\_\_) \hfill \textbf{Due Date:} Friday, 11:59 PM • Max: 100 pts}
\end{tcolorbox}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Submission Instructions:} {\footnotesize Show all intermediate conditioning steps clearly. Justify every exchange of expectation and summation explicitly.}
\end{tcolorbox}

\section{Problem 1: Random Walk Hitting Time (30 pts)}
{\footnotesize Consider a symmetric random walk S\_n = sum[i=1]\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont n} X\_i where X\_i in \{-1, +1\} independently with P(X\_i=1)=p > 1/2. Prove that (1-p)/p yields a bounded martingale M\_n = ((1-p)/p)\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont S\_n} and compute the exact probability of hitting +b before -a.}

\section{Problem 2 \& 3 Breakdown}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize (35 pts) Derive the Chernoff upper tail bound for sums of independent Bernoulli trials with mean mu.}
  \item {\footnotesize (20 pts) Determine stationary distribution pi P = pi and mixing rate for the 5-node barbell Markov chain.}
  \item {\footnotesize (15 pts) Implement Monte Carlo verification across 10\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont 5} trials reporting empirical 95\% confidence intervals.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Pr(X >= (1+delta)mu) <= ((e\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont delta})/((1+delta)\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont 1+delta}))\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont mu}}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Problem Grading Rubric Breakdown}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Problem} & \textbf{Key Proof / Computation Criterion} & \textbf{Points} \\
\midrule
\textbf{Q1 (Martingale)} & Correct stopping time verification via Optional Stopping & 30 pts \\
\textbf{Q2 (Chernoff)} & Moment generating function optimization over t > 0 & 35 pts \\
\textbf{Q3 (Stationary)} & Spectral gap \& empirical simulation error comparison & 35 pts \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Bonus Challenge (+10 Extra Credit)}
{\footnotesize Generalize the Chernoff inequality to negatively correlated sampling without replacement using coupling arguments.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: STEM Problem Set & Solutions\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{1F2937}\n\\definecolor{acSoft}{HTML}{F9FAFB}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\begin{tcolorbox}[colback=white,colframe=acAccent,boxrule=1.2pt,arc=0pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n  {\\scriptsize\\bfseries\\color{acAccent} MATH-302 • PROBABILITY, RANDOM PROCESSES \\& GRAPH THEORY} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Problem Set 3: Markov Chains, Martingales \\& Tail Bounds} \\\\[5pt]\n  {\\footnotesize \\textbf{Student / ID:} Name: \\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_ (ID: \\_\\_\\_\\_\\_\\_\\_\\_) \\hfill \\textbf{Due Date:} Friday, 11:59 PM • Max: 100 pts}\n\\end{tcolorbox}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Submission Instructions:} {\\footnotesize Show all intermediate conditioning steps clearly. Justify every exchange of expectation and summation explicitly.}\n\\end{tcolorbox}\n\n\\section{Problem 1: Random Walk Hitting Time (30 pts)}\n{\\footnotesize Consider a symmetric random walk S\\_n = sum[i=1]\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont n} X\\_i where X\\_i in \\{-1, +1\\} independently with P(X\\_i=1)=p > 1/2. Prove that (1-p)/p yields a bounded martingale M\\_n = ((1-p)/p)\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont S\\_n} and compute the exact probability of hitting +b before -a.}\n\n\\section{Problem 2 \\& 3 Breakdown}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize (35 pts) Derive the Chernoff upper tail bound for sums of independent Bernoulli trials with mean mu.}\n  \\item {\\footnotesize (20 pts) Determine stationary distribution pi P = pi and mixing rate for the 5-node barbell Markov chain.}\n  \\item {\\footnotesize (15 pts) Implement Monte Carlo verification across 10\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 5} trials reporting empirical 95\\% confidence intervals.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Pr(X >= (1+delta)mu) <= ((e\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont delta})/((1+delta)\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont 1+delta}))\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont mu}}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Problem Grading Rubric Breakdown}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Problem} & \\textbf{Key Proof / Computation Criterion} & \\textbf{Points} \\\\\n\\midrule\n\\textbf{Q1 (Martingale)} & Correct stopping time verification via Optional Stopping & 30 pts \\\\\n\\textbf{Q2 (Chernoff)} & Moment generating function optimization over t > 0 & 35 pts \\\\\n\\textbf{Q3 (Stationary)} & Spectral gap \\& empirical simulation error comparison & 35 pts \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Bonus Challenge (+10 Extra Credit)}\n{\\footnotesize Generalize the Chernoff inequality to negatively correlated sampling without replacement using coupling arguments.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Reference Formulas Sheet}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nJensen Inequality: phi(E[X]) <= E[phi(X)] holds for any convex real function phi.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-grant-proposal',
  'Research Grant & Fellowship Proposal',
  'Indigo funded research grant template with Specific Aims box, budget breakdown, and broader impact.',
  'Academic • Grant Proposal',
  'academic',
  null,
  '% Froggie Academic Document Template: Research Grant & Fellowship Proposal
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{4F46E5}
\definecolor{acSoft}{HTML}{EEF2FF}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]
  {\scriptsize\bfseries\color{white!85} NATIONAL COMPUTING FELLOWSHIP • RESEARCH GRANT APPLICATION} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Open Accessibility Tools for Multilingual STEM Document Authoring} \\[4pt]
  {\footnotesize\color{white!90} \textbf{Principal Investigator:} Dr. Kavita Iyer, Dept. of CSE \hfill \textbf{Requested Budget:} \$185,000 (24 Months)}
\end{tcolorbox}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Specific Aims Summary:} {\footnotesize Build open browser-to-LaTeX voice accessibility infrastructure empowering motor-impaired researchers to author equation-heavy manuscripts cleanly in native languages.}
\end{tcolorbox}

\section{Project Rationale \& Significance}
{\footnotesize STEM publishing depends heavily on delicate LaTeX punctuation braces that impose high physical keystroke strain and exclude blind or motor-impaired scholars globally. Bridging neural speech decoding directly with syntax-safe TeX AST patching removes major authoring barriers.}

\section{Work Packages \& Methodology}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize WP1: Open phonetic corpus for English + Indian regional scientific terminology across mathematics and CS.}
  \item {\footnotesize WP2: Real-time AST diagnostic repair preventing syntax-breaking edits when modifying equations by voice.}
  \item {\footnotesize WP3: Longitudinal accessibility evaluation with 60 graduate researchers across three partner universities.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Throughput Gain = (Equations Authored/hr (Voice))/(Baseline Keystrokes/Equation)}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} 24-Month Grant Budget Summary}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Category} & \textbf{Allocation Description} & \textbf{Amount} \\
\midrule
\textbf{Graduate Fellows (2)} & Two PhD research assistants @ 24 months stipends & \$96,000 \\
\textbf{Compute \& Datasets} & Whisper ASR annotation trials \& cloud evaluation nodes & \$42,000 \\
\textbf{Equipment \& Travel} & Accessibility hardware kits \& ACL/CHI dissemination & \$47,000 \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Intellectual Merit \& Broader Impacts}
{\footnotesize All phonetic lexicons, TeX diagnostic validators, and benchmark datasets will be published openly for university disability centers.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Research Grant & Fellowship Proposal\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{4F46E5}\n\\definecolor{acSoft}{HTML}{EEF2FF}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]\n  {\\scriptsize\\bfseries\\color{white!85} NATIONAL COMPUTING FELLOWSHIP • RESEARCH GRANT APPLICATION} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Open Accessibility Tools for Multilingual STEM Document Authoring} \\\\[4pt]\n  {\\footnotesize\\color{white!90} \\textbf{Principal Investigator:} Dr. Kavita Iyer, Dept. of CSE \\hfill \\textbf{Requested Budget:} \\$185,000 (24 Months)}\n\\end{tcolorbox}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Specific Aims Summary:} {\\footnotesize Build open browser-to-LaTeX voice accessibility infrastructure empowering motor-impaired researchers to author equation-heavy manuscripts cleanly in native languages.}\n\\end{tcolorbox}\n\n\\section{Project Rationale \\& Significance}\n{\\footnotesize STEM publishing depends heavily on delicate LaTeX punctuation braces that impose high physical keystroke strain and exclude blind or motor-impaired scholars globally. Bridging neural speech decoding directly with syntax-safe TeX AST patching removes major authoring barriers.}\n\n\\section{Work Packages \\& Methodology}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize WP1: Open phonetic corpus for English + Indian regional scientific terminology across mathematics and CS.}\n  \\item {\\footnotesize WP2: Real-time AST diagnostic repair preventing syntax-breaking edits when modifying equations by voice.}\n  \\item {\\footnotesize WP3: Longitudinal accessibility evaluation with 60 graduate researchers across three partner universities.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Throughput Gain = (Equations Authored/hr (Voice))/(Baseline Keystrokes/Equation)}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} 24-Month Grant Budget Summary}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Category} & \\textbf{Allocation Description} & \\textbf{Amount} \\\\\n\\midrule\n\\textbf{Graduate Fellows (2)} & Two PhD research assistants @ 24 months stipends & \\$96,000 \\\\\n\\textbf{Compute \\& Datasets} & Whisper ASR annotation trials \\& cloud evaluation nodes & \\$42,000 \\\\\n\\textbf{Equipment \\& Travel} & Accessibility hardware kits \\& ACL/CHI dissemination & \\$47,000 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Intellectual Merit \\& Broader Impacts}\n{\\footnotesize All phonetic lexicons, TeX diagnostic validators, and benchmark datasets will be published openly for university disability centers.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Prior Support \\& Infrastructure Readiness}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nApplicant lab maintains dedicated GPU clusters and open Tectonic WASM/container authoring sandboxes.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-exam-question-paper',
  'Formal Examination Question Paper',
  'High-contrast institutional midterm/final exam sheet with time box, instructions, and sectioned questions.',
  'Academic • Exam Paper',
  'academic',
  null,
  '% Froggie Academic Document Template: Formal Examination Question Paper
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{171D16}
\definecolor{acSoft}{HTML}{F4F4F5}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\begin{tcolorbox}[colback=white,colframe=acAccent,boxrule=1.2pt,arc=0pt,left=10pt,right=10pt,top=8pt,bottom=8pt]
  {\scriptsize\bfseries\color{acAccent} INSTITUTE OF TECHNOLOGY • END-SEMESTER EXAMINATION (SET-A)} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily CS-204: Operating Systems, Concurrency \& Virtual Memory} \\[5pt]
  {\footnotesize \textbf{Time Allowed:} 180 Minutes • Roll No: \_\_\_\_\_\_\_\_\_\_\_\_ \hfill \textbf{Maximum Marks:} 100 Marks (Closed Book)}
\end{tcolorbox}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Candidate Instructions:} {\footnotesize Attempt ALL questions from Section A and any FOUR questions from Section B. Non-programmable calculators only. Label page diagrams cleanly.}
\end{tcolorbox}

\section{Section A: Short Conceptual Analysis (40 Marks)}
{\footnotesize Explain clearly in 4--6 sentences per sub-part: (a) Why does a TLB shootdown across 16 CPU cores stall page-table invalidations? (b) Contrast copy-on-write fork() memory accounting vs. posix\_spawn(). (c) Distinguish deadlock avoidance from starvation.}

\section{Section B: Analytical \& Systems Design (15 Marks Each)}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Q1: Design a bounded lock-free MPSC ring buffer citing exact acquire/release memory fences.}
  \item {\footnotesize Q2: Compute effective memory access latency for a 4-level x86-64 page walk at 98.5\% TLB hit rate.}
  \item {\footnotesize Q3: Trace Multi-Level Feedback Queue scheduling timeline across 3 CPU-bound and 2 I/O-bound jobs.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily EMAT = h[TLB](t[TLB] + t[mem]) + (1 - h[TLB])(t[TLB] + 5 t[mem])}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Question Paper Marks Distribution Matrix}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Section} & \textbf{Topics Tested \& Blooms Level} & \textbf{Marks} \\
\midrule
\textbf{Section A (Q1--Q4)} & Processes, Signals, TLB Mechanics \& Scheduling & 40 Marks \\
\textbf{Section B (Q5--Q7)} & Synchronization Locks, Deadlocks \& Page Replacement & 45 Marks \\
\textbf{Section C (Q8)} & Crash-Consistent Journaling File System Design & 15 Marks \\
\bottomrule
\end{tabularx}}
\end{center}

\section{End of Question Paper Note}
{\footnotesize State any reasonable scheduling tie-breaking assumptions explicitly in your answer booklet before deriving quantitative numbers.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Formal Examination Question Paper\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{171D16}\n\\definecolor{acSoft}{HTML}{F4F4F5}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\begin{tcolorbox}[colback=white,colframe=acAccent,boxrule=1.2pt,arc=0pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n  {\\scriptsize\\bfseries\\color{acAccent} INSTITUTE OF TECHNOLOGY • END-SEMESTER EXAMINATION (SET-A)} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily CS-204: Operating Systems, Concurrency \\& Virtual Memory} \\\\[5pt]\n  {\\footnotesize \\textbf{Time Allowed:} 180 Minutes • Roll No: \\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_\\_ \\hfill \\textbf{Maximum Marks:} 100 Marks (Closed Book)}\n\\end{tcolorbox}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Candidate Instructions:} {\\footnotesize Attempt ALL questions from Section A and any FOUR questions from Section B. Non-programmable calculators only. Label page diagrams cleanly.}\n\\end{tcolorbox}\n\n\\section{Section A: Short Conceptual Analysis (40 Marks)}\n{\\footnotesize Explain clearly in 4--6 sentences per sub-part: (a) Why does a TLB shootdown across 16 CPU cores stall page-table invalidations? (b) Contrast copy-on-write fork() memory accounting vs. posix\\_spawn(). (c) Distinguish deadlock avoidance from starvation.}\n\n\\section{Section B: Analytical \\& Systems Design (15 Marks Each)}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Q1: Design a bounded lock-free MPSC ring buffer citing exact acquire/release memory fences.}\n  \\item {\\footnotesize Q2: Compute effective memory access latency for a 4-level x86-64 page walk at 98.5\\% TLB hit rate.}\n  \\item {\\footnotesize Q3: Trace Multi-Level Feedback Queue scheduling timeline across 3 CPU-bound and 2 I/O-bound jobs.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily EMAT = h[TLB](t[TLB] + t[mem]) + (1 - h[TLB])(t[TLB] + 5 t[mem])}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Question Paper Marks Distribution Matrix}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Section} & \\textbf{Topics Tested \\& Blooms Level} & \\textbf{Marks} \\\\\n\\midrule\n\\textbf{Section A (Q1--Q4)} & Processes, Signals, TLB Mechanics \\& Scheduling & 40 Marks \\\\\n\\textbf{Section B (Q5--Q7)} & Synchronization Locks, Deadlocks \\& Page Replacement & 45 Marks \\\\\n\\textbf{Section C (Q8)} & Crash-Consistent Journaling File System Design & 15 Marks \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{End of Question Paper Note}\n{\\footnotesize State any reasonable scheduling tie-breaking assumptions explicitly in your answer booklet before deriving quantitative numbers.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Instructor Answer Key Outline}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nAttach grading rubric weights and partial-credit checkpoints cleanly inside this modular file when generating answer keys.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#171D16',
  '#F4F4F5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-peer-review-report',
  'Journal Peer-Review Referee Report',
  'Amber-accented scientific peer-review evaluation form with scorecard table and itemized revision guide.',
  'Academic • Peer Review',
  'academic',
  null,
  '% Froggie Academic Document Template: Journal Peer-Review Referee Report
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{B45309}
\definecolor{acSoft}{HTML}{FFFBEB}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\noindent{\color{acAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{acAccent} ANONYMOUS REFEREE EVALUATION • MANUSCRIPT \#JMLR-2026-841} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Referee Report: Quantized Graph Attention Networks at Edge} \\[4pt]
{\footnotesize\color{acMuted} \textbf{Recommendation:} Minor Revision Required \hfill \textbf{Confidence:} 4 / 5 (High Familiarity)} \\[4pt]
\noindent{\color{acAccent}\rule{\linewidth}{0.7pt}}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Overall Summary \& Assessment:} {\footnotesize The manuscript introduces a sound integer-only neighborhood softmax approximation with compelling ARM Cortex-M7 speedups, needing tighter ablation details on 16-layer over-smoothing.}
\end{tcolorbox}

\section{Strengths of the Submission}
{\footnotesize The paper tackles a genuinely practical bottleneck in microcontroller GNN inference. Theoretical quantization error bounds in Section 3 are cleanly proved, and hardware latency measurements on real STM32 targets avoid simulator artifacts.}

\section{Required Revision Action Items}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Major \#1: Include runtime energy (mJ/graph) measurements alongside throughput in Table 2.}
  \item {\footnotesize Minor \#1: Clarify why shift-approximation bias plateaus cleanly beyond bit-width b=6.}
  \item {\footnotesize Minor \#2: Fix equation numbering mismatch between Eq. (4) and Appendix Lemma B.1.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily ||alpha*[ij] - alpha[ij]||\_1 <= C \textperiodcentered{} 2\raisebox{0.42ex}{\rmfamily\fontsize{5}{6}\selectfont -b} \textperiodcentered{} sqrt(d[head])}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Editorial Evaluation Scorecard}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Dimension} & \textbf{Reviewer Justification} & \textbf{Rating (1--5)} \\
\midrule
\textbf{Technical Soundness} & Proofs complete; solid real-hardware verification & 4.5 / 5 \\
\textbf{Novelty \& Clarity} & Clean fixed-point attention kernel, readable prose & 4.0 / 5 \\
\textbf{Reproducibility} & Weights and C source promising release post-accept & 4.0 / 5 \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Final Decision Justification}
{\footnotesize Pending inclusion of energy measurements and minor notation fixes, this manuscript makes a strong, publishable contribution.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Journal Peer-Review Referee Report\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{B45309}\n\\definecolor{acSoft}{HTML}{FFFBEB}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{acAccent} ANONYMOUS REFEREE EVALUATION • MANUSCRIPT \\#JMLR-2026-841} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Referee Report: Quantized Graph Attention Networks at Edge} \\\\[4pt]\n{\\footnotesize\\color{acMuted} \\textbf{Recommendation:} Minor Revision Required \\hfill \\textbf{Confidence:} 4 / 5 (High Familiarity)} \\\\[4pt]\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Overall Summary \\& Assessment:} {\\footnotesize The manuscript introduces a sound integer-only neighborhood softmax approximation with compelling ARM Cortex-M7 speedups, needing tighter ablation details on 16-layer over-smoothing.}\n\\end{tcolorbox}\n\n\\section{Strengths of the Submission}\n{\\footnotesize The paper tackles a genuinely practical bottleneck in microcontroller GNN inference. Theoretical quantization error bounds in Section 3 are cleanly proved, and hardware latency measurements on real STM32 targets avoid simulator artifacts.}\n\n\\section{Required Revision Action Items}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Major \\#1: Include runtime energy (mJ/graph) measurements alongside throughput in Table 2.}\n  \\item {\\footnotesize Minor \\#1: Clarify why shift-approximation bias plateaus cleanly beyond bit-width b=6.}\n  \\item {\\footnotesize Minor \\#2: Fix equation numbering mismatch between Eq. (4) and Appendix Lemma B.1.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily ||alpha*[ij] - alpha[ij]||\\_1 <= C \\textperiodcentered{} 2\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont -b} \\textperiodcentered{} sqrt(d[head])}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Editorial Evaluation Scorecard}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Dimension} & \\textbf{Reviewer Justification} & \\textbf{Rating (1--5)} \\\\\n\\midrule\n\\textbf{Technical Soundness} & Proofs complete; solid real-hardware verification & 4.5 / 5 \\\\\n\\textbf{Novelty \\& Clarity} & Clean fixed-point attention kernel, readable prose & 4.0 / 5 \\\\\n\\textbf{Reproducibility} & Weights and C source promising release post-accept & 4.0 / 5 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Final Decision Justification}\n{\\footnotesize Pending inclusion of energy measurements and minor notation fixes, this manuscript makes a strong, publishable contribution.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Confidential Note to Action Editor}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nNo plagiarism concerns or undeclared conflicts of interest observed during detailed line-by-line audit.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-capstone-design',
  'Senior Capstone Design Spec',
  'Crimson senior engineering capstone specification with requirements matrix, formula, and verification plan.',
  'Academic • Capstone Spec',
  'academic',
  null,
  '% Froggie Academic Document Template: Senior Capstone Design Spec
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{B91C1C}
\definecolor{acSoft}{HTML}{FEF2F2}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\noindent{\color{acAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{acAccent} B.TECH SENIOR CAPSTONE PROJECT • SYSTEM DESIGN SPECIFICATION} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Autonomous Solar-Powered Agricultural Weed Detection Rover} \\[4pt]
{\footnotesize\color{acMuted} \textbf{Team Roster:} Devansh Patel, Aditi Roy, Karan S. \hfill \textbf{Sponsor:} AgriTech Robotics Capstone} \\[4pt]
\noindent{\color{acAccent}\rule{\linewidth}{0.7pt}}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} System Scope \& Operational Target:} {\footnotesize Deliver a 4-wheel differential rover identifying broadleaf weeds at >93\% precision under outdoor sunlight and operating 6 continuous hours on a 48V LiFePO4 battery.}
\end{tcolorbox}

\section{Hardware \& Embedded Software Architecture}
{\footnotesize A Jetson Orin Nano runs TensorRT-quantized YOLOv8 detection at 30 FPS over dual stereo cameras, dispatching solenoid actuator triggers over CAN-FD to an STM32 motor controller at 200 Hz.}

\section{Key Engineering Verification Tests}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize IP65 dust/splash enclosure verification under simulated 20 mm/hr irrigation spray.}
  \item {\footnotesize Closed-loop row-following accuracy within \textpm{} 3.5 cm RMS error across uneven soil.}
  \item {\footnotesize Battery runtime audit confirming >6.2h autonomous duty cycle including actuator firing.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Delta t[fire] = t[cam] + t[TRT] + t[CAN] <= 32 ms}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Requirements Traceability Matrix}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Req ID} & \textbf{Engineering Constraint \& Metric Target} & \textbf{Verification} \\
\midrule
\textbf{REQ-01} & Detect target weeds cleanly under 90k lux glare (>93\% F1) & Field Plot A \\
\textbf{REQ-02} & Actuator latency < 35 ms from frame capture to nozzle valve & Oscilloscope \\
\textbf{REQ-03} & Emergency RF kill-switch stops motors within < 150 ms & Safety Bench \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Risk Register \& Mitigation}
{\footnotesize Optical mud occlusion on camera lenses is mitigated via air-knife wiper bursts every 15 minutes and fallback IMU odometry.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Senior Capstone Design Spec\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{B91C1C}\n\\definecolor{acSoft}{HTML}{FEF2F2}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{acAccent} B.TECH SENIOR CAPSTONE PROJECT • SYSTEM DESIGN SPECIFICATION} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Autonomous Solar-Powered Agricultural Weed Detection Rover} \\\\[4pt]\n{\\footnotesize\\color{acMuted} \\textbf{Team Roster:} Devansh Patel, Aditi Roy, Karan S. \\hfill \\textbf{Sponsor:} AgriTech Robotics Capstone} \\\\[4pt]\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} System Scope \\& Operational Target:} {\\footnotesize Deliver a 4-wheel differential rover identifying broadleaf weeds at >93\\% precision under outdoor sunlight and operating 6 continuous hours on a 48V LiFePO4 battery.}\n\\end{tcolorbox}\n\n\\section{Hardware \\& Embedded Software Architecture}\n{\\footnotesize A Jetson Orin Nano runs TensorRT-quantized YOLOv8 detection at 30 FPS over dual stereo cameras, dispatching solenoid actuator triggers over CAN-FD to an STM32 motor controller at 200 Hz.}\n\n\\section{Key Engineering Verification Tests}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize IP65 dust/splash enclosure verification under simulated 20 mm/hr irrigation spray.}\n  \\item {\\footnotesize Closed-loop row-following accuracy within \\textpm{} 3.5 cm RMS error across uneven soil.}\n  \\item {\\footnotesize Battery runtime audit confirming >6.2h autonomous duty cycle including actuator firing.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Delta t[fire] = t[cam] + t[TRT] + t[CAN] <= 32 ms}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Requirements Traceability Matrix}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Req ID} & \\textbf{Engineering Constraint \\& Metric Target} & \\textbf{Verification} \\\\\n\\midrule\n\\textbf{REQ-01} & Detect target weeds cleanly under 90k lux glare (>93\\% F1) & Field Plot A \\\\\n\\textbf{REQ-02} & Actuator latency < 35 ms from frame capture to nozzle valve & Oscilloscope \\\\\n\\textbf{REQ-03} & Emergency RF kill-switch stops motors within < 150 ms & Safety Bench \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Risk Register \\& Mitigation}\n{\\footnotesize Optical mud occlusion on camera lenses is mitigated via air-knife wiper bursts every 15 minutes and fallback IMU odometry.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Bill of Materials \\& Wiring Schematic Notes}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nFull KiCad schematics and CAN bus DBC message definitions are documented cleanly in the team repository.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-literature-matrix',
  'Systematic Literature Review Matrix',
  'Violet graduate seminar literature survey comparing papers across methods, datasets, and limitations.',
  'Academic • Lit Survey',
  'academic',
  null,
  '% Froggie Academic Document Template: Systematic Literature Review Matrix
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{6D28D9}
\definecolor{acSoft}{HTML}{F5F3FF}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\noindent{\color{acAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{acAccent} GRADUATE RESEARCH SEMINAR • SYSTEMATIC LITERATURE SYNTHESIS} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily A Comparative Survey of Long-Horizon LLM Agent Benchmarks} \\[4pt]
{\footnotesize\color{acMuted} \textbf{Reviewer:} Siddharth Verma \hfill \textbf{Studies Audited:} N = 48 Papers (2022--2026)} \\[4pt]
\noindent{\color{acAccent}\rule{\linewidth}{0.7pt}}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} PRISMA Screening Summary:} {\footnotesize Screened 312 candidate ArXiv/ACL/NeurIPS papers -> removed 194 duplicates/short notes -> retained 48 reproducible agent benchmarks.}
\end{tcolorbox}

\section{Taxonomy of Agent Evaluation Axes}
{\footnotesize Early agent benchmarks scored single-turn function syntax, missing multi-step error recovery, tool schema drift, and destructive guardrails. Contemporary suites stress deterministic state verification inside containerized sandboxes.}

\section{Recurring Open Gaps Across Literature}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Data Contamination: 62\% of static web benchmarks leak solutions into pretraining mixes.}
  \item {\footnotesize Cost-Normalized Scoring: Few benchmarks penalize excessive 40-step token loops cleanly.}
  \item {\footnotesize Safety Confirmation: Quantitative testing of human-in-the-loop approval gates remains sparse.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily EfficiencyScore = (Pass@1)/(log[10](TokensUsed + 10))}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Comparative Literature Matrix (Representative Studies)}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Paper / Venue} & \textbf{Core Contribution \& Env} & \textbf{Key Limitation} \\
\midrule
\textbf{ReAct (ICLR 2023)} & Interleaved Chain-of-Thought + search tool traces & Lacks rollback verification \\
\textbf{SWE-bench (ICLR 2024)} & Real GitHub Python issue patches + unit suite & Heavy Docker latency \\
\textbf{WebArena (ICLR 2024)} & Self-hosted web clones for UI agent actions & Fragile DOM selectors \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Research Agenda Forward}
{\footnotesize Future benchmarks should grade verification pass rates normalized against median wall latency and destructive action safety.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Systematic Literature Review Matrix\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{6D28D9}\n\\definecolor{acSoft}{HTML}{F5F3FF}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{acAccent} GRADUATE RESEARCH SEMINAR • SYSTEMATIC LITERATURE SYNTHESIS} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily A Comparative Survey of Long-Horizon LLM Agent Benchmarks} \\\\[4pt]\n{\\footnotesize\\color{acMuted} \\textbf{Reviewer:} Siddharth Verma \\hfill \\textbf{Studies Audited:} N = 48 Papers (2022--2026)} \\\\[4pt]\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} PRISMA Screening Summary:} {\\footnotesize Screened 312 candidate ArXiv/ACL/NeurIPS papers -> removed 194 duplicates/short notes -> retained 48 reproducible agent benchmarks.}\n\\end{tcolorbox}\n\n\\section{Taxonomy of Agent Evaluation Axes}\n{\\footnotesize Early agent benchmarks scored single-turn function syntax, missing multi-step error recovery, tool schema drift, and destructive guardrails. Contemporary suites stress deterministic state verification inside containerized sandboxes.}\n\n\\section{Recurring Open Gaps Across Literature}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Data Contamination: 62\\% of static web benchmarks leak solutions into pretraining mixes.}\n  \\item {\\footnotesize Cost-Normalized Scoring: Few benchmarks penalize excessive 40-step token loops cleanly.}\n  \\item {\\footnotesize Safety Confirmation: Quantitative testing of human-in-the-loop approval gates remains sparse.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily EfficiencyScore = (Pass@1)/(log[10](TokensUsed + 10))}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Comparative Literature Matrix (Representative Studies)}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Paper / Venue} & \\textbf{Core Contribution \\& Env} & \\textbf{Key Limitation} \\\\\n\\midrule\n\\textbf{ReAct (ICLR 2023)} & Interleaved Chain-of-Thought + search tool traces & Lacks rollback verification \\\\\n\\textbf{SWE-bench (ICLR 2024)} & Real GitHub Python issue patches + unit suite & Heavy Docker latency \\\\\n\\textbf{WebArena (ICLR 2024)} & Self-hosted web clones for UI agent actions & Fragile DOM selectors \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Research Agenda Forward}\n{\\footnotesize Future benchmarks should grade verification pass rates normalized against median wall latency and destructive action safety.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Complete PRISMA Keyword Search Strings}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nBoolean search strings run across Semantic Scholar, ACL Anthology, and IEEE Xplore up through Q4 2026.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-statement-of-purpose',
  'Graduate Statement of Purpose (SoP)',
  'Clean cyan-bordered academic Statement of Purpose highlighting research fit, publications, and goals.',
  'Academic • Admissions SoP',
  'academic',
  null,
  '% Froggie Academic Document Template: Graduate Statement of Purpose (SoP)
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{0E7490}
\definecolor{acSoft}{HTML}{F0F9FF}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\noindent{\color{acAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{acAccent} GRADUATE ADMISSIONS • STATEMENT OF PURPOSE (PHD / MS CS)} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Statement of Purpose: Systems Verification \& Reliable AI} \\[4pt]
{\footnotesize\color{acMuted} \textbf{Applicant:} Ananya Deshmukh \hfill \textbf{Target Program:} PhD in Computer Science (Fall 2027)} \\[4pt]
\noindent{\color{acAccent}\rule{\linewidth}{0.7pt}}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Research Vision Statement:} {\footnotesize My objective is to bridge formal static program verification with modern language agents so automated software engineering tools carry machine-checked safety guarantees.}
\end{tcolorbox}

\section{Academic Preparation \& Research Trajectory}
{\footnotesize During my undergraduate thesis on deterministic TypeScript test harnesses, I discovered how frequently ungrounded LLM code patches break cross-file invariants. Building Froggie Studio''s single-hunk LaTeX repair engine taught me to constrain generative outputs mathematically rather than trusting raw completion text.}

\section{Why Your Department \& Faculty Alignment}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Systems Verification Lab aligns cleanly with my interest in sandboxed compiler telemetry and replay.}
  \item {\footnotesize Recent faculty work on hybrid database retrieval parallels my PostgreSQL HNSW/FTS indexing engine.}
  \item {\footnotesize Long-term ambition: Advance verified developer tools as a principal systems researcher or faculty member.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Verified AI = Neural Synthesis intersect Formal Invariant Guards}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Summary of Selected Research Artifacts \& Output}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Artifact / Role} & \textbf{Technical Contribution Summary} & \textbf{Year / Outcome} \\
\midrule
\textbf{Froggie AI Engine} & Single-hunk LaTeX AST fixer + Hybrid RAG engine & 2026 (Open Code) \\
\textbf{Distributed Systems RA} & Raft lease failover profiler reducing P99 tail latency & 2025 (Preprint) \\
\textbf{Algorithms TA Lead} & Mentored 180 undergraduates in proofs \& C++ labs & 2024--2025 \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Conclusion}
{\footnotesize Thank you for considering my application; I welcome the opportunity to contribute rigor and production systems curiosity to your research group.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Graduate Statement of Purpose (SoP)\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{0E7490}\n\\definecolor{acSoft}{HTML}{F0F9FF}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{acAccent} GRADUATE ADMISSIONS • STATEMENT OF PURPOSE (PHD / MS CS)} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Statement of Purpose: Systems Verification \\& Reliable AI} \\\\[4pt]\n{\\footnotesize\\color{acMuted} \\textbf{Applicant:} Ananya Deshmukh \\hfill \\textbf{Target Program:} PhD in Computer Science (Fall 2027)} \\\\[4pt]\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Research Vision Statement:} {\\footnotesize My objective is to bridge formal static program verification with modern language agents so automated software engineering tools carry machine-checked safety guarantees.}\n\\end{tcolorbox}\n\n\\section{Academic Preparation \\& Research Trajectory}\n{\\footnotesize During my undergraduate thesis on deterministic TypeScript test harnesses, I discovered how frequently ungrounded LLM code patches break cross-file invariants. Building Froggie Studio''s single-hunk LaTeX repair engine taught me to constrain generative outputs mathematically rather than trusting raw completion text.}\n\n\\section{Why Your Department \\& Faculty Alignment}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Systems Verification Lab aligns cleanly with my interest in sandboxed compiler telemetry and replay.}\n  \\item {\\footnotesize Recent faculty work on hybrid database retrieval parallels my PostgreSQL HNSW/FTS indexing engine.}\n  \\item {\\footnotesize Long-term ambition: Advance verified developer tools as a principal systems researcher or faculty member.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Verified AI = Neural Synthesis intersect Formal Invariant Guards}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Summary of Selected Research Artifacts \\& Output}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Artifact / Role} & \\textbf{Technical Contribution Summary} & \\textbf{Year / Outcome} \\\\\n\\midrule\n\\textbf{Froggie AI Engine} & Single-hunk LaTeX AST fixer + Hybrid RAG engine & 2026 (Open Code) \\\\\n\\textbf{Distributed Systems RA} & Raft lease failover profiler reducing P99 tail latency & 2025 (Preprint) \\\\\n\\textbf{Algorithms TA Lead} & Mentored 180 undergraduates in proofs \\& C++ labs & 2024--2025 \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Conclusion}\n{\\footnotesize Thank you for considering my application; I welcome the opportunity to contribute rigor and production systems curiosity to your research group.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Referees \\& Academic Transcript Summary}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nCGPA: 9.42 / 10.0 • Letters enclosed from Dr. R. Subramanian, Dr. M. Rao, and Engineering Lead.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#0E7490',
  '#F0F9FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-internship-progress',
  'Research Internship Progress Report',
  'Slate formal internship summary report detailing weekly milestones, technical deliverables, and mentor review.',
  'Academic • Internship Report',
  'academic',
  null,
  '% Froggie Academic Document Template: Research Internship Progress Report
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{334155}
\definecolor{acSoft}{HTML}{F8FAFC}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\noindent{\color{acAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{acAccent} SUMMER UNDERGRADUATE RESEARCH FELLOWSHIP (SURF) • FINAL REPORT} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Optimizing PDF Incremental Parsing \& Interactive Hotspots} \\[4pt]
{\footnotesize\color{acMuted} \textbf{Intern Fellow:} Pranav Joshi (Pre-Final B.Tech) \hfill \textbf{Host Mentor:} Dr. Elena Novak • 12 Weeks} \\[4pt]
\noindent{\color{acAccent}\rule{\linewidth}{0.7pt}}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Internship Executive Outcome:} {\footnotesize Cut browser PDF re-render jitter by 64\% via ResizeObserver DPI scaling and shipped coordinate-accurate clickable hyperlink overlays.}
\end{tcolorbox}

\section{Technical Scope \& Implementation}
{\footnotesize Large multi-page PDF documents re-rendered blindly on every React parent state tick caused noticeable canvas flicker. Decoupling PDF binary decoding into memoized page canvases with deferred cleanup eliminated visible flashes cleanly.}

\section{Key Engineering Deliverables}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Authored non-blocking annotation coordinate mapper supporting external https: and mailto: hotspots.}
  \item {\footnotesize Built pre-compiled Docker Tectonic bundle cache cutting cold compile startup time to ~350ms.}
  \item {\footnotesize Expanded Vitest unit test coverage across LaTeX parsers and path-traversal guards.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Scale[device] = clamp(1.0, DPR, 2.5) \texttimes{} (W[css])/(W[page])}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} 12-Week Milestone Completion Tracker}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Sprint Window} & \textbf{Milestone Focus} & \textbf{Status} \\
\midrule
\textbf{Weeks 1--4} & Audit legacy canvas flicker \& profile PDF.js worker memory & Delivered \\
\textbf{Weeks 5--8} & Ship clickable link overlays + dark-mode CSS invert filter & Delivered \\
\textbf{Weeks 9--12} & Benchmark compile pipeline \& present final lab seminar & Approved \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Mentor Evaluation Summary}
{\footnotesize Demonstrated strong full-stack TypeScript ownership, methodical root-cause debugging, and clean documentation habits throughout the 12-week fellowship.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Research Internship Progress Report\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{334155}\n\\definecolor{acSoft}{HTML}{F8FAFC}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{acAccent} SUMMER UNDERGRADUATE RESEARCH FELLOWSHIP (SURF) • FINAL REPORT} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Optimizing PDF Incremental Parsing \\& Interactive Hotspots} \\\\[4pt]\n{\\footnotesize\\color{acMuted} \\textbf{Intern Fellow:} Pranav Joshi (Pre-Final B.Tech) \\hfill \\textbf{Host Mentor:} Dr. Elena Novak • 12 Weeks} \\\\[4pt]\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Internship Executive Outcome:} {\\footnotesize Cut browser PDF re-render jitter by 64\\% via ResizeObserver DPI scaling and shipped coordinate-accurate clickable hyperlink overlays.}\n\\end{tcolorbox}\n\n\\section{Technical Scope \\& Implementation}\n{\\footnotesize Large multi-page PDF documents re-rendered blindly on every React parent state tick caused noticeable canvas flicker. Decoupling PDF binary decoding into memoized page canvases with deferred cleanup eliminated visible flashes cleanly.}\n\n\\section{Key Engineering Deliverables}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Authored non-blocking annotation coordinate mapper supporting external https: and mailto: hotspots.}\n  \\item {\\footnotesize Built pre-compiled Docker Tectonic bundle cache cutting cold compile startup time to ~350ms.}\n  \\item {\\footnotesize Expanded Vitest unit test coverage across LaTeX parsers and path-traversal guards.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Scale[device] = clamp(1.0, DPR, 2.5) \\texttimes{} (W[css])/(W[page])}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} 12-Week Milestone Completion Tracker}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Sprint Window} & \\textbf{Milestone Focus} & \\textbf{Status} \\\\\n\\midrule\n\\textbf{Weeks 1--4} & Audit legacy canvas flicker \\& profile PDF.js worker memory & Delivered \\\\\n\\textbf{Weeks 5--8} & Ship clickable link overlays + dark-mode CSS invert filter & Delivered \\\\\n\\textbf{Weeks 9--12} & Benchmark compile pipeline \\& present final lab seminar & Approved \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Mentor Evaluation Summary}\n{\\footnotesize Demonstrated strong full-stack TypeScript ownership, methodical root-cause debugging, and clean documentation habits throughout the 12-week fellowship.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Committed Pull Requests \\& Verification Notes}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nAll feature modules verified via automated unit tests (vitest) and strict tsc --noEmit production checks.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-colloquium-abstract',
  'Department Seminar & Colloquium Brief',
  'Forest green academic seminar flyer & talk brief featuring speaker bio card, abstract, and schedule.',
  'Academic • Colloquium',
  'academic',
  null,
  '% Froggie Academic Document Template: Department Seminar & Colloquium Brief
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{065F46}
\definecolor{acSoft}{HTML}{ECFDF5}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]
  {\scriptsize\bfseries\color{white!85} DEPARTMENT OF COMPUTER SCIENCE • DISTINGUISHED COLLOQUIUM SERIES} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Invited Talk: Deterministic Testing of Production Distributed Systems} \\[4pt]
  {\footnotesize\color{white!90} \textbf{Speaker:} Dr. Meera Subramanian (Principal Engineer) \hfill \textbf{Venue \& Time:} Auditorium 101 • Thu 4:00 PM}
\end{tcolorbox}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Talk Abstract:} {\footnotesize How deterministic simulation engines uncover subtle race conditions, clock-skew split brains, and silent disk corruptions in seconds—long before production outages occur.}
\end{tcolorbox}

\section{Why Real Networks Hide Bugs Until Year Two}
{\footnotesize Standard integration suites pass cleanly under local loopback localhost speeds yet shatter under asymmetric packet reordering, paused virtual machines, and partial disk stalls. Replacing real wall clocks and RNG sockets with seeded virtual clocks turns rare Heisenbugs into 1-second unit tests.}

\section{Key Audience Takeaways}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Architecting abstract time/network/disk adapters enabling 1,000x faster deterministic fault injection.}
  \item {\footnotesize Debugging rare partial-write failures reproducibly using a single 64-bit random seed.}
  \item {\footnotesize Applying continuous fuzzing properties to state machines, consensus logs, and rate limiters.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Trace(Run) = F(Seed[64], FaultSchedule, BinaryVersion)}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Colloquium Agenda \& Q\&A Schedule}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Time Slot} & \textbf{Session Segment} & \textbf{Location} \\
\midrule
\textbf{4:00 -- 4:10 PM} & Faculty Introduction \& Refreshments & CS Main Lobby \\
\textbf{4:10 -- 5:00 PM} & Keynote Technical Presentation + Live Demo & Auditorium 101 \\
\textbf{5:00 -- 5:30 PM} & Graduate Student Open Q\&A Roundtable & Seminar Room 2B \\
\bottomrule
\end{tabularx}}
\end{center}

\section{About the Speaker}
{\footnotesize Dr. Meera Subramanian leads storage correctness engineering with 14+ years building consensus databases and automated verification tooling.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Department Seminar & Colloquium Brief\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{065F46}\n\\definecolor{acSoft}{HTML}{ECFDF5}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]\n  {\\scriptsize\\bfseries\\color{white!85} DEPARTMENT OF COMPUTER SCIENCE • DISTINGUISHED COLLOQUIUM SERIES} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Invited Talk: Deterministic Testing of Production Distributed Systems} \\\\[4pt]\n  {\\footnotesize\\color{white!90} \\textbf{Speaker:} Dr. Meera Subramanian (Principal Engineer) \\hfill \\textbf{Venue \\& Time:} Auditorium 101 • Thu 4:00 PM}\n\\end{tcolorbox}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Talk Abstract:} {\\footnotesize How deterministic simulation engines uncover subtle race conditions, clock-skew split brains, and silent disk corruptions in seconds—long before production outages occur.}\n\\end{tcolorbox}\n\n\\section{Why Real Networks Hide Bugs Until Year Two}\n{\\footnotesize Standard integration suites pass cleanly under local loopback localhost speeds yet shatter under asymmetric packet reordering, paused virtual machines, and partial disk stalls. Replacing real wall clocks and RNG sockets with seeded virtual clocks turns rare Heisenbugs into 1-second unit tests.}\n\n\\section{Key Audience Takeaways}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Architecting abstract time/network/disk adapters enabling 1,000x faster deterministic fault injection.}\n  \\item {\\footnotesize Debugging rare partial-write failures reproducibly using a single 64-bit random seed.}\n  \\item {\\footnotesize Applying continuous fuzzing properties to state machines, consensus logs, and rate limiters.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Trace(Run) = F(Seed[64], FaultSchedule, BinaryVersion)}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Colloquium Agenda \\& Q\\&A Schedule}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Time Slot} & \\textbf{Session Segment} & \\textbf{Location} \\\\\n\\midrule\n\\textbf{4:00 -- 4:10 PM} & Faculty Introduction \\& Refreshments & CS Main Lobby \\\\\n\\textbf{4:10 -- 5:00 PM} & Keynote Technical Presentation + Live Demo & Auditorium 101 \\\\\n\\textbf{5:00 -- 5:30 PM} & Graduate Student Open Q\\&A Roundtable & Seminar Room 2B \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{About the Speaker}\n{\\footnotesize Dr. Meera Subramanian leads storage correctness engineering with 14+ years building consensus databases and automated verification tooling.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Recommended Pre-Talk Reading List}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nOptional pre-reading: FoundationDB Deterministic Simulation Testing (SIGMOD 2021).\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#065F46',
  '#ECFDF5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-ieee-poster-brief',
  'Conference Extended Abstract Brief',
  'Terracotta compact two-part conference extended abstract & poster summary with metric comparison table.',
  'Academic • Extended Abstract',
  'academic',
  null,
  '% Froggie Academic Document Template: Conference Extended Abstract Brief
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{C2410C}
\definecolor{acSoft}{HTML}{FFF7ED}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\noindent{\color{acAccent}\rule{\linewidth}{2pt}}\\[4pt]
{\scriptsize\bfseries\color{acAccent} SYMPOSIUM ON APPLIED AI ENGINEERING • POSTER EXTENDED ABSTRACT} \\[3pt]
{\fontsize{17}{21}\selectfont\sffamily Speech-to-AST Repair: Low-Latency Coding \& Document Accessibility} \\[4pt]
{\footnotesize\color{acMuted} \textbf{Authors:} Sujeet Kumar \& Froggie Research \hfill \textbf{Poster Booth:} Track B • Poster \#P-42} \\[4pt]
\noindent{\color{acAccent}\rule{\linewidth}{0.7pt}}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} 20-Second Elevator Summary:} {\footnotesize Pairing WebAudio VAD ring-buffer capture with Groq Whisper (whisper-large-v3-turbo) and deterministic client command matching enables hands-free LaTeX \& app workflows under 185ms.}
\end{tcolorbox}

\section{System Overview \& Architecture}
{\footnotesize Instead of streaming raw every-word transcripts into slow multi-turn LLM pipelines, common navigation, file creation, rename, and compilation utterances resolve via local sub-5ms pattern dispatchers while analytical queries escalate smoothly to Hybrid RAG.}

\section{Core Design Insights Demonstrated at Booth P-42}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Pre-roll PCM ring buffer preserves opening consonant syllables clipped by naive mic triggers.}
  \item {\footnotesize Whisper segment no\_speech\_prob filtering eliminates phantom "Thank you." hallucinations.}
  \item {\footnotesize Queued cross-page command bus drains queued UI mutations immediately upon target page mount.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily Latency[perceived] = T[VAD] + T[encode] + min(T[local], T[RAG])}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Poster Benchmark Summary}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Pipeline Mode} & \textbf{Observed Turnaround Latency} & \textbf{Success Rate} \\
\midrule
\textbf{Browser WebSpeech Only} & Inconsistent Hinglish spelling & 69.4\% \\
\textbf{Cloud LLM Every Turn} & 1,920 ms median response & 86.0\% \\
\textbf{Pre-Roll Whisper + Local Bus} & 185 ms local / 780 ms LLM & 96.4\% \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Live Interactive Demo Available}
{\footnotesize Visit Poster \#P-42 with test microphones to evaluate bilingual Hinglish commands on real multi-file LaTeX projects.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Conference Extended Abstract Brief\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{C2410C}\n\\definecolor{acSoft}{HTML}{FFF7ED}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]\n{\\scriptsize\\bfseries\\color{acAccent} SYMPOSIUM ON APPLIED AI ENGINEERING • POSTER EXTENDED ABSTRACT} \\\\[3pt]\n{\\fontsize{17}{21}\\selectfont\\sffamily Speech-to-AST Repair: Low-Latency Coding \\& Document Accessibility} \\\\[4pt]\n{\\footnotesize\\color{acMuted} \\textbf{Authors:} Sujeet Kumar \\& Froggie Research \\hfill \\textbf{Poster Booth:} Track B • Poster \\#P-42} \\\\[4pt]\n\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} 20-Second Elevator Summary:} {\\footnotesize Pairing WebAudio VAD ring-buffer capture with Groq Whisper (whisper-large-v3-turbo) and deterministic client command matching enables hands-free LaTeX \\& app workflows under 185ms.}\n\\end{tcolorbox}\n\n\\section{System Overview \\& Architecture}\n{\\footnotesize Instead of streaming raw every-word transcripts into slow multi-turn LLM pipelines, common navigation, file creation, rename, and compilation utterances resolve via local sub-5ms pattern dispatchers while analytical queries escalate smoothly to Hybrid RAG.}\n\n\\section{Core Design Insights Demonstrated at Booth P-42}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Pre-roll PCM ring buffer preserves opening consonant syllables clipped by naive mic triggers.}\n  \\item {\\footnotesize Whisper segment no\\_speech\\_prob filtering eliminates phantom \"Thank you.\" hallucinations.}\n  \\item {\\footnotesize Queued cross-page command bus drains queued UI mutations immediately upon target page mount.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily Latency[perceived] = T[VAD] + T[encode] + min(T[local], T[RAG])}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Poster Benchmark Summary}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Pipeline Mode} & \\textbf{Observed Turnaround Latency} & \\textbf{Success Rate} \\\\\n\\midrule\n\\textbf{Browser WebSpeech Only} & Inconsistent Hinglish spelling & 69.4\\% \\\\\n\\textbf{Cloud LLM Every Turn} & 1,920 ms median response & 86.0\\% \\\\\n\\textbf{Pre-Roll Whisper + Local Bus} & 185 ms local / 780 ms LLM & 96.4\\% \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Live Interactive Demo Available}\n{\\footnotesize Visit Poster \\#P-42 with test microphones to evaluate bilingual Hinglish commands on real multi-file LaTeX projects.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries QR Code \\& Artifact Repository Reference}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\nFull evaluation benchmarks and Vitest voice capture unit suites are open inside the companion repository.\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#C2410C',
  '#FFF7ED',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ac-honors-term-paper',
  'Honors Term Paper & Bibliography',
  'Charcoal formal humanities/CS honors term paper with thesis statement, critical analysis, and sources.',
  'Academic • Term Paper',
  'academic',
  null,
  '% Froggie Academic Document Template: Honors Term Paper & Bibliography
\documentclass[10pt,a4paper]{article}
\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}

\definecolor{acAccent}{HTML}{1E293B}
\definecolor{acSoft}{HTML}{F1F5F9}
\definecolor{acMuted}{HTML}{475569}
\definecolor{acInk}{HTML}{171D16}

\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}
\titleformat{\section}{\small\bfseries\color{acAccent}}{\thesection.}{0.45em}{}[\vspace{1pt}{\color{acAccent!40}\titlerule[0.5pt]}]
\titlespacing*{\section}{0pt}{7pt}{3pt}
\setlength{\parskip}{3.5pt}
\setlength{\parindent}{0pt}
\pagestyle{empty}

\begin{document}
\color{acInk}
\begin{tcolorbox}[colback=white,colframe=acAccent,boxrule=1.2pt,arc=0pt,left=10pt,right=10pt,top=8pt,bottom=8pt]
  {\scriptsize\bfseries\color{acAccent} HONORS COLLEGE SEMINAR • CRITICAL INQUIRY TERM PAPER} \\[3pt]
  {\fontsize{17}{21}\selectfont\sffamily Algorithmic Transparency \& High-Stakes Hiring Screeners} \\[5pt]
  {\footnotesize \textbf{Student:} Neha Choudhary (Honors Track) \hfill \textbf{Faculty Reader:} Prof. Claire Beaumont}
\end{tcolorbox}
\vspace{5pt}
\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]
  {\footnotesize\bfseries\color{acAccent} Central Thesis Statement:} {\footnotesize Opaque automated resume screeners conflate formatting quirks with candidate competence; interpretable rubric breakdowns paired with counterfactual explanations foster fairness and candidate agency.}
\end{tcolorbox}

\section{Historical Context of Automated Screening}
{\footnotesize Early Applicant Tracking Systems converted two-column graphic resumes unpredictably into garbled plaintext tokens, silently penalizing qualified applicants over column styling rather than technical depth.}

\section{Criteria for Accountable Hiring Scoring}
\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]
  \item {\footnotesize Explainability: Every score deduction should cite explicit JD keywords or missing quantification.}
  \item {\footnotesize No Synthetic Hallucination: Optimization tools must flag unproven skills requiring candidate confirmation.}
  \item {\footnotesize Format Resilience: Parsing both semantic sections and raw machine-readable PDF layouts transparently.}
\end{itemize}

\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]
  {\footnotesize\bfseries\color{acAccent} Key Formulation:} {\small\ttfamily AuditScore = 0.35 S[skills] + 0.25 S[exp] + 0.20 S[proj] + 0.20 S[edu/fmt]}
\end{tcolorbox}

\vspace{2pt}\noindent{\footnotesize\bfseries\color{acAccent} Audit Comparison of Screening Paradigms}\vspace{3pt}
\begin{center}
{\footnotesize
\begin{tabularx}{\linewidth}{@{}l X r@{}}
\toprule
\textbf{Screener Design} & \textbf{Transparency to Applicant} & \textbf{Fairness Risk} \\
\midrule
\textbf{Black-Box Neural Ranker} & Zero score attribution or feedback & High proxy drift \\
\textbf{Naive Exact-Keyword Count} & Gameable via hidden white-text stuffing & High false negatives \\
\textbf{Auditable Multi-Axis Rubric} & Transparent weights + skill proof checks & Low / Verifiable \\
\bottomrule
\end{tabularx}}
\end{center}

\section{Conclusion \& Annotated Sources}
{\footnotesize Designing hiring technology around inspectable rubrics aligns institutional efficiency directly with candidate dignity and verifiable skill demonstration.}

\input{sections/appendix.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie Academic Document Template: Honors Term Paper & Bibliography\n\\documentclass[10pt,a4paper]{article}\n\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}\n\n\\definecolor{acAccent}{HTML}{1E293B}\n\\definecolor{acSoft}{HTML}{F1F5F9}\n\\definecolor{acMuted}{HTML}{475569}\n\\definecolor{acInk}{HTML}{171D16}\n\n\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}\n\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]\n\\titlespacing*{\\section}{0pt}{7pt}{3pt}\n\\setlength{\\parskip}{3.5pt}\n\\setlength{\\parindent}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\color{acInk}\n\\begin{tcolorbox}[colback=white,colframe=acAccent,boxrule=1.2pt,arc=0pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n  {\\scriptsize\\bfseries\\color{acAccent} HONORS COLLEGE SEMINAR • CRITICAL INQUIRY TERM PAPER} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily Algorithmic Transparency \\& High-Stakes Hiring Screeners} \\\\[5pt]\n  {\\footnotesize \\textbf{Student:} Neha Choudhary (Honors Track) \\hfill \\textbf{Faculty Reader:} Prof. Claire Beaumont}\n\\end{tcolorbox}\n\\vspace{5pt}\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Central Thesis Statement:} {\\footnotesize Opaque automated resume screeners conflate formatting quirks with candidate competence; interpretable rubric breakdowns paired with counterfactual explanations foster fairness and candidate agency.}\n\\end{tcolorbox}\n\n\\section{Historical Context of Automated Screening}\n{\\footnotesize Early Applicant Tracking Systems converted two-column graphic resumes unpredictably into garbled plaintext tokens, silently penalizing qualified applicants over column styling rather than technical depth.}\n\n\\section{Criteria for Accountable Hiring Scoring}\n\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]\n  \\item {\\footnotesize Explainability: Every score deduction should cite explicit JD keywords or missing quantification.}\n  \\item {\\footnotesize No Synthetic Hallucination: Optimization tools must flag unproven skills requiring candidate confirmation.}\n  \\item {\\footnotesize Format Resilience: Parsing both semantic sections and raw machine-readable PDF layouts transparently.}\n\\end{itemize}\n\n\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]\n  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily AuditScore = 0.35 S[skills] + 0.25 S[exp] + 0.20 S[proj] + 0.20 S[edu/fmt]}\n\\end{tcolorbox}\n\n\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} Audit Comparison of Screening Paradigms}\\vspace{3pt}\n\\begin{center}\n{\\footnotesize\n\\begin{tabularx}{\\linewidth}{@{}l X r@{}}\n\\toprule\n\\textbf{Screener Design} & \\textbf{Transparency to Applicant} & \\textbf{Fairness Risk} \\\\\n\\midrule\n\\textbf{Black-Box Neural Ranker} & Zero score attribution or feedback & High proxy drift \\\\\n\\textbf{Naive Exact-Keyword Count} & Gameable via hidden white-text stuffing & High false negatives \\\\\n\\textbf{Auditable Multi-Axis Rubric} & Transparent weights + skill proof checks & Low / Verifiable \\\\\n\\bottomrule\n\\end{tabularx}}\n\\end{center}\n\n\\section{Conclusion \\& Annotated Sources}\n{\\footnotesize Designing hiring technology around inspectable rubrics aligns institutional efficiency directly with candidate dignity and verifiable skill demonstration.}\n\n\\input{sections/appendix.tex}\n\\end{document}"},{"path":"sections/appendix.tex","content":"% Modular Appendix & Verification Sheet\n\\clearpage\n{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]\n{\\large\\bfseries Annotated Bibliography Notes}\n\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}\n1. Barocas \\& Selbst (2016), \"Big Data''s Disparate Impact,\" California Law Review. 2. Binns (2018), \"Fairness in Machine Learning: Lessons from Political Philosophy.\"\n\n\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]\n  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}\n\\end{tcolorbox}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1E293B',
  '#F1F5F9',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-metropolis-slate',
  'Metropolis Tech Keynote',
  'Clean 16:9 keynote slide deck with dark slate top banner, 3 KPI callouts, highlights, and benchmark plot.',
  'Presentation • Keynote',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Metropolis Tech Keynote
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{1E293B}
\definecolor{prSoft}{HTML}{F8FAFC}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);
\end{tikzpicture}
\vspace*{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} ENGINEERING ARCHITECTURE SUMMIT 2026} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Sub-Millisecond Edge Inference at Scale} \\[4pt]
  {\small\color{white!85} Cutting P99 API turnaround latency across global regions with hybrid caching}
\end{minipage}

\vspace{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 14.2 ms}\\[2pt]{\footnotesize\bfseries\color{prInk} Median Vector + FTS Lookup}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 99.98\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Production Uptime SLA}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 3.6x}\\[2pt]{\footnotesize\bfseries\color{prInk} Faster End-User Turnaround}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Key Platform Wins}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Unified PostgreSQL pgvector HNSW + GIN search eliminates dual-write sync drift.}
    \item {\footnotesize\color{prInk} Deterministic <5ms local command routing bypasses remote LLM queuing overhead.}
    \item {\footnotesize\color{prInk} Sandbox Tectonic compilation compiles multi-file LaTeX cleanly inside 350ms.}
    \item {\footnotesize\color{prInk} Progressive 3-bucket RPC rate limiters neutralize automated credential bursts.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Latency Reduction by Engine Stage}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Legacy Cloud};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.24,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {1,940 ms};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Cached API};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.33,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {490 ms};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Edge Hybrid};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (1.68,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {185 ms};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Sujeet Kumar \textperiodcentered{} Principal Systems Architect \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Metropolis Tech Keynote\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{1E293B}\n\\definecolor{prSoft}{HTML}{F8FAFC}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} ENGINEERING ARCHITECTURE SUMMIT 2026} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Sub-Millisecond Edge Inference at Scale} \\\\[4pt]\n  {\\small\\color{white!85} Cutting P99 API turnaround latency across global regions with hybrid caching}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 14.2 ms}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Median Vector + FTS Lookup}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 99.98\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Production Uptime SLA}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 3.6x}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Faster End-User Turnaround}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Key Platform Wins}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Unified PostgreSQL pgvector HNSW + GIN search eliminates dual-write sync drift.}\n    \\item {\\footnotesize\\color{prInk} Deterministic <5ms local command routing bypasses remote LLM queuing overhead.}\n    \\item {\\footnotesize\\color{prInk} Sandbox Tectonic compilation compiles multi-file LaTeX cleanly inside 350ms.}\n    \\item {\\footnotesize\\color{prInk} Progressive 3-bucket RPC rate limiters neutralize automated credential bursts.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Latency Reduction by Engine Stage}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Legacy Cloud};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.24,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {1,940 ms};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Cached API};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.33,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {490 ms};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Edge Hybrid};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (1.68,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {185 ms};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Sujeet Kumar \\textperiodcentered{} Principal Systems Architect \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} ENGINEERING ARCHITECTURE SUMMIT 2026 \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} End-to-End Request Flow \\& Sandboxing} \\\\[3pt]\n  {\\small\\color{white!85} Zero-trust validation before downstream LLM or compiler execution}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Browser Edge};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Zod + JWT};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Hybrid RAG};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Stream Response};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Keep hot lookup indexes inside transactional database engines unless proven otherwise.}\n      \\item {\\small\\color{prInk} Pre-warm container compiler bundles during Docker build to remove cold-start fetches.}\n      \\item {\\small\\color{prInk} Protect destructive agent mutations behind explicit user confirmation endpoints.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Sujeet Kumar \\textperiodcentered{} Principal Systems Architect \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
  '#1E293B',
  '#F8FAFC',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-indigo-ai-summit',
  'Indigo AI & LLM Summit Deck',
  'Indigo 16:9 presentation format for AI/ML talks, model benchmarks, and RAG pipeline spotlights.',
  'Presentation • AI/ML Talk',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Indigo AI & LLM Summit Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{4F46E5}
\definecolor{prSoft}{HTML}{EEF2FF}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);
  \fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);
\end{tikzpicture}
\vspace*{0.26in}
\noindent\hspace*{0.68in}\begin{minipage}{8.45in}
  {\scriptsize\bfseries\color{prAccent} APPLIED AI \& AGENT INFRASTRUCTURE TRACK} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{prInk} Grounded Tool-Calling Agents with Hybrid RAG} \\[4pt]
  {\small\color{prMuted} Replacing fragile hallucinated answers with strict RRF citation pipelines}
\end{minipage}

\vspace{0.22in}
\noindent\hspace*{0.68in}\begin{minipage}{8.45in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 0.94}\\[2pt]{\footnotesize\bfseries\color{prInk} Recall@5 Hybrid Retrieval}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 22 Tools}\\[2pt]{\footnotesize\bfseries\color{prInk} Typed Schema Actions}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 0\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Cross-Tenant Leak (RLS)}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Agent Design Architecture}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} 768-d embeddings paired with English tsvector GIN catch exact symbols \& semantics.}
    \item {\footnotesize\color{prInk} Iterative 5-step tool loop streams real-time progress events over HTTP SSE.}
    \item {\footnotesize\color{prInk} Deprecated open-weight LLM IDs automatically migrate across live Groq model fallback.}
    \item {\footnotesize\color{prInk} Surgical AST diff limits isolate LaTeX syntax repairs to single broken lines.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Retrieval Accuracy Benchmark (Recall@5)}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {BM25 Only};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.83,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {78\%};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Dense Vector};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.91,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {81\%};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Hybrid RRF};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.28,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {94\%};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.68in}{\scriptsize\bfseries\color{prMuted} Siddharth Verma \textperiodcentered{} ML Infrastructure Lead \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Indigo AI & LLM Summit Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{4F46E5}\n\\definecolor{prSoft}{HTML}{EEF2FF}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);\n  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  {\\scriptsize\\bfseries\\color{prAccent} APPLIED AI \\& AGENT INFRASTRUCTURE TRACK} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Grounded Tool-Calling Agents with Hybrid RAG} \\\\[4pt]\n  {\\small\\color{prMuted} Replacing fragile hallucinated answers with strict RRF citation pipelines}\n\\end{minipage}\n\n\\vspace{0.22in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 0.94}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Recall@5 Hybrid Retrieval}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 22 Tools}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Typed Schema Actions}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 0\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Cross-Tenant Leak (RLS)}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Agent Design Architecture}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} 768-d embeddings paired with English tsvector GIN catch exact symbols \\& semantics.}\n    \\item {\\footnotesize\\color{prInk} Iterative 5-step tool loop streams real-time progress events over HTTP SSE.}\n    \\item {\\footnotesize\\color{prInk} Deprecated open-weight LLM IDs automatically migrate across live Groq model fallback.}\n    \\item {\\footnotesize\\color{prInk} Surgical AST diff limits isolate LaTeX syntax repairs to single broken lines.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Retrieval Accuracy Benchmark (Recall@5)}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {BM25 Only};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.83,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {78\\%};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Dense Vector};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.91,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {81\\%};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Hybrid RRF};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.28,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {94\\%};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.68in}{\\scriptsize\\bfseries\\color{prMuted} Siddharth Verma \\textperiodcentered{} ML Infrastructure Lead \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);\n  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  {\\scriptsize\\bfseries\\color{prAccent} APPLIED AI \\& AGENT INFRASTRUCTURE TRACK \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Safety Gates \\& Tool Loop Lifecycle} \\\\[3pt]\n  {\\small\\color{prMuted} Deterministic execution guarantees over open-weight language models}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {User Voice};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {RRF Top-5};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Groq Tool Loop};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Confirmed Action};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Reject agent-asserted deletion flags server-side; require explicit user confirmation POSTs.}\n      \\item {\\small\\color{prInk} Log token latency and fallback paths transparently per request.}\n      \\item {\\small\\color{prInk} Stream incremental UI state updates cleanly via SSE events.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.68in}{\\scriptsize\\bfseries\\color{prMuted} Siddharth Verma \\textperiodcentered{} ML Infrastructure Lead \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-emerald-startup-pitch',
  'Emerald Startup Seed Pitch Deck',
  'Vibrant emerald 16:9 investor pitch slide highlighting traction KPIs, problem/solution, and ARR chart.',
  'Presentation • Pitch Deck',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Emerald Startup Seed Pitch Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{059669}
\definecolor{prSoft}{HTML}{ECFDF5}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);
\end{tikzpicture}
\vspace*{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} SEED INVESTOR PRESENTATION • FROGGIE AI SMART STUDIO} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} The AI Career \& LaTeX Operating System} \\[4pt]
  {\small\color{white!85} From multi-file LaTeX resumes \& research papers to proctored voice mock interviews}
\end{minipage}

\vspace{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 90+}\\[2pt]{\footnotesize\bfseries\color{prInk} Live LaTeX Templates}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 12 Langs}\\[2pt]{\footnotesize\bfseries\color{prInk} Multilingual AI Voice}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 72\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Gross Margin on Inference}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Market Pain \& Product Edge}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Technical applicants struggle between rigid word templates and steep Overleaf syntax.}
    \item {\footnotesize\color{prInk} Unified studio links JD ATS audits directly to LaTeX edits and job pipeline rounds.}
    \item {\footnotesize\color{prInk} Voice Copilot executes cross-page commands in Hindi, Hinglish, and English instantly.}
    \item {\footnotesize\color{prInk} Zero external vector DB spend via in-database Supabase pgvector + FTS fusion.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Quarterly Active User Growth Trajectory}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Q1 Pilot};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (1.88,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {2.4k MAU};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Q2 Beta};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.46,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {8.8k MAU};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Q3 Growth};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.15,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {19.5k MAU};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Founding Team \textperiodcentered{} hello@froggie.site \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Emerald Startup Seed Pitch Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{059669}\n\\definecolor{prSoft}{HTML}{ECFDF5}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} SEED INVESTOR PRESENTATION • FROGGIE AI SMART STUDIO} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} The AI Career \\& LaTeX Operating System} \\\\[4pt]\n  {\\small\\color{white!85} From multi-file LaTeX resumes \\& research papers to proctored voice mock interviews}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 90+}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Live LaTeX Templates}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 12 Langs}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Multilingual AI Voice}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 72\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Gross Margin on Inference}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Market Pain \\& Product Edge}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Technical applicants struggle between rigid word templates and steep Overleaf syntax.}\n    \\item {\\footnotesize\\color{prInk} Unified studio links JD ATS audits directly to LaTeX edits and job pipeline rounds.}\n    \\item {\\footnotesize\\color{prInk} Voice Copilot executes cross-page commands in Hindi, Hinglish, and English instantly.}\n    \\item {\\footnotesize\\color{prInk} Zero external vector DB spend via in-database Supabase pgvector + FTS fusion.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Quarterly Active User Growth Trajectory}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Q1 Pilot};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (1.88,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {2.4k MAU};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Q2 Beta};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.46,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {8.8k MAU};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Q3 Growth};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.15,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {19.5k MAU};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Founding Team \\textperiodcentered{} hello@froggie.site \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} SEED INVESTOR PRESENTATION • FROGGIE AI SMART STUDIO \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Go-To-Market \\& Defensible Moat} \\\\[3pt]\n  {\\small\\color{white!85} Compounding retention loop across daily practice streaks and job tracking}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Free Templates};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {LaTeX Studio};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {ATS + Interview};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Pro Workspace};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Template gallery drives high organic university SEO \\& word-of-mouth adoption.}\n      \\item {\\small\\color{prInk} Habit-forming streaks and interview history anchor high 90-day retention.}\n      \\item {\\small\\color{prInk} Enterprise university licenses monetize placement cells and research labs.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Founding Team \\textperiodcentered{} hello@froggie.site \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-crimson-systems-talk',
  'Crimson Systems Architecture Deck',
  'High-impact crimson 16:9 systems architecture presentation with P99 SLA bars and cluster pipeline.',
  'Presentation • Systems',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Crimson Systems Architecture Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{B91C1C}
\definecolor{prSoft}{HTML}{FEF2F2}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);
\end{tikzpicture}
\vspace*{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} DISTRIBUTED STORAGE \& RELIABILITY TALK} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Eliminating Tail Latency in Multi-Region Clusters} \\[4pt]
  {\small\color{white!85} Adaptive Quorum Sharding \& Lease Failover Without Downtime}
\end{minipage}

\vspace{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} -59\%}\\[2pt]{\footnotesize\bfseries\color{prInk} P99 Commit Latency Drop}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 50k/s}\\[2pt]{\footnotesize\bfseries\color{prInk} Sustained YCSB Throughput}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 0}\\[2pt]{\footnotesize\bfseries\color{prInk} Split-Brain Violations (72h)}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Operational Failure Remedies}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Sliding RTT windows catch congested cross-ocean routes before leader elections fail.}
    \item {\footnotesize\color{prInk} Fencing epoch headers reject stale paused leaders inside atomic storage commits.}
    \item {\footnotesize\color{prInk} Bounded lease transfers shift active shard leaders quietly during low-traffic slots.}
    \item {\footnotesize\color{prInk} Chaos test suite verifies packet loss, clock skew, and disk slowdowns daily.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} P99 Commit Latency Across Regions}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Vanilla Raft};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.30,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {192 ms};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Flex Paxos};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.74,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {141 ms};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {QuorumShard};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (2.13,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {78 ms};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Vikram Deshmukh \textperiodcentered{} Staff Storage Engineer \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Crimson Systems Architecture Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{B91C1C}\n\\definecolor{prSoft}{HTML}{FEF2F2}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} DISTRIBUTED STORAGE \\& RELIABILITY TALK} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Eliminating Tail Latency in Multi-Region Clusters} \\\\[4pt]\n  {\\small\\color{white!85} Adaptive Quorum Sharding \\& Lease Failover Without Downtime}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} -59\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} P99 Commit Latency Drop}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 50k/s}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Sustained YCSB Throughput}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 0}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Split-Brain Violations (72h)}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Operational Failure Remedies}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Sliding RTT windows catch congested cross-ocean routes before leader elections fail.}\n    \\item {\\footnotesize\\color{prInk} Fencing epoch headers reject stale paused leaders inside atomic storage commits.}\n    \\item {\\footnotesize\\color{prInk} Bounded lease transfers shift active shard leaders quietly during low-traffic slots.}\n    \\item {\\footnotesize\\color{prInk} Chaos test suite verifies packet loss, clock skew, and disk slowdowns daily.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} P99 Commit Latency Across Regions}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Vanilla Raft};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.30,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {192 ms};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Flex Paxos};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.74,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {141 ms};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {QuorumShard};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (2.13,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {78 ms};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Vikram Deshmukh \\textperiodcentered{} Staff Storage Engineer \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} DISTRIBUTED STORAGE \\& RELIABILITY TALK \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Consensus Control Plane Pipeline} \\\\[3pt]\n  {\\small\\color{white!85} Decoupled heartbeat telemetry feeding real-time shard lease weights}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Client Req};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {RTT Profiler};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Epoch Lease};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Disk Commit};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Measure P99 and P99.9 latency exclusively rather than optimizing deceptive means.}\n      \\item {\\small\\color{prInk} Separate data durability fences from volatile wall-clock timeouts.}\n      \\item {\\small\\color{prInk} Automate deterministic failure injection continuously in CI pipelines.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Vikram Deshmukh \\textperiodcentered{} Staff Storage Engineer \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-obsidian-dark-code',
  'Obsidian Dark Developer Deck',
  'Full dark-mode 16:9 developer keynote deck with glowing emerald metrics and sharp architecture blocks.',
  'Presentation • Dark Mode',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Obsidian Dark Developer Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{10B981}
\definecolor{prSoft}{HTML}{0F172A}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prDarkBg] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-0.12in]current page.north east);
  \fill[prAccent!18] ([xshift=7.0in,yshift=-5.4in]current page.north west) circle (1.8in);
\end{tikzpicture}
\vspace*{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} DEVELOPER TOOLS DEEP DIVE • LIVE DEMO DECK} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Building Voice-Controlled Web Workspaces} \\[4pt]
  {\small\color{prSoft!90} Zero-Jank 16kHz PCM Ring Buffers, Whisper STT \& Cross-Route Command Buses}
\end{minipage}

\vspace{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 600 ms}\\[2pt]{\footnotesize\bfseries\color{white} Circular Audio Pre-Roll}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 16 kHz}\\[2pt]{\footnotesize\bfseries\color{white} Mono PCM Studio Stream}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} <5 ms}\\[2pt]{\footnotesize\bfseries\color{white} Local UI Bus Dispatch}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Browser Audio Engineering Stack}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{white} AudioWorklet + ring buffer captures crisp leading syllables before speech gate opens.}
    \item {\footnotesize\color{white} Sub-5ms intent router executes Redux file/folder mutations immediately offline.}
    \item {\footnotesize\color{white} Speech synthesis normalization prevents TTS from spelling uppercase acronyms aloud.}
    \item {\footnotesize\color{white} Resizable corner handles track 120Hz pointer motion with CSS transition pause.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Voice Command Success vs. Latency}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=white] at (0,1.2200000000000002) {Browser STT};
    \fill[prDarkBg, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.74,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {69\% Acc};
    \node[anchor=west,font=\scriptsize\bfseries,text=white] at (0,0.68) {LLM Fallback};
    \fill[prDarkBg, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (3.11,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {86\% Acc};
    \node[anchor=west,font=\scriptsize\bfseries,text=white] at (0,0.14) {Whisper + Bus};
    \fill[prDarkBg, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.32,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {96\% Acc};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prSoft!75} Maya Nair \textperiodcentered{} Principal Frontend Architect \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Obsidian Dark Developer Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{10B981}\n\\definecolor{prSoft}{HTML}{0F172A}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prDarkBg] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-0.12in]current page.north east);\n  \\fill[prAccent!18] ([xshift=7.0in,yshift=-5.4in]current page.north west) circle (1.8in);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} DEVELOPER TOOLS DEEP DIVE • LIVE DEMO DECK} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Building Voice-Controlled Web Workspaces} \\\\[4pt]\n  {\\small\\color{prSoft!90} Zero-Jank 16kHz PCM Ring Buffers, Whisper STT \\& Cross-Route Command Buses}\n\\end{minipage}\n\n\\vspace{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 600 ms}\\\\[2pt]{\\footnotesize\\bfseries\\color{white} Circular Audio Pre-Roll}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 16 kHz}\\\\[2pt]{\\footnotesize\\bfseries\\color{white} Mono PCM Studio Stream}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} <5 ms}\\\\[2pt]{\\footnotesize\\bfseries\\color{white} Local UI Bus Dispatch}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Browser Audio Engineering Stack}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{white} AudioWorklet + ring buffer captures crisp leading syllables before speech gate opens.}\n    \\item {\\footnotesize\\color{white} Sub-5ms intent router executes Redux file/folder mutations immediately offline.}\n    \\item {\\footnotesize\\color{white} Speech synthesis normalization prevents TTS from spelling uppercase acronyms aloud.}\n    \\item {\\footnotesize\\color{white} Resizable corner handles track 120Hz pointer motion with CSS transition pause.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Voice Command Success vs. Latency}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=white] at (0,1.2200000000000002) {Browser STT};\n    \\fill[prDarkBg, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.74,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {69\\% Acc};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=white] at (0,0.68) {LLM Fallback};\n    \\fill[prDarkBg, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (3.11,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {86\\% Acc};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=white] at (0,0.14) {Whisper + Bus};\n    \\fill[prDarkBg, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.32,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {96\\% Acc};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prSoft!75} Maya Nair \\textperiodcentered{} Principal Frontend Architect \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prDarkBg] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-0.12in]current page.north east);\n  \\fill[prAccent!18] ([xshift=7.0in,yshift=-5.4in]current page.north west) circle (1.8in);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} DEVELOPER TOOLS DEEP DIVE • LIVE DEMO DECK \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Browser Audio Capture \\& Action Execution} \\\\[3pt]\n  {\\small\\color{prSoft!90} Parallel acoustic VAD gate + optimistic Redux UI updates}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Mic Stream};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {VAD Pre-Roll};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Whisper Turbo};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {UI Action Bus};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=prDarkCard,colframe=prAccent!70,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{white} Encode raw 16kHz PCM WAV directly to bypass browser codec variance across OS.}\n      \\item {\\small\\color{white} Prepend queued route commands seamlessly on component mount.}\n      \\item {\\small\\color{white} Support hands-free interrupt so users speak naturally anytime.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prSoft!75} Maya Nair \\textperiodcentered{} Principal Frontend Architect \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
  '#10B981',
  '#0F172A',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-navy-thesis-defense',
  'Navy PhD Thesis Defense Deck',
  'Formal dark navy academic 16:9 defense slides with contributions matrix and quantitative evaluation.',
  'Presentation • Thesis Defense',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Navy PhD Thesis Defense Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{1E3A8A}
\definecolor{prSoft}{HTML}{EFF6FF}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);
\end{tikzpicture}
\vspace*{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} DOCTORAL DISSERTATION FINAL DEFENSE} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Privacy-Preserving Neural Compression at the Edge} \\[4pt]
  {\small\color{white!85} Theoretical Utility Guarantees \& Real Embedded Microcontroller Validation}
\end{minipage}

\vspace{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 78\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Uplink Bandwidth Saved}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} eps=1.2}\\[2pt]{\footnotesize\bfseries\color{prInk} Formal DP Guarantee}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 3 Papers}\\[2pt]{\footnotesize\bfseries\color{prInk} NeurIPS / SenSys / IEEE}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Dissertation Thesis Contributions}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Proved minimax lower bounds for heterogeneous quantized sketch aggregation.}
    \item {\footnotesize\color{prInk} Engineered zero-heap C++ inference kernels verified on 60 sensor devices.}
    \item {\footnotesize\color{prInk} Reduced cellular radio duty cycles by 4.1x across continuous wearable trials.}
    \item {\footnotesize\color{prInk} Open-sourced reproducible evaluation benchmarks used by four partner labs.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Privacy-Utility Recall Comparison}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Baseline DP};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.66,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {74.2\% F1};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {FedAvg Naive};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.97,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {86.5\% F1};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {SketchDP (Ours)};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.22,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {92.8\% F1};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Aarav Kulkarni \textperiodcentered{} Advisor: Prof. R. Subramanian \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Navy PhD Thesis Defense Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{1E3A8A}\n\\definecolor{prSoft}{HTML}{EFF6FF}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} DOCTORAL DISSERTATION FINAL DEFENSE} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Privacy-Preserving Neural Compression at the Edge} \\\\[4pt]\n  {\\small\\color{white!85} Theoretical Utility Guarantees \\& Real Embedded Microcontroller Validation}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 78\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Uplink Bandwidth Saved}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} eps=1.2}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Formal DP Guarantee}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 3 Papers}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} NeurIPS / SenSys / IEEE}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Dissertation Thesis Contributions}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Proved minimax lower bounds for heterogeneous quantized sketch aggregation.}\n    \\item {\\footnotesize\\color{prInk} Engineered zero-heap C++ inference kernels verified on 60 sensor devices.}\n    \\item {\\footnotesize\\color{prInk} Reduced cellular radio duty cycles by 4.1x across continuous wearable trials.}\n    \\item {\\footnotesize\\color{prInk} Open-sourced reproducible evaluation benchmarks used by four partner labs.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Privacy-Utility Recall Comparison}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Baseline DP};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.66,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {74.2\\% F1};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {FedAvg Naive};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.97,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {86.5\\% F1};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {SketchDP (Ours)};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.22,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {92.8\\% F1};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Aarav Kulkarni \\textperiodcentered{} Advisor: Prof. R. Subramanian \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} DOCTORAL DISSERTATION FINAL DEFENSE \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Research Synthesis \\& Enduring Impact} \\\\[3pt]\n  {\\small\\color{white!85} Connecting mathematical privacy theorems with constrained silicon}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Sensor Raw};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Local DP Sketch};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Secure Agg};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Global Model};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Differential privacy noise drops sharply when structural sketch bases align with gradients.}\n      \\item {\\small\\color{prInk} Zero-allocation runtime guarantees real-time deadlines on low-power MCUs.}\n      \\item {\\small\\color{prInk} Future extension scales cleanly to federated foundation model LoRA adapters.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Aarav Kulkarni \\textperiodcentered{} Advisor: Prof. R. Subramanian \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
  '#1E3A8A',
  '#EFF6FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-amber-boardroom-qbr',
  'Amber Boardroom QBR Deck',
  'Executive amber & charcoal quarterly business review deck with revenue bars and strategic metrics.',
  'Presentation • Business QBR',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Amber Boardroom QBR Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{B45309}
\definecolor{prSoft}{HTML}{FFFBEB}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);
\end{tikzpicture}
\vspace*{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} QUARTERLY EXECUTIVE BOARD REVIEW • FY 2026 Q4} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Enterprise Expansion \& Platform Velocity} \\[4pt]
  {\small\color{white!85} Q4 Operational Execution, Net Dollar Retention \& Unit Economics}
\end{minipage}

\vspace{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} \$4.8M}\\[2pt]{\footnotesize\bfseries\color{prInk} Annual Recurring Revenue}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 124\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Net Dollar Retention}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 11 mo}\\[2pt]{\footnotesize\bfseries\color{prInk} CAC Payback Window}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Q4 Strategic Highlights}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Closed 18 university career centers with multi-year annual prepaid agreements.}
    \item {\footnotesize\color{prInk} Support ticket volume declined 38\% following Copilot interactive onboarding launch.}
    \item {\footnotesize\color{prInk} Cloud compiler compute cost per PDF fell to \$0.0004 via pre-warmed caches.}
    \item {\footnotesize\color{prInk} NPS climbed from +41 to +62 across technical power-user cohorts.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} ARR Segment Mix Growth}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Individual Pro};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.54,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {\$1.8M};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {University Hub};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (3.11,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {\$2.4M};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Enterprise API};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (2.01,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {\$0.6M};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Raghavendra Singhania \textperiodcentered{} VP Strategy \& Finance \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Amber Boardroom QBR Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{B45309}\n\\definecolor{prSoft}{HTML}{FFFBEB}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} QUARTERLY EXECUTIVE BOARD REVIEW • FY 2026 Q4} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Enterprise Expansion \\& Platform Velocity} \\\\[4pt]\n  {\\small\\color{white!85} Q4 Operational Execution, Net Dollar Retention \\& Unit Economics}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} \\$4.8M}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Annual Recurring Revenue}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 124\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Net Dollar Retention}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 11 mo}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} CAC Payback Window}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Q4 Strategic Highlights}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Closed 18 university career centers with multi-year annual prepaid agreements.}\n    \\item {\\footnotesize\\color{prInk} Support ticket volume declined 38\\% following Copilot interactive onboarding launch.}\n    \\item {\\footnotesize\\color{prInk} Cloud compiler compute cost per PDF fell to \\$0.0004 via pre-warmed caches.}\n    \\item {\\footnotesize\\color{prInk} NPS climbed from +41 to +62 across technical power-user cohorts.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} ARR Segment Mix Growth}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Individual Pro};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.54,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {\\$1.8M};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {University Hub};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (3.11,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {\\$2.4M};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Enterprise API};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (2.01,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {\\$0.6M};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Raghavendra Singhania \\textperiodcentered{} VP Strategy \\& Finance \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} QUARTERLY EXECUTIVE BOARD REVIEW • FY 2026 Q4 \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} FY 2027 Strategic Priorities \\& Execution} \\\\[3pt]\n  {\\small\\color{white!85} Scaling institutional adoption while protecting 75\\% gross margin floor}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Campus SEO};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Team Seats};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {LMS Integration};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Renewals};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Double down on university placement portals covering 50+ partner campuses.}\n      \\item {\\small\\color{prInk} Launch SOC-2 Type II automated audit compliance for enterprise HR integrations.}\n      \\item {\\small\\color{prInk} Maintain strict AI inference cost discipline via model routing.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Raghavendra Singhania \\textperiodcentered{} VP Strategy \\& Finance \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-teal-cloud-deepdive',
  'Teal Cloud & Infrastructure Deck',
  'Modern teal left-rail 16:9 cloud infrastructure slides with multi-region metrics and failover architecture.',
  'Presentation • Cloud/DevOps',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Teal Cloud & Infrastructure Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{0F766E}
\definecolor{prSoft}{HTML}{F0FDFA}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);
  \fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);
\end{tikzpicture}
\vspace*{0.26in}
\noindent\hspace*{0.68in}\begin{minipage}{8.45in}
  {\scriptsize\bfseries\color{prAccent} CLOUD NATIVE RELIABILITY SUMMIT} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{prInk} Zero-Downtime Multi-Region Container Sandboxes} \\[4pt]
  {\small\color{prMuted} Cutting Container Cold Starts 16x with Pre-Warmed Overlay Layers}
\end{minipage}

\vspace{0.22in}
\noindent\hspace*{0.68in}\begin{minipage}{8.45in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 210 ms}\\[2pt]{\footnotesize\bfseries\color{prInk} Warm Compile Cold-Start}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 0 MB}\\[2pt]{\footnotesize\bfseries\color{prInk} Runtime Bundle Egress}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 45\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Cluster Compute Savings}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Container Optimization Tactics}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Bake compiler format caches cleanly at Docker build time via --untrusted warmup.}
    \item {\footnotesize\color{prInk} Run unprivileged rootless tempdirs per compile request with 30s hard kill bounds.}
    \item {\footnotesize\color{prInk} Serve cached binary template PDFs directly from in-memory ETag buffers.}
    \item {\footnotesize\color{prInk} Isolate bursty uploads cleanly with user-scoped sliding-window rate limiters.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Container Startup Latency Comparison}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Fresh Image};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.32,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {3,420 ms};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {EFS Mount};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.27,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {890 ms};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Warm Cache};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (1.64,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {210 ms};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.68in}{\scriptsize\bfseries\color{prMuted} Pranav Joshi \textperiodcentered{} Principal Infrastructure Engineer \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Teal Cloud & Infrastructure Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{0F766E}\n\\definecolor{prSoft}{HTML}{F0FDFA}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);\n  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  {\\scriptsize\\bfseries\\color{prAccent} CLOUD NATIVE RELIABILITY SUMMIT} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Zero-Downtime Multi-Region Container Sandboxes} \\\\[4pt]\n  {\\small\\color{prMuted} Cutting Container Cold Starts 16x with Pre-Warmed Overlay Layers}\n\\end{minipage}\n\n\\vspace{0.22in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 210 ms}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Warm Compile Cold-Start}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 0 MB}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Runtime Bundle Egress}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 45\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Cluster Compute Savings}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Container Optimization Tactics}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Bake compiler format caches cleanly at Docker build time via --untrusted warmup.}\n    \\item {\\footnotesize\\color{prInk} Run unprivileged rootless tempdirs per compile request with 30s hard kill bounds.}\n    \\item {\\footnotesize\\color{prInk} Serve cached binary template PDFs directly from in-memory ETag buffers.}\n    \\item {\\footnotesize\\color{prInk} Isolate bursty uploads cleanly with user-scoped sliding-window rate limiters.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Container Startup Latency Comparison}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Fresh Image};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.32,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {3,420 ms};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {EFS Mount};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.27,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {890 ms};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Warm Cache};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (1.64,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {210 ms};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.68in}{\\scriptsize\\bfseries\\color{prMuted} Pranav Joshi \\textperiodcentered{} Principal Infrastructure Engineer \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);\n  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  {\\scriptsize\\bfseries\\color{prAccent} CLOUD NATIVE RELIABILITY SUMMIT \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Sandboxed Compile Pipeline Architecture} \\\\[3pt]\n  {\\small\\color{prMuted} Defense-in-depth container execution without sacrificing response speed}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Sanitize Path};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {mkdtemp Dir};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Tectonic -C};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Stream Base64};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Eliminating live package downloads stabilizes sandboxed reliability completely.}\n      \\item {\\small\\color{prInk} Automatic finally workspace cleanup prevents ephemeral disk bloat.}\n      \\item {\\small\\color{prInk} Single-stage Debian bookworm-slim image stays compact and auditable.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.68in}{\\scriptsize\\bfseries\\color{prMuted} Pranav Joshi \\textperiodcentered{} Principal Infrastructure Engineer \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
  '#0F766E',
  '#F0FDFA',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-swiss-minimal-deck',
  'Minimal Swiss Design Studio Deck',
  'High-contrast monochrome Swiss typographic 16:9 slide format with bold typographic proportions.',
  'Presentation • Design Minimal',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Minimal Swiss Design Studio Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{171D16}
\definecolor{prSoft}{HTML}{F4F4F5}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[white] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-0.14in]current page.north east);
  \fill[prSoft] ([yshift=-1.18in]current page.north west) rectangle ([yshift=-1.21in]current page.north east);
\end{tikzpicture}
\vspace*{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{prAccent} SWISS GRAPHIC DESIGN SYSTEM REVIEW} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{prInk} Functional Simplicity in Complex Tools} \\[4pt]
  {\small\color{prMuted} How strict typographic grids organize multi-file IDEs and data tables effortlessly}
\end{minipage}

\vspace{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 4 Tokens}\\[2pt]{\footnotesize\bfseries\color{prInk} Core Surface Elevations}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 1.414}\\[2pt]{\footnotesize\bfseries\color{prInk} A4 Proportional Discipline}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} AAA}\\[2pt]{\footnotesize\bfseries\color{prInk} WCAG Text Contrast Floor}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Design Rules Applied}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Eliminate heavy decorative drop shadows; use clean hairline dividers and padding.}
    \item {\footnotesize\color{prInk} Reserve emerald accents strictly for primary workflow calls-to-action.}
    \item {\footnotesize\color{prInk} Keep tabular numbers strictly monospaced across ATS and financial columns.}
    \item {\footnotesize\color{prInk} Deliver zero-flash dark mode palettes preserving comfortable eye contrast.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Usability Task Time (Seconds)}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Cluttered Toolbar};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.15,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {54 s};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Card Bento Grid};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.42,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {31 s};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Editorial Rail};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (1.84,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {14 s};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Rohan Kapoor \textperiodcentered{} Staff Product Designer \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Minimal Swiss Design Studio Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{171D16}\n\\definecolor{prSoft}{HTML}{F4F4F5}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[white] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-0.14in]current page.north east);\n  \\fill[prSoft] ([yshift=-1.18in]current page.north west) rectangle ([yshift=-1.21in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{prAccent} SWISS GRAPHIC DESIGN SYSTEM REVIEW} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Functional Simplicity in Complex Tools} \\\\[4pt]\n  {\\small\\color{prMuted} How strict typographic grids organize multi-file IDEs and data tables effortlessly}\n\\end{minipage}\n\n\\vspace{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 4 Tokens}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Core Surface Elevations}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 1.414}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} A4 Proportional Discipline}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} AAA}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} WCAG Text Contrast Floor}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Design Rules Applied}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Eliminate heavy decorative drop shadows; use clean hairline dividers and padding.}\n    \\item {\\footnotesize\\color{prInk} Reserve emerald accents strictly for primary workflow calls-to-action.}\n    \\item {\\footnotesize\\color{prInk} Keep tabular numbers strictly monospaced across ATS and financial columns.}\n    \\item {\\footnotesize\\color{prInk} Deliver zero-flash dark mode palettes preserving comfortable eye contrast.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Usability Task Time (Seconds)}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Cluttered Toolbar};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.15,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {54 s};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Card Bento Grid};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.42,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {31 s};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Editorial Rail};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (1.84,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {14 s};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Rohan Kapoor \\textperiodcentered{} Staff Product Designer \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[white] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-0.14in]current page.north east);\n  \\fill[prSoft] ([yshift=-1.18in]current page.north west) rectangle ([yshift=-1.21in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{prAccent} SWISS GRAPHIC DESIGN SYSTEM REVIEW \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Modular Grid Layout Composition} \\\\[3pt]\n  {\\small\\color{prMuted} Aligning code trees, tabs, and live A4 canvases on shared baselines}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Type Scale};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Grid Gutter};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Token Theme};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Fluid Canvas};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Whitespace creates immediate visual breathing room around dense technical inputs.}\n      \\item {\\small\\color{prInk} Consistent keyboard focus outlines benefit both keyboard pros and screen readers.}\n      \\item {\\small\\color{prInk} Fewer competing chrome controls boost primary task completion dramatically.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Rohan Kapoor \\textperiodcentered{} Staff Product Designer \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
  '#171D16',
  '#F4F4F5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-violet-research-spotlight',
  'Violet Conference Paper Spotlight',
  'Violet 16:9 oral conference presentation summarizing hypothesis, ablations, and takeaways cleanly.',
  'Presentation • Research Talk',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Violet Conference Paper Spotlight
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{6D28D9}
\definecolor{prSoft}{HTML}{F5F3FF}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);
  \fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);
\end{tikzpicture}
\vspace*{0.26in}
\noindent\hspace*{0.68in}\begin{minipage}{8.45in}
  {\scriptsize\bfseries\color{prAccent} ACL / NEURIPS ORAL SPOTLIGHT • 12-MINUTE TALK} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{prInk} Reciprocal Token Routing for 128k Contexts} \\[4pt]
  {\small\color{prMuted} Solving Expert Collapse in Long-Horizon Sparse Transformers}
\end{minipage}

\vspace{0.22in}
\noindent\hspace*{0.68in}\begin{minipage}{8.45in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} +11.2\%}\\[2pt]{\footnotesize\bfseries\color{prInk} LongBench Multi-Hop Lift}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 128k}\\[2pt]{\footnotesize\bfseries\color{prInk} Stable Context Window}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} <2\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Sinkhorn Compute Overhead}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Spotlight Insights}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Standard top-k softmax collapses onto <20\% of experts past 64k sequence lengths.}
    \item {\footnotesize\color{prInk} Damped Sinkhorn column normalization restores entropy across every layer.}
    \item {\footnotesize\color{prInk} Zero token dropping eliminates information loss on critical retrieval needles.}
    \item {\footnotesize\color{prInk} Compatible cleanly with FlashAttention-3 kernels and existing pretrained models.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} 128k Long-Context Accuracy}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Dense 24B};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.74,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {68.4\%};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Aux-Loss MoE};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.83,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {71.9\%};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {RTR-MoE (Ours)};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.11,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {79.6\%};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.68in}{\scriptsize\bfseries\color{prMuted} Zoya Khan \textperiodcentered{} Foundation Models Lab \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Violet Conference Paper Spotlight\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{6D28D9}\n\\definecolor{prSoft}{HTML}{F5F3FF}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);\n  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  {\\scriptsize\\bfseries\\color{prAccent} ACL / NEURIPS ORAL SPOTLIGHT • 12-MINUTE TALK} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Reciprocal Token Routing for 128k Contexts} \\\\[4pt]\n  {\\small\\color{prMuted} Solving Expert Collapse in Long-Horizon Sparse Transformers}\n\\end{minipage}\n\n\\vspace{0.22in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} +11.2\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} LongBench Multi-Hop Lift}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 128k}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Stable Context Window}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} <2\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Sinkhorn Compute Overhead}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Spotlight Insights}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Standard top-k softmax collapses onto <20\\% of experts past 64k sequence lengths.}\n    \\item {\\footnotesize\\color{prInk} Damped Sinkhorn column normalization restores entropy across every layer.}\n    \\item {\\footnotesize\\color{prInk} Zero token dropping eliminates information loss on critical retrieval needles.}\n    \\item {\\footnotesize\\color{prInk} Compatible cleanly with FlashAttention-3 kernels and existing pretrained models.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} 128k Long-Context Accuracy}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Dense 24B};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.74,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {68.4\\%};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Aux-Loss MoE};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.83,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {71.9\\%};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {RTR-MoE (Ours)};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.11,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {79.6\\%};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.68in}{\\scriptsize\\bfseries\\color{prMuted} Zoya Khan \\textperiodcentered{} Foundation Models Lab \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);\n  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  {\\scriptsize\\bfseries\\color{prAccent} ACL / NEURIPS ORAL SPOTLIGHT • 12-MINUTE TALK \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Ablation Study \\& Open Checkpoint Release} \\\\[3pt]\n  {\\small\\color{prMuted} Consistent empirical gains across GSM8K, LongBench \\& Code Retrieval}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {128k Tokens};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Router Logits};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {RTR Balance};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Expert Dispatch};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Simple Sinkhorn re-weighting stabilizes long-context extrapolation reliably.}\n      \\item {\\small\\color{prInk} Outperforms dense baselines at less than half active inference FLOPs per token.}\n      \\item {\\small\\color{prInk} Checkpoints and evaluation scripts released under MIT license.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.68in}{\\scriptsize\\bfseries\\color{prMuted} Zoya Khan \\textperiodcentered{} Foundation Models Lab \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-royal-product-roadmap',
  'Royal Blue Product Launch Deck',
  'Royal blue 16:9 product strategy & roadmap presentation with milestone visuals and adoption metrics.',
  'Presentation • Roadmap',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Royal Blue Product Launch Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{1D4ED8}
\definecolor{prSoft}{HTML}{EFF6FF}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);
\end{tikzpicture}
\vspace*{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} 2026--2027 PRODUCT LAUNCH \& ROADMAP BRIEFING} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Unified Authoring Studio: H2 Product Releases} \\[4pt]
  {\small\color{white!85} Expanding from Career Resumes to Full Academic \& Technical Publishing}
\end{minipage}

\vspace{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 60 New}\\[2pt]{\footnotesize\bfseries\color{prInk} Paper / Book / Deck Bundles}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 100\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Voice Control Coverage}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 4.9/5}\\[2pt]{\footnotesize\bfseries\color{prInk} Beta User Satisfaction}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} H2 Launch Highlights}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} 15 IEEE/ACM/Nature Research Paper templates ready out-of-the-box with .bib support.}
    \item {\footnotesize\color{prInk} 15 Book \& Monograph templates plus 15 Academic Dissertation \& Lab suites.}
    \item {\footnotesize\color{prInk} 15 native 16:9 LaTeX Presentation decks compiling crisp widescreen PDFs.}
    \item {\footnotesize\color{prInk} Stretchable Copilot panel with live Froggie branding across all workspace routes.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} User Feature Adoption Forecast}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Resumes/CLs};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.20,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {18,200};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Papers/Academic};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.74,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {11,400};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Presentations};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (2.50,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {8,900};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Neha Choudhary \textperiodcentered{} Head of Product \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Royal Blue Product Launch Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{1D4ED8}\n\\definecolor{prSoft}{HTML}{EFF6FF}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} 2026--2027 PRODUCT LAUNCH \\& ROADMAP BRIEFING} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Unified Authoring Studio: H2 Product Releases} \\\\[4pt]\n  {\\small\\color{white!85} Expanding from Career Resumes to Full Academic \\& Technical Publishing}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 60 New}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Paper / Book / Deck Bundles}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 100\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Voice Control Coverage}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 4.9/5}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Beta User Satisfaction}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} H2 Launch Highlights}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} 15 IEEE/ACM/Nature Research Paper templates ready out-of-the-box with .bib support.}\n    \\item {\\footnotesize\\color{prInk} 15 Book \\& Monograph templates plus 15 Academic Dissertation \\& Lab suites.}\n    \\item {\\footnotesize\\color{prInk} 15 native 16:9 LaTeX Presentation decks compiling crisp widescreen PDFs.}\n    \\item {\\footnotesize\\color{prInk} Stretchable Copilot panel with live Froggie branding across all workspace routes.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} User Feature Adoption Forecast}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Resumes/CLs};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.20,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {18,200};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Papers/Academic};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.74,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {11,400};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Presentations};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (2.50,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {8,900};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Neha Choudhary \\textperiodcentered{} Head of Product \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} 2026--2027 PRODUCT LAUNCH \\& ROADMAP BRIEFING \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} H1--H2 Quarterly Rollout Architecture} \\\\[3pt]\n  {\\small\\color{white!85} Phased engineering delivery from core engine to university partnerships}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Core Studio};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Voice Copilot};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {60 New Bundles};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Team Collab};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Q1: Hardened auth, real Tectonic PDF engine \\& multi-file Overleaf ZIP importer.}\n      \\item {\\small\\color{prInk} Q2: Hybrid RAG Copilot + Whisper Hinglish automation across all 7 routes.}\n      \\item {\\small\\color{prInk} Q3--Q4: Multi-domain academic template ecosystem \\& campus licensing.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Neha Choudhary \\textperiodcentered{} Head of Product \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-forest-university-lecture',
  'University CS Lecture Deck',
  'Deep forest green academic lecture slides featuring formal definitions, theorems, and worked complexity bars.',
  'Presentation • Lecture Slides',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: University CS Lecture Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{065F46}
\definecolor{prSoft}{HTML}{ECFDF5}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);
\end{tikzpicture}
\vspace*{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} CS-304 ALGORITHMS LECTURE 07 • GRADUATE/UNDERGRAD} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Amortized Complexity \& Potential Functions} \\[4pt]
  {\small\color{white!85} How Expensive Occasional Rebuilds Maintain O(1) Average Step Costs}
\end{minipage}

\vspace{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} O(1)}\\[2pt]{\footnotesize\bfseries\color{prInk} Amortized Dynamic Array Push}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} O(alpha(n))}\\[2pt]{\footnotesize\bfseries\color{prInk} Disjoint-Set Union-Find}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} Phi >= 0}\\[2pt]{\footnotesize\bfseries\color{prInk} Non-Negative Potential Guard}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Key Lecture Theorems}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Worst-case analysis overestimates sequence runtime when bursts are rare.}
    \item {\footnotesize\color{prInk} Aggregate method divides total sequence work cleanly over n operations.}
    \item {\footnotesize\color{prInk} Accounting method banks excess credits on cheap ops to pay future rebuilds.}
    \item {\footnotesize\color{prInk} Potential Phi(D\_i) generalizes credit to arbitrary structural transformations.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Amortized vs. Naive Copy Operations (n=1024)}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Fixed Growth (+10)};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.24,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {52,000 copies};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Linear (+64)};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.25,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {8,192 copies};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {2x Doubling};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (1.63,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {1,023 copies};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Prof. Arvind Narayanan \textperiodcentered{} Dept. of Computer Science \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: University CS Lecture Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{065F46}\n\\definecolor{prSoft}{HTML}{ECFDF5}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} CS-304 ALGORITHMS LECTURE 07 • GRADUATE/UNDERGRAD} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Amortized Complexity \\& Potential Functions} \\\\[4pt]\n  {\\small\\color{white!85} How Expensive Occasional Rebuilds Maintain O(1) Average Step Costs}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} O(1)}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Amortized Dynamic Array Push}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} O(alpha(n))}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Disjoint-Set Union-Find}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} Phi >= 0}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Non-Negative Potential Guard}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Key Lecture Theorems}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Worst-case analysis overestimates sequence runtime when bursts are rare.}\n    \\item {\\footnotesize\\color{prInk} Aggregate method divides total sequence work cleanly over n operations.}\n    \\item {\\footnotesize\\color{prInk} Accounting method banks excess credits on cheap ops to pay future rebuilds.}\n    \\item {\\footnotesize\\color{prInk} Potential Phi(D\\_i) generalizes credit to arbitrary structural transformations.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Amortized vs. Naive Copy Operations (n=1024)}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Fixed Growth (+10)};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.24,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {52,000 copies};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Linear (+64)};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.25,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {8,192 copies};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {2x Doubling};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (1.63,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {1,023 copies};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Prof. Arvind Narayanan \\textperiodcentered{} Dept. of Computer Science \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} CS-304 ALGORITHMS LECTURE 07 • GRADUATE/UNDERGRAD \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Worked Example: Dynamic Table Doubling Proof} \\\\[3pt]\n  {\\small\\color{white!85} Defining Phi(T) = 2 \\textperiodcentered{} size(T) - cap(T) step-by-step}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Insert (c=1)};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Buffer Half};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Hit Full Cap};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {2x Copy (Phi -> 0)};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Right before expansion, size equals cap, storing exact potential credit Phi = n.}\n      \\item {\\small\\color{prInk} Expansion consumes all stored potential Phi cleanly, paying off the n copy steps.}\n      \\item {\\small\\color{prInk} Practice Problem: Prove Phi holds when shrinking only below 25\\% capacity!}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Prof. Arvind Narayanan \\textperiodcentered{} Dept. of Computer Science \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
  '#065F46',
  '#ECFDF5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-rose-security-briefing',
  'Zero-Trust Security Audit Briefing',
  'Deep rose CISO security briefing slide deck with risk breakdown bars, defenses, and audit metrics.',
  'Presentation • Security',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Zero-Trust Security Audit Briefing
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{BE123C}
\definecolor{prSoft}{HTML}{FFF1F2}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);
\end{tikzpicture}
\vspace*{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{white!80} QUARTERLY APPLICATION SECURITY \& CISO AUDIT} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{white} Hardening Auth, Compilers \& Multi-Tenant RAG} \\[4pt]
  {\small\color{white!85} Zero-Critical-Findings Report Across Penetration \& Attack Simulations}
\end{minipage}

\vspace{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 99.4\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Stuffing Waves Blocked}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 0}\\[2pt]{\footnotesize\bfseries\color{prInk} Critical / High Open CVEs}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 100\%}\\[2pt]{\footnotesize\bfseries\color{prInk} RLS Table Coverage}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Implemented Security Controls}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Atomic 3-bucket Postgres lockout stops credential stuffing + distributed brute force.}
    \item {\footnotesize\color{prInk} Turnstile bot gates trigger seamlessly after 4 failed login checks per bucket.}
    \item {\footnotesize\color{prInk} Custom ZIP/PDF magic-byte guards reject oversized archives and dot-dot traversals.}
    \item {\footnotesize\color{prInk} Subprocess TeX compiles execute isolated without shell escapes or network abuse.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Vulnerability Closure Velocity (Q1--Q3)}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Critical};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (1.63,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {0 Open};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Medium};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (1.72,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {2 Tracked};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Mitigated SLA};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.32,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {98.5\% <24h};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Tanvi Deshpande \textperiodcentered{} Staff Application Security Lead \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Zero-Trust Security Audit Briefing\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{BE123C}\n\\definecolor{prSoft}{HTML}{FFF1F2}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} QUARTERLY APPLICATION SECURITY \\& CISO AUDIT} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Hardening Auth, Compilers \\& Multi-Tenant RAG} \\\\[4pt]\n  {\\small\\color{white!85} Zero-Critical-Findings Report Across Penetration \\& Attack Simulations}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 99.4\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Stuffing Waves Blocked}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 0}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Critical / High Open CVEs}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 100\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} RLS Table Coverage}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Implemented Security Controls}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Atomic 3-bucket Postgres lockout stops credential stuffing + distributed brute force.}\n    \\item {\\footnotesize\\color{prInk} Turnstile bot gates trigger seamlessly after 4 failed login checks per bucket.}\n    \\item {\\footnotesize\\color{prInk} Custom ZIP/PDF magic-byte guards reject oversized archives and dot-dot traversals.}\n    \\item {\\footnotesize\\color{prInk} Subprocess TeX compiles execute isolated without shell escapes or network abuse.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Vulnerability Closure Velocity (Q1--Q3)}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Critical};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (1.63,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {0 Open};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Medium};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (1.72,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {2 Tracked};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Mitigated SLA};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.32,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {98.5\\% <24h};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Tanvi Deshpande \\textperiodcentered{} Staff Application Security Lead \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{white!80} QUARTERLY APPLICATION SECURITY \\& CISO AUDIT \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} Defense-in-Depth Architecture Layers} \\\\[3pt]\n  {\\small\\color{white!85} Every boundary validates schemas, origins, and tenant ownership independently}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Helmet/CORS};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Turnstile/RPC};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Zod + MagicBytes};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Postgres RLS};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Never rely on frontend auth checks alone; enforce strict JWT + RLS everywhere.}\n      \\item {\\small\\color{prInk} Destructive Copilot tool paths require secondary confirmation signatures.}\n      \\item {\\small\\color{prInk} Audit logs capture login anomalies with client IP metadata continuously.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Tanvi Deshpande \\textperiodcentered{} Staff Application Security Lead \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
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
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-terracotta-design-critique',
  'Design System & UX Critique Deck',
  'Terracotta design critique slide format showcasing UX audit scores, ergonomics, and polish takeaways.',
  'Presentation • UX Design',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Design System & UX Critique Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{C2410C}
\definecolor{prSoft}{HTML}{FFF7ED}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[white] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([yshift=-0.14in]current page.north east);
  \fill[prSoft] ([yshift=-1.18in]current page.north west) rectangle ([yshift=-1.21in]current page.north east);
\end{tikzpicture}
\vspace*{0.26in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
  {\scriptsize\bfseries\color{prAccent} PRODUCT UX CRITIQUE \& DESIGN AUDIT \#14} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{prInk} Streamlining Multi-Document Workflows} \\[4pt]
  {\small\color{prMuted} Cutting Navigation Clicks Across Studio, Templates \& Job Tracker}
\end{minipage}

\vspace{0.22in}
\noindent\hspace*{0.45in}\begin{minipage}{8.70in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} -48\%}\\[2pt]{\footnotesize\bfseries\color{prInk} Clicks to Launch Project}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 4.8 / 5}\\[2pt]{\footnotesize\bfseries\color{prInk} Template Clarity Score}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 120 Hz}\\[2pt]{\footnotesize\bfseries\color{prInk} Smooth Split Drag Motion}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} UX Audit Improvements}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} Replaced buried dropdown wizards with visual live-rendered template galleries.}
    \item {\footnotesize\color{prInk} Centered active document filename cleanly inside minimal editorial top toolbar.}
    \item {\footnotesize\color{prInk} Added stretchable AI Copilot corner grips so users read wide tables comfortably.}
    \item {\footnotesize\color{prInk} Eliminated jarring loader flashes by guarding minimum smooth overlay durations.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} User Delight Benchmark Post-Redesign}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Onboarding Flow};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.17,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {89\% CSAT};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {LaTeX Studio};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (3.28,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {94\% CSAT};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Job Scheduler};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.22,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {91\% CSAT};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.45in}{\scriptsize\bfseries\color{prMuted} Karan Mehta \textperiodcentered{} Senior Product Designer \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Design System & UX Critique Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{C2410C}\n\\definecolor{prSoft}{HTML}{FFF7ED}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[white] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-0.14in]current page.north east);\n  \\fill[prSoft] ([yshift=-1.18in]current page.north west) rectangle ([yshift=-1.21in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{prAccent} PRODUCT UX CRITIQUE \\& DESIGN AUDIT \\#14} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Streamlining Multi-Document Workflows} \\\\[4pt]\n  {\\small\\color{prMuted} Cutting Navigation Clicks Across Studio, Templates \\& Job Tracker}\n\\end{minipage}\n\n\\vspace{0.22in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} -48\\%}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Clicks to Launch Project}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 4.8 / 5}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Template Clarity Score}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 120 Hz}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Smooth Split Drag Motion}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} UX Audit Improvements}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} Replaced buried dropdown wizards with visual live-rendered template galleries.}\n    \\item {\\footnotesize\\color{prInk} Centered active document filename cleanly inside minimal editorial top toolbar.}\n    \\item {\\footnotesize\\color{prInk} Added stretchable AI Copilot corner grips so users read wide tables comfortably.}\n    \\item {\\footnotesize\\color{prInk} Eliminated jarring loader flashes by guarding minimum smooth overlay durations.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} User Delight Benchmark Post-Redesign}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Onboarding Flow};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (3.17,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {89\\% CSAT};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {LaTeX Studio};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (3.28,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {94\\% CSAT};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Job Scheduler};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.22,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {91\\% CSAT};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Karan Mehta \\textperiodcentered{} Senior Product Designer \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[white] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([yshift=-0.14in]current page.north east);\n  \\fill[prSoft] ([yshift=-1.18in]current page.north west) rectangle ([yshift=-1.21in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  {\\scriptsize\\bfseries\\color{prAccent} PRODUCT UX CRITIQUE \\& DESIGN AUDIT \\#14 \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Interaction Polish \\& Responsive Ergonomics} \\\\[3pt]\n  {\\small\\color{prMuted} Seamless transitions between desktop multi-pane studio and mobile tabs}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.45in}\\begin{minipage}{8.70in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {Discover};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Choose Grid};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Edit Live PDF};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Export Ready};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Every primary document kind uses appropriate canvas ratio (A4 vs. 16:9 slide).}\n      \\item {\\small\\color{prInk} Inline confirmation pills avoid destructive modal fatigue while preventing mistakes.}\n      \\item {\\small\\color{prInk} Micro-feedback toasts confirm background autosaves quietly.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.45in}{\\scriptsize\\bfseries\\color{prMuted} Karan Mehta \\textperiodcentered{} Senior Product Designer \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
  '#C2410C',
  '#FFF7ED',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'pr-ocean-data-analytics',
  'Ocean Data Engineering & BI Deck',
  'Ocean cyan 16:9 analytics and data engineering presentation highlighting ETL throughput and metrics.',
  'Presentation • Data/Analytics',
  'presentation',
  null,
  '% Froggie 16:9 Presentation Deck Template: Ocean Data Engineering & BI Deck
\documentclass[10pt]{article}
\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}
\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}

\definecolor{prAccent}{HTML}{0E7490}
\definecolor{prSoft}{HTML}{ECFEFF}
\definecolor{prInk}{HTML}{171D16}
\definecolor{prMuted}{HTML}{475569}
\definecolor{prDarkBg}{HTML}{0F172A}
\definecolor{prDarkCard}{HTML}{1E293B}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[prSoft] (current page.south west) rectangle (current page.north east);
  \fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);
  \fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);
\end{tikzpicture}
\vspace*{0.26in}
\noindent\hspace*{0.68in}\begin{minipage}{8.45in}
  {\scriptsize\bfseries\color{prAccent} DATA PLATFORM \& REAL-TIME ANALYTICS REVIEW} \\[4pt]
  {\fontsize{17}{21}\selectfont\sffamily\color{prInk} Unified Practice \& Readiness Telemetry Engine} \\[4pt]
  {\small\color{prMuted} Tracking 365-Day Streaks, ATS Score Progression \& Interview Mastery}
\end{minipage}

\vspace{0.22in}
\noindent\hspace*{0.68in}\begin{minipage}{8.45in}
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 1.2M}\\[2pt]{\footnotesize\bfseries\color{prInk} Daily Practice Events Logged}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} 365-Day}\\[2pt]{\footnotesize\bfseries\color{prInk} Real-Time Streak Heatmaps}\end{tcolorbox}\end{minipage}\hfill
\begin{minipage}[t]{0.31\textwidth}\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\fontsize{17}{20}\selectfont\sffamily\color{prAccent} <18 ms}\\[2pt]{\footnotesize\bfseries\color{prInk} Dashboard Aggregate P95}\end{tcolorbox}\end{minipage}
  \vspace{0.14in}
  \begin{minipage}[t]{0.49\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Telemetry Pipeline Design}]
  \begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]
    \item {\footnotesize\color{prInk} UTC-normalized daily activity buckets prevent timezone midnight streak resets.}
    \item {\footnotesize\color{prInk} Materialized snapshot API combines ATS deltas, job rounds, and interview scores.}
    \item {\footnotesize\color{prInk} Async RAG indexing keeps usage analytics writes strictly off critical request paths.}
    \item {\footnotesize\color{prInk} Automated chart rendering surfaces weak interview topics directly into practice goals.}
  \end{itemize}
\end{tcolorbox}
  \end{minipage}\hfill
  \begin{minipage}[t]{0.48\textwidth}
\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\footnotesize\bfseries\color{white} Candidate Interview Score Progression}]
  \begin{tikzpicture}[scale=1]
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,1.2200000000000002) {Week 1 Mock};
    \fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);
    \fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.54,1.36);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,1.2200000000000002) {58\% Avg};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.68) {Week 3 Mock};
    \fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);
    \fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.91,0.8200000000000001);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.68) {76\% Avg};
    \node[anchor=west,font=\scriptsize\bfseries,text=prInk] at (0,0.14) {Week 6 Final};
    \fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);
    \fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.24,0.28);
    \node[anchor=west,font=\scriptsize\bfseries,text=prAccent] at (3.47,0.14) {92\% Avg};
  \end{tikzpicture}
\end{tcolorbox}
  \end{minipage}
\end{minipage}

\vfill
\noindent\hspace*{0.68in}{\scriptsize\bfseries\color{prMuted} Ishita Banerjee \textperiodcentered{} Staff Data Engineer \hfill Slide 1 / 2}
\vspace*{0.18in}
\input{slides/slide-02.tex}
\end{document}',
  '[{"path":"main.tex","content":"% Froggie 16:9 Presentation Deck Template: Ocean Data Engineering & BI Deck\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}\n\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}\n\n\\definecolor{prAccent}{HTML}{0E7490}\n\\definecolor{prSoft}{HTML}{ECFEFF}\n\\definecolor{prInk}{HTML}{171D16}\n\\definecolor{prMuted}{HTML}{475569}\n\\definecolor{prDarkBg}{HTML}{0F172A}\n\\definecolor{prDarkCard}{HTML}{1E293B}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);\n  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  {\\scriptsize\\bfseries\\color{prAccent} DATA PLATFORM \\& REAL-TIME ANALYTICS REVIEW} \\\\[4pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Unified Practice \\& Readiness Telemetry Engine} \\\\[4pt]\n  {\\small\\color{prMuted} Tracking 365-Day Streaks, ATS Score Progression \\& Interview Mastery}\n\\end{minipage}\n\n\\vspace{0.22in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 1.2M}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Daily Practice Events Logged}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} 365-Day}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Real-Time Streak Heatmaps}\\end{tcolorbox}\\end{minipage}\\hfill\n\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} <18 ms}\\\\[2pt]{\\footnotesize\\bfseries\\color{prInk} Dashboard Aggregate P95}\\end{tcolorbox}\\end{minipage}\n  \\vspace{0.14in}\n  \\begin{minipage}[t]{0.49\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Telemetry Pipeline Design}]\n  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]\n    \\item {\\footnotesize\\color{prInk} UTC-normalized daily activity buckets prevent timezone midnight streak resets.}\n    \\item {\\footnotesize\\color{prInk} Materialized snapshot API combines ATS deltas, job rounds, and interview scores.}\n    \\item {\\footnotesize\\color{prInk} Async RAG indexing keeps usage analytics writes strictly off critical request paths.}\n    \\item {\\footnotesize\\color{prInk} Automated chart rendering surfaces weak interview topics directly into practice goals.}\n  \\end{itemize}\n\\end{tcolorbox}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[t]{0.48\\textwidth}\n\\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} Candidate Interview Score Progression}]\n  \\begin{tikzpicture}[scale=1]\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,1.2200000000000002) {Week 1 Mock};\n    \\fill[prSoft, rounded corners=2pt] (1.35,1.08) rectangle (3.40,1.36);\n    \\fill[prAccent, rounded corners=2pt] (1.35,1.08) rectangle (2.54,1.36);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,1.2200000000000002) {58\\% Avg};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.68) {Week 3 Mock};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0.54) rectangle (3.40,0.8200000000000001);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0.54) rectangle (2.91,0.8200000000000001);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.68) {76\\% Avg};\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prInk] at (0,0.14) {Week 6 Final};\n    \\fill[prSoft, rounded corners=2pt] (1.35,0) rectangle (3.40,0.28);\n    \\fill[prAccent, rounded corners=2pt] (1.35,0) rectangle (3.24,0.28);\n    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (3.47,0.14) {92\\% Avg};\n  \\end{tikzpicture}\n\\end{tcolorbox}\n  \\end{minipage}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.68in}{\\scriptsize\\bfseries\\color{prMuted} Ishita Banerjee \\textperiodcentered{} Staff Data Engineer \\hfill Slide 1 / 2}\n\\vspace*{0.18in}\n\\input{slides/slide-02.tex}\n\\end{document}"},{"path":"slides/slide-02.tex","content":"% Slide 2 Modular Content\n\\clearpage\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[prSoft] (current page.south west) rectangle (current page.north east);\n  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);\n  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);\n\\end{tikzpicture}\n\\vspace*{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  {\\scriptsize\\bfseries\\color{prAccent} DATA PLATFORM \\& REAL-TIME ANALYTICS REVIEW \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]\n  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{prInk} Analytical Aggregation \\& Storage Topology} \\\\[3pt]\n  {\\small\\color{prMuted} Clean SQL aggregations pairing operational Postgres tables with vector memory}\n\\end{minipage}\n\n\\vspace{0.26in}\n\\noindent\\hspace*{0.68in}\\begin{minipage}{8.45in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]\n    \\begin{center}\n    \\begin{tikzpicture}[scale=0.88, transform shape]\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {User Events};\n      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {Daily Upsert};\n      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {Growth Snap};\n      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {Visual Trends};\n      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);\n      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);\n      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);\n    \\end{tikzpicture}\n    \\end{center}\n  \\end{tcolorbox}\n  \\vspace{0.14in}\n  \\begin{tcolorbox}[colback=white,colframe=prAccent!35,boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]\n    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]\n      \\item {\\small\\color{prInk} Idempotent daily log counters count resume edits, ATS checks, and interviews fairly.}\n      \\item {\\small\\color{prInk} Expose clean readiness progression deltas rather than raw noisy event dumps.}\n      \\item {\\small\\color{prInk} Link analytics directly to next-step practice recommendations.}\n    \\end{itemize}\n  \\end{tcolorbox}\n\\end{minipage}\n\n\\vfill\n\\noindent\\hspace*{0.68in}{\\scriptsize\\bfseries\\color{prMuted} Ishita Banerjee \\textperiodcentered{} Staff Data Engineer \\hfill Slide 2 / 2}\n\\vspace*{0.18in}"}]'::jsonb,
  'main.tex',
  '["slides"]'::jsonb,
  '#0E7490',
  '#ECFEFF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ct-emerald-excellence',
  'Emerald Gold Excellence Certificate',
  'Landscape A4 certificate of achievement with emerald-gold double border, official seal badge, and dual signatories.',
  'Certificate • Award',
  'certificate',
  null,
  '% Froggie Certificate Template: Emerald Gold Excellence Certificate
\documentclass[10pt]{article}
\usepackage[paperwidth=11.69in,paperheight=8.27in,margin=0.45in]{geometry}
\usepackage{tcolorbox,tikz,xcolor}

\definecolor{ctAccent}{HTML}{047857}
\definecolor{ctSoft}{HTML}{ECFDF5}
\definecolor{ctGold}{HTML}{B45309}
\definecolor{ctInk}{HTML}{171D16}
\definecolor{ctMuted}{HTML}{475569}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[ctSoft!55] (current page.south west) rectangle (current page.north east);
  \fill[white] ([xshift=0.35in,yshift=0.35in]current page.south west) rectangle ([xshift=-0.35in,yshift=-0.35in]current page.north east);
  \draw[ctAccent, line width=3pt] ([xshift=0.35in,yshift=0.35in]current page.south west) rectangle ([xshift=-0.35in,yshift=-0.35in]current page.north east);
  \draw[ctGold, line width=1.1pt] ([xshift=0.47in,yshift=0.47in]current page.south west) rectangle ([xshift=-0.47in,yshift=-0.47in]current page.north east);
  \fill[ctAccent] (current page.north west) -- ([xshift=1.35in]current page.north west) -- ([yshift=-1.35in]current page.north west) -- cycle;
  \fill[ctGold!90] ([xshift=1.35in]current page.north west) -- ([xshift=1.52in]current page.north west) -- ([yshift=-1.52in]current page.north west) -- ([yshift=-1.35in]current page.north west) -- cycle;
  \fill[ctAccent] (current page.south east) -- ([xshift=-1.35in]current page.south east) -- ([yshift=1.35in]current page.south east) -- cycle;
  \fill[ctGold!90] ([xshift=-1.35in]current page.south east) -- ([xshift=-1.52in]current page.south east) -- ([yshift=1.52in]current page.south east) -- ([yshift=1.35in]current page.south east) -- cycle;
\end{tikzpicture}
\vspace*{0.22in}
\begin{center}
  {\footnotesize\bfseries\color{ctAccent} FROGGIE INSTITUTE OF ENGINEERING \& RESEARCH EXCELLENCE} \\[5pt]
  {\fontsize{17}{20}\selectfont\sffamily\color{ctInk} CERTIFICATE OF EXCELLENCE} \\[4pt]
  {\scriptsize\bfseries\color{ctGold} \rule{1.2in}{0.8pt} \hspace{6pt} OFFICIAL HONORS CITATION \hspace{6pt} \rule{1.2in}{0.8pt}}
\end{center}
\vspace{0.16in}
\input{sections/citation.tex}
\vfill
\begin{center}
\begin{minipage}{9.3in}
  \begin{minipage}[b]{0.33\textwidth}
    \begin{center}
      {\small\bfseries\color{ctInk} Dr. Ananya Deshmukh} \\[2pt]
      {\color{ctMuted}\rule{2.3in}{0.6pt}} \\[3pt]
      {\scriptsize\color{ctMuted} Dean of Engineering Programs} \\[2pt]
      {\scriptsize\bfseries\color{ctAccent} Issued: December 30, 2026}
    \end{center}
  \end{minipage}\hfill
  \begin{minipage}[b]{0.26\textwidth}
    \begin{center}
      \begin{tikzpicture}
        \fill[ctSoft] (0,0) circle (0.62in);
        \draw[ctGold, line width=1.6pt] (0,0) circle (0.62in);
        \draw[ctAccent, line width=0.9pt, dashed] (0,0) circle (0.50in);
        \node[align=center,font=\scriptsize\bfseries,text=ctAccent] at (0,0.06) {VERIFIED SEAL};
        \node[align=center,font=\tiny\bfseries,text=ctMuted] at (0,-0.22) {FRG-AWD-2026-841};
      \end{tikzpicture}
    \end{center}
  \end{minipage}\hfill
  \begin{minipage}[b]{0.33\textwidth}
    \begin{center}
      {\small\bfseries\color{ctInk} Vikramjit Rao} \\[2pt]
      {\color{ctMuted}\rule{2.3in}{0.6pt}} \\[3pt]
      {\scriptsize\color{ctMuted} Chair, Evaluation Committee} \\[2pt]
      {\scriptsize\bfseries\color{ctAccent} ID: FRG-AWD-2026-841}
    \end{center}
  \end{minipage}
\end{minipage}
\end{center}
\vspace*{0.42in}
\end{document}
',
  '[{"path":"main.tex","content":"% Froggie Certificate Template: Emerald Gold Excellence Certificate\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=11.69in,paperheight=8.27in,margin=0.45in]{geometry}\n\\usepackage{tcolorbox,tikz,xcolor}\n\n\\definecolor{ctAccent}{HTML}{047857}\n\\definecolor{ctSoft}{HTML}{ECFDF5}\n\\definecolor{ctGold}{HTML}{B45309}\n\\definecolor{ctInk}{HTML}{171D16}\n\\definecolor{ctMuted}{HTML}{475569}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[ctSoft!55] (current page.south west) rectangle (current page.north east);\n  \\fill[white] ([xshift=0.35in,yshift=0.35in]current page.south west) rectangle ([xshift=-0.35in,yshift=-0.35in]current page.north east);\n  \\draw[ctAccent, line width=3pt] ([xshift=0.35in,yshift=0.35in]current page.south west) rectangle ([xshift=-0.35in,yshift=-0.35in]current page.north east);\n  \\draw[ctGold, line width=1.1pt] ([xshift=0.47in,yshift=0.47in]current page.south west) rectangle ([xshift=-0.47in,yshift=-0.47in]current page.north east);\n  \\fill[ctAccent] (current page.north west) -- ([xshift=1.35in]current page.north west) -- ([yshift=-1.35in]current page.north west) -- cycle;\n  \\fill[ctGold!90] ([xshift=1.35in]current page.north west) -- ([xshift=1.52in]current page.north west) -- ([yshift=-1.52in]current page.north west) -- ([yshift=-1.35in]current page.north west) -- cycle;\n  \\fill[ctAccent] (current page.south east) -- ([xshift=-1.35in]current page.south east) -- ([yshift=1.35in]current page.south east) -- cycle;\n  \\fill[ctGold!90] ([xshift=-1.35in]current page.south east) -- ([xshift=-1.52in]current page.south east) -- ([yshift=1.52in]current page.south east) -- ([yshift=1.35in]current page.south east) -- cycle;\n\\end{tikzpicture}\n\\vspace*{0.22in}\n\\begin{center}\n  {\\footnotesize\\bfseries\\color{ctAccent} FROGGIE INSTITUTE OF ENGINEERING \\& RESEARCH EXCELLENCE} \\\\[5pt]\n  {\\fontsize{17}{20}\\selectfont\\sffamily\\color{ctInk} CERTIFICATE OF EXCELLENCE} \\\\[4pt]\n  {\\scriptsize\\bfseries\\color{ctGold} \\rule{1.2in}{0.8pt} \\hspace{6pt} OFFICIAL HONORS CITATION \\hspace{6pt} \\rule{1.2in}{0.8pt}}\n\\end{center}\n\\vspace{0.16in}\n\\input{sections/citation.tex}\n\\vfill\n\\begin{center}\n\\begin{minipage}{9.3in}\n  \\begin{minipage}[b]{0.33\\textwidth}\n    \\begin{center}\n      {\\small\\bfseries\\color{ctInk} Dr. Ananya Deshmukh} \\\\[2pt]\n      {\\color{ctMuted}\\rule{2.3in}{0.6pt}} \\\\[3pt]\n      {\\scriptsize\\color{ctMuted} Dean of Engineering Programs} \\\\[2pt]\n      {\\scriptsize\\bfseries\\color{ctAccent} Issued: December 30, 2026}\n    \\end{center}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[b]{0.26\\textwidth}\n    \\begin{center}\n      \\begin{tikzpicture}\n        \\fill[ctSoft] (0,0) circle (0.62in);\n        \\draw[ctGold, line width=1.6pt] (0,0) circle (0.62in);\n        \\draw[ctAccent, line width=0.9pt, dashed] (0,0) circle (0.50in);\n        \\node[align=center,font=\\scriptsize\\bfseries,text=ctAccent] at (0,0.06) {VERIFIED SEAL};\n        \\node[align=center,font=\\tiny\\bfseries,text=ctMuted] at (0,-0.22) {FRG-AWD-2026-841};\n      \\end{tikzpicture}\n    \\end{center}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[b]{0.33\\textwidth}\n    \\begin{center}\n      {\\small\\bfseries\\color{ctInk} Vikramjit Rao} \\\\[2pt]\n      {\\color{ctMuted}\\rule{2.3in}{0.6pt}} \\\\[3pt]\n      {\\scriptsize\\color{ctMuted} Chair, Evaluation Committee} \\\\[2pt]\n      {\\scriptsize\\bfseries\\color{ctAccent} ID: FRG-AWD-2026-841}\n    \\end{center}\n  \\end{minipage}\n\\end{minipage}\n\\end{center}\n\\vspace*{0.42in}\n\\end{document}\n"},{"path":"sections/citation.tex","content":"% Modular Certificate Citation & Highlights\n\\begin{center}\n  {\\footnotesize\\scshape\\color{ctMuted} THIS DOCUMENT PROUDLY RECOGNIZES THAT} \\\\[8pt]\n  {\\fontsize{17}{22}\\selectfont\\sffamily\\bfseries\\color{ctAccent} Aarav Sharma} \\\\[6pt]\n  \\noindent{\\color{ctGold}\\rule{4.6in}{0.9pt}} \\\\[8pt]\n  {\\normalsize\\bfseries\\color{ctInk} Outstanding Capstone Architecture \\& Systems Innovation} \\\\[6pt]\n  \\begin{minipage}{8.2in}\n    \\begin{center}\n      {\\small\\color{ctMuted} In recognition of exemplary engineering execution, fault-tolerant distributed design, and technical mentorship demonstrated during the 2026 Annual Engineering Symposium.}\n    \\end{center}\n  \\end{minipage}\n\\end{center}\n\\vspace{0.12in}\n\\begin{center}\n\\begin{minipage}{8.6in}\n  \\begin{tcolorbox}[colback=ctSoft,colframe=ctAccent!40,boxrule=0.7pt,arc=3pt,left=10pt,right=10pt,top=6pt,bottom=6pt]\n    \\centering\n    {\\footnotesize\\bfseries\\color{ctAccent} Verified Distinction:} {\\footnotesize\\color{ctInk} Rank \\#1 Systems Track \\textbullet{} 99.98\\% Benchmark Uptime \\textbullet{} Open-Source Artifact Distinction}\n  \\end{tcolorbox}\n\\end{minipage}\n\\end{center}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#047857',
  '#ECFDF5',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
  id, name, description, category, document_kind, thumbnail_url, tex_source, files,
  entry_file, folders, accent_hex, secondary_hex, supports_photo, is_published, updated_at
) values (
  'ct-royal-completion',
  'Royal Navy Completion Certificate',
  'Structured landscape completion diploma with navy header ribbon, verified credential ID, and curriculum distinction bar.',
  'Certificate • Completion',
  'certificate',
  null,
  '% Froggie Certificate Template: Royal Navy Completion Certificate
\documentclass[10pt]{article}
\usepackage[paperwidth=11.69in,paperheight=8.27in,margin=0.45in]{geometry}
\usepackage{tcolorbox,tikz,xcolor}

\definecolor{ctAccent}{HTML}{1E3A8A}
\definecolor{ctSoft}{HTML}{EFF6FF}
\definecolor{ctGold}{HTML}{D97706}
\definecolor{ctInk}{HTML}{171D16}
\definecolor{ctMuted}{HTML}{475569}

\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

\begin{document}
\begin{tikzpicture}[remember picture,overlay]
  \fill[ctSoft!40] (current page.south west) rectangle (current page.north east);
  \fill[white] ([xshift=0.32in,yshift=0.32in]current page.south west) rectangle ([xshift=-0.32in,yshift=-0.32in]current page.north east);
  \fill[ctAccent] ([xshift=0.32in,yshift=-0.32in]current page.north west) rectangle ([xshift=-0.32in,yshift=-1.28in]current page.north east);
  \fill[ctGold] ([xshift=0.32in,yshift=-1.28in]current page.north west) rectangle ([xshift=-0.32in,yshift=-1.34in]current page.north east);
  \draw[ctAccent, line width=2.2pt] ([xshift=0.32in,yshift=0.32in]current page.south west) rectangle ([xshift=-0.32in,yshift=-0.32in]current page.north east);
  \draw[ctAccent!35, line width=0.8pt] ([xshift=0.45in,yshift=0.45in]current page.south west) rectangle ([xshift=-0.45in,yshift=-0.45in]current page.north east);
\end{tikzpicture}
\vspace*{0.1in}
\begin{center}
  {\footnotesize\bfseries\color{white!90} FROGGIE ACADEMY • PROFESSIONAL CREDENTIAL BOARD} \\[4pt]
  {\fontsize{17}{20}\selectfont\sffamily\color{white} CERTIFICATE OF COMPLETION}
\end{center}
\vspace{0.28in}
\input{sections/citation.tex}
\vfill
\begin{center}
\begin{minipage}{9.3in}
  \begin{minipage}[b]{0.33\textwidth}
    \begin{center}
      {\small\bfseries\color{ctInk} Prof. R. Subramanian} \\[2pt]
      {\color{ctMuted}\rule{2.3in}{0.6pt}} \\[3pt]
      {\scriptsize\color{ctMuted} Director of Academic Curriculum} \\[2pt]
      {\scriptsize\bfseries\color{ctAccent} Issued: December 30, 2026}
    \end{center}
  \end{minipage}\hfill
  \begin{minipage}[b]{0.26\textwidth}
    \begin{center}
      \begin{tikzpicture}
        \fill[ctSoft] (0,0) circle (0.62in);
        \draw[ctGold, line width=1.6pt] (0,0) circle (0.62in);
        \draw[ctAccent, line width=0.9pt, dashed] (0,0) circle (0.50in);
        \node[align=center,font=\scriptsize\bfseries,text=ctAccent] at (0,0.06) {OFFICIAL AWARD};
        \node[align=center,font=\tiny\bfseries,text=ctMuted] at (0,-0.22) {FRG-CMP-2026-509};
      \end{tikzpicture}
    \end{center}
  \end{minipage}\hfill
  \begin{minipage}[b]{0.33\textwidth}
    \begin{center}
      {\small\bfseries\color{ctInk} Neha Kulkarni} \\[2pt]
      {\color{ctMuted}\rule{2.3in}{0.6pt}} \\[3pt]
      {\scriptsize\color{ctMuted} Principal Faculty Lead} \\[2pt]
      {\scriptsize\bfseries\color{ctAccent} ID: FRG-CMP-2026-509}
    \end{center}
  \end{minipage}
\end{minipage}
\end{center}
\vspace*{0.42in}
\end{document}
',
  '[{"path":"main.tex","content":"% Froggie Certificate Template: Royal Navy Completion Certificate\n\\documentclass[10pt]{article}\n\\usepackage[paperwidth=11.69in,paperheight=8.27in,margin=0.45in]{geometry}\n\\usepackage{tcolorbox,tikz,xcolor}\n\n\\definecolor{ctAccent}{HTML}{1E3A8A}\n\\definecolor{ctSoft}{HTML}{EFF6FF}\n\\definecolor{ctGold}{HTML}{D97706}\n\\definecolor{ctInk}{HTML}{171D16}\n\\definecolor{ctMuted}{HTML}{475569}\n\n\\setlength{\\parindent}{0pt}\n\\setlength{\\parskip}{0pt}\n\\pagestyle{empty}\n\n\\begin{document}\n\\begin{tikzpicture}[remember picture,overlay]\n  \\fill[ctSoft!40] (current page.south west) rectangle (current page.north east);\n  \\fill[white] ([xshift=0.32in,yshift=0.32in]current page.south west) rectangle ([xshift=-0.32in,yshift=-0.32in]current page.north east);\n  \\fill[ctAccent] ([xshift=0.32in,yshift=-0.32in]current page.north west) rectangle ([xshift=-0.32in,yshift=-1.28in]current page.north east);\n  \\fill[ctGold] ([xshift=0.32in,yshift=-1.28in]current page.north west) rectangle ([xshift=-0.32in,yshift=-1.34in]current page.north east);\n  \\draw[ctAccent, line width=2.2pt] ([xshift=0.32in,yshift=0.32in]current page.south west) rectangle ([xshift=-0.32in,yshift=-0.32in]current page.north east);\n  \\draw[ctAccent!35, line width=0.8pt] ([xshift=0.45in,yshift=0.45in]current page.south west) rectangle ([xshift=-0.45in,yshift=-0.45in]current page.north east);\n\\end{tikzpicture}\n\\vspace*{0.1in}\n\\begin{center}\n  {\\footnotesize\\bfseries\\color{white!90} FROGGIE ACADEMY • PROFESSIONAL CREDENTIAL BOARD} \\\\[4pt]\n  {\\fontsize{17}{20}\\selectfont\\sffamily\\color{white} CERTIFICATE OF COMPLETION}\n\\end{center}\n\\vspace{0.28in}\n\\input{sections/citation.tex}\n\\vfill\n\\begin{center}\n\\begin{minipage}{9.3in}\n  \\begin{minipage}[b]{0.33\\textwidth}\n    \\begin{center}\n      {\\small\\bfseries\\color{ctInk} Prof. R. Subramanian} \\\\[2pt]\n      {\\color{ctMuted}\\rule{2.3in}{0.6pt}} \\\\[3pt]\n      {\\scriptsize\\color{ctMuted} Director of Academic Curriculum} \\\\[2pt]\n      {\\scriptsize\\bfseries\\color{ctAccent} Issued: December 30, 2026}\n    \\end{center}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[b]{0.26\\textwidth}\n    \\begin{center}\n      \\begin{tikzpicture}\n        \\fill[ctSoft] (0,0) circle (0.62in);\n        \\draw[ctGold, line width=1.6pt] (0,0) circle (0.62in);\n        \\draw[ctAccent, line width=0.9pt, dashed] (0,0) circle (0.50in);\n        \\node[align=center,font=\\scriptsize\\bfseries,text=ctAccent] at (0,0.06) {OFFICIAL AWARD};\n        \\node[align=center,font=\\tiny\\bfseries,text=ctMuted] at (0,-0.22) {FRG-CMP-2026-509};\n      \\end{tikzpicture}\n    \\end{center}\n  \\end{minipage}\\hfill\n  \\begin{minipage}[b]{0.33\\textwidth}\n    \\begin{center}\n      {\\small\\bfseries\\color{ctInk} Neha Kulkarni} \\\\[2pt]\n      {\\color{ctMuted}\\rule{2.3in}{0.6pt}} \\\\[3pt]\n      {\\scriptsize\\color{ctMuted} Principal Faculty Lead} \\\\[2pt]\n      {\\scriptsize\\bfseries\\color{ctAccent} ID: FRG-CMP-2026-509}\n    \\end{center}\n  \\end{minipage}\n\\end{minipage}\n\\end{center}\n\\vspace*{0.42in}\n\\end{document}\n"},{"path":"sections/citation.tex","content":"% Modular Certificate Citation & Highlights\n\\begin{center}\n  {\\footnotesize\\scshape\\color{ctMuted} IS HEREBY AWARDED TO} \\\\[8pt]\n  {\\fontsize{17}{22}\\selectfont\\sffamily\\bfseries\\color{ctAccent} Priya Nair} \\\\[6pt]\n  \\noindent{\\color{ctGold}\\rule{4.6in}{0.9pt}} \\\\[8pt]\n  {\\normalsize\\bfseries\\color{ctInk} Applied Machine Learning, LLMs \\& Production LaTeX Tooling} \\\\[6pt]\n  \\begin{minipage}{8.2in}\n    \\begin{center}\n      {\\small\\color{ctMuted} For successfully completing all 120 instructional hours, graded architecture assessments, and live production engineering evaluations with honors distinction.}\n    \\end{center}\n  \\end{minipage}\n\\end{center}\n\\vspace{0.12in}\n\\begin{center}\n\\begin{minipage}{8.6in}\n  \\begin{tcolorbox}[colback=ctSoft,colframe=ctAccent!40,boxrule=0.7pt,arc=3pt,left=10pt,right=10pt,top=6pt,bottom=6pt]\n    \\centering\n    {\\footnotesize\\bfseries\\color{ctAccent} Verified Distinction:} {\\footnotesize\\color{ctInk} 120 Hours Verified \\textbullet{} Score: 96.4\\% Overall \\textbullet{} Full Capstone Defence Cleared}\n  \\end{tcolorbox}\n\\end{minipage}\n\\end{center}"}]'::jsonb,
  'main.tex',
  '["sections"]'::jsonb,
  '#1E3A8A',
  '#EFF6FF',
  false,
  true,
  now()
)
on conflict (id) do update set
  name = excluded.name,
  description = excluded.description,
  category = excluded.category,
  document_kind = excluded.document_kind,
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
