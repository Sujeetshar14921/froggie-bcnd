import type { DocumentKind, ProjectFile } from '../types/domain.js';
import { getAcademicSeedTemplates } from './templates/academicTemplates.js';
import { getBookSeedTemplates } from './templates/bookTemplates.js';
import { getCertificateSeedTemplates } from './templates/certificateTemplates.js';
import { getPresentationSeedTemplates } from './templates/presentationTemplates.js';
import { getResearchPaperSeedTemplates } from './templates/researchPaperTemplates.js';

export {
  getAcademicSeedTemplates,
  getBookSeedTemplates,
  getCertificateSeedTemplates,
  getPresentationSeedTemplates,
  getResearchPaperSeedTemplates,
};

export interface SeedTemplateRecord {
  id: string;
  name: string;
  description: string;
  category: string;
  document_kind?: DocumentKind;
  thumbnail_url: string | null;
  tex_source: string;
  files: ProjectFile[];
  entry_file: string;
  folders: string[];
  accent_hex: string;
  secondary_hex: string | null;
  supports_photo: boolean;
  is_published: boolean;
}

type ResumeVisualStyle =
  | 'classic'
  | 'minimal'
  | 'compact'
  | 'academic'
  | 'fresher'
  | 'finance'
  | 'accent-stripe'
  | 'sidebar-light'
  | 'sidebar-dark'
  | 'photo-clean'
  | 'photo-banner-dark'
  | 'photo-banner-tinted';

interface TemplateBlueprint {
  id: string;
  name: string;
  description: string;
  category: string;
  style: ResumeVisualStyle;
  accentHex: string;
  secondaryHex: string | null;
  supportsPhoto: boolean;
  layoutComment: string;
  margin: string;
  roleHeadline: string;
  summaryText: string;
  expRole: string;
  expCompany: string;
  expPeriod: string;
  expBullets: [string, string];
  projName: string;
  projStack: string;
  projLink: string;
  projBullet: string;
  languages: string;
  frameworks: string;
  tools: string;
  school: string;
  degree: string;
  eduPeriod: string;
  gpa?: string;
  extraSection?: {
    path: string;
    inputName: string;
    heading: string;
    body: string;
  };
}

function escapeUnescapedTexAmpersands(raw: string): string {
  return raw.replace(/(?<!\\)&/g, '\\&');
}

const AVATAR_HELPER_MACRO = [
  '\\newcommand{\\FroggieAvatar}[2]{%',
  '  \\IfFileExists{assets/avatar.png}{%',
  '    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%',
  '  }{\\IfFileExists{assets/avatar.jpg}{%',
  '    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{assets/avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%',
  '  }{\\IfFileExists{avatar.png}{%',
  '    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.png}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%',
  '  }{\\IfFileExists{avatar.jpg}{%',
  '    \\begin{tikzpicture}\\clip (0,0) circle (0.88cm);\\node at (0,0) {\\includegraphics[width=1.76cm,height=1.76cm]{avatar.jpg}};\\draw[#1, line width=1.1pt] (0,0) circle (0.88cm);\\end{tikzpicture}%',
  '  }{%',
  '    \\begin{tikzpicture}\\fill[#2, opacity=0.20] (0,0) circle (0.86cm);\\draw[#1, line width=1pt] (0,0) circle (0.86cm);\\node[text=#1, font=\\footnotesize\\bfseries] at (0,0) {PHOTO};\\end{tikzpicture}%',
  '  }}}}%',
  '}',
].join('\n');

function buildFilesAndSource(bp: TemplateBlueprint): {
  files: ProjectFile[];
  texSource: string;
  folders: string[];
} {
  const esc = escapeUnescapedTexAmpersands;
  const accentHex = bp.accentHex.replace('#', '');
  const secondaryHex = (bp.secondaryHex || '#F8FAFC').replace('#', '');
  const isTwoCol = bp.style === 'sidebar-dark' || bp.style === 'sidebar-light';
  const isDarkSidebar = bp.style === 'sidebar-dark';
  const usesSans =
    bp.style === 'minimal' ||
    bp.style === 'accent-stripe' ||
    bp.style === 'sidebar-dark' ||
    bp.style === 'sidebar-light' ||
    bp.style === 'photo-banner-dark' ||
    bp.style === 'photo-banner-tinted';
  const baseFontSize = bp.style === 'compact' ? '9pt' : '10pt';

  const summaryContent = `\\section*{Summary}\n${esc(bp.summaryText)}\n`;
  const experienceContent = [
    '\\section*{Experience}',
    `\\textbf{${esc(bp.expRole)} --- ${esc(bp.expCompany)}} \\hfill ${esc(bp.expPeriod)}`,
    '\\begin{itemize}',
    `  \\item ${esc(bp.expBullets[0])}`,
    `  \\item ${esc(bp.expBullets[1])}`,
    '\\end{itemize}',
    '',
  ].join('\n');
  const projectsContent = [
    '\\section*{Projects}',
    `\\textbf{${esc(bp.projName)}} (${esc(bp.projStack)}) \\hfill \\href{${bp.projLink}}{Live Demo}`,
    '\\begin{itemize}',
    `  \\item ${esc(bp.projBullet)}`,
    '\\end{itemize}',
    '',
  ].join('\n');
  const skillsContent = [
    '\\section*{Technical Skills}',
    `\\textbf{Languages:} ${esc(bp.languages)} \\\\`,
    `\\textbf{Frameworks:} ${esc(bp.frameworks)} \\\\`,
    `\\textbf{Tools \\& Platforms:} ${esc(bp.tools)}`,
    '',
  ].join('\n');
  const educationContent = [
    '\\section*{Education}',
    `\\textbf{${esc(bp.school)}} \\hfill ${esc(bp.eduPeriod)} \\\\`,
    `${esc(bp.degree)}${bp.gpa ? ` \\textbar{} CGPA: ${esc(bp.gpa)}` : ''}`,
    '',
  ].join('\n');

  const extraInput = bp.extraSection ? `\\input{${bp.extraSection.inputName}}` : '';
  const preamblePackages = [
    `\\documentclass[${baseFontSize},a4paper]{article}`,
    `\\usepackage[margin=${bp.margin}]{geometry}`,
    '\\usepackage{enumitem}',
    '\\usepackage[explicit]{titlesec}',
    '\\usepackage{xcolor}',
    ...(isTwoCol ? ['\\usepackage{paracol}'] : []),
    ...(isTwoCol || bp.supportsPhoto ? ['\\usepackage{tikz}'] : []),
    ...(bp.supportsPhoto ? ['\\usepackage{graphicx}', '\\graphicspath{{./}{assets/}{images/}}'] : []),
    '\\usepackage{hyperref}',
    `\\definecolor{accent}{HTML}{${accentHex}}`,
    `\\definecolor{secondary}{HTML}{${secondaryHex}}`,
    ...(isDarkSidebar ? ['\\definecolor{sidebarlink}{HTML}{E2E8F0}'] : []),
    '\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}',
    ...(usesSans ? ['\\renewcommand{\\familydefault}{\\sfdefault}'] : []),
    `\\setlist[itemize]{noitemsep, topsep=${bp.style === 'compact' ? '1pt' : '2pt'}, leftmargin=1.1em}`,
    '\\pagenumbering{gobble}',
    '\\setlength{\\parindent}{0pt}',
    ...(isTwoCol
      ? [
          '\\AddToHook{shipout/background}{%',
          '  \\begin{tikzpicture}[remember picture,overlay]%',
          '    \\fill[secondary] (current page.north west) rectangle ([xshift=0.365\\paperwidth]current page.south west);%',
          '  \\end{tikzpicture}%',
          '}',
        ]
      : []),
    ...(bp.supportsPhoto ? [AVATAR_HELPER_MACRO] : []),
  ];

  let mainBodyLines: string[] = [];

  if (isTwoCol) {
    const sidebarTextColor = isDarkSidebar ? 'white' : 'black';
    const sidebarHeadingColor = isDarkSidebar ? 'sidebarlink' : 'accent';
    const sidebarRuleColor = isDarkSidebar ? 'sidebarlink' : 'accent';
    const sidebarLinkColor = isDarkSidebar ? 'sidebarlink' : 'accent';
    const avatarLines = bp.supportsPhoto
      ? [
          '\\begin{center}',
          `  \\FroggieAvatar{${isDarkSidebar ? 'white' : 'accent'}}{${isDarkSidebar ? 'white' : 'accent'}}`,
          '\\end{center}',
          '\\vspace{2pt}',
        ]
      : [];

    mainBodyLines = [
      '\\columnratio{0.33}',
      '\\setlength{\\columnsep}{24pt}',
      '\\begin{paracol}{2}',
      '\\raggedright',
      `\\color{${sidebarTextColor}}`,
      `\\hypersetup{urlcolor=${sidebarLinkColor}}`,
      `\\titleformat{name=\\section,numberless}{\\small\\bfseries\\color{${sidebarHeadingColor}}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{1.5pt}\\color{${sidebarRuleColor}}\\hrule height 0.5pt}]`,
      '\\titlespacing*{\\section}{0pt}{9pt}{4pt}',
      ...avatarLines,
      '% === FROGGIE_HEADER_START ===',
      `{\\Large\\bfseries ${esc('Your Name')}} \\\\[3pt]`,
      `{\\small ${esc(bp.roleHeadline)}} \\\\[6pt]`,
      '\\small',
      '\\href{mailto:you@example.com}{you@example.com} \\\\',
      '+91-98765-43210 \\\\',
      'Bengaluru, India \\\\',
      '\\href{https://github.com/username}{GitHub}',
      '% === FROGGIE_HEADER_END ===',
      '',
      '\\input{sections/skills}',
      '\\input{sections/education}',
      ...(extraInput ? [extraInput] : []),
      '\\switchcolumn',
      '\\raggedright',
      '\\color{black}',
      '\\hypersetup{urlcolor=accent}',
      '\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]',
      '\\titlespacing*{\\section}{0pt}{8pt}{5pt}',
      '\\input{sections/summary}',
      '\\input{sections/experience}',
      '\\input{sections/projects}',
      '\\end{paracol}',
    ];
  } else if (bp.style === 'photo-banner-dark' || bp.style === 'photo-banner-tinted') {
    const darkBanner = bp.style === 'photo-banner-dark';
    const boxBg = darkBanner ? 'accent' : 'secondary';
    const boxText = darkBanner ? 'white' : 'black';
    const boxRoleColor = darkBanner ? 'white' : 'accent';
    const avatarRing = darkBanner ? 'white' : 'accent';

    mainBodyLines = [
      '\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]',
      '\\titlespacing*{\\section}{0pt}{10pt}{5pt}',
      '% === FROGGIE_HEADER_START ===',
      '\\setlength{\\fboxsep}{12pt}',
      `\\noindent\\colorbox{${boxBg}}{\\makebox[\\dimexpr\\textwidth-2\\fboxsep\\relax][l]{%`,
      `  \\color{${boxText}}\\hypersetup{urlcolor=${boxText}}%`,
      '  \\begin{minipage}[c]{0.75\\linewidth}',
      `    {\\LARGE\\bfseries ${esc('Your Name')}} \\\\[4pt]`,
      `    {\\small\\color{${boxRoleColor}} ${esc(bp.roleHeadline)}} \\\\[5pt]`,
      '    {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}',
      '  \\end{minipage}\\hfill',
      '  \\begin{minipage}[c]{0.20\\linewidth}',
      `    \\raggedleft\\FroggieAvatar{${avatarRing}}{${avatarRing}}`,
      '  \\end{minipage}%',
      '}}',
      '\\vspace{6pt}',
      '% === FROGGIE_HEADER_END ===',
      '',
      '\\input{sections/summary}',
      '\\input{sections/experience}',
      '\\input{sections/projects}',
      '\\input{sections/skills}',
      '\\input{sections/education}',
      ...(extraInput ? [extraInput] : []),
    ];
  } else if (bp.style === 'photo-clean') {
    mainBodyLines = [
      '\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.7pt}]',
      '\\titlespacing*{\\section}{0pt}{9pt}{5pt}',
      '% === FROGGIE_HEADER_START ===',
      '\\noindent\\begin{minipage}[c]{0.76\\textwidth}',
      '  {\\LARGE\\bfseries Your Name} \\\\[3pt]',
      `  {\\small\\color{accent} ${esc(bp.roleHeadline)}} \\\\[3pt]`,
      '  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}',
      '\\end{minipage}%',
      '\\begin{minipage}[c]{0.22\\textwidth}',
      '  \\raggedleft\\FroggieAvatar{accent}{accent}',
      '\\end{minipage}',
      '\\vspace{6pt}',
      '% === FROGGIE_HEADER_END ===',
      '',
      '\\input{sections/summary}',
      '\\input{sections/experience}',
      '\\input{sections/projects}',
      '\\input{sections/skills}',
      '\\input{sections/education}',
      ...(extraInput ? [extraInput] : []),
    ];
  } else if (bp.style === 'accent-stripe') {
    mainBodyLines = [
      '\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{2pt}\\color{accent}\\hrule height 0.8pt}]',
      '\\titlespacing*{\\section}{0pt}{9pt}{4pt}',
      '% === FROGGIE_HEADER_START ===',
      '\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]',
      '{\\LARGE\\bfseries\\color{accent} Your Name} \\\\[2pt]',
      `{\\small ${esc(bp.roleHeadline)}} \\\\[3pt]`,
      '{\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}',
      '\\vspace{4pt}',
      '% === FROGGIE_HEADER_END ===',
      '',
      '\\input{sections/summary}',
      '\\input{sections/experience}',
      '\\input{sections/projects}',
      '\\input{sections/skills}',
      '\\input{sections/education}',
      ...(extraInput ? [extraInput] : []),
    ];
  } else {
    // Simple & ATS Monochrome styles: classic, minimal, compact, academic, fresher, finance
    const isCentered = bp.style !== 'minimal' && bp.style !== 'fresher';
    const secFmt =
      bp.style === 'finance'
        ? '\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries}{}{0pt}{\\MakeUppercase{#1}}[{\\vspace{1.5pt}\\hrule height 1pt}]'
        : bp.style === 'minimal'
          ? '\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\color{accent}}{}{0pt}{#1}[{\\vspace{1.5pt}\\color{accent}\\hrule height 0.4pt}]'
          : '\\titleformat{name=\\section,numberless}{\\normalsize\\bfseries\\scshape}{}{0pt}{#1}[{\\vspace{1.5pt}\\hrule height 0.6pt}]';
    const secSpacing =
      bp.style === 'compact'
        ? '\\titlespacing*{\\section}{0pt}{6pt}{3pt}'
        : '\\titlespacing*{\\section}{0pt}{8pt}{4pt}';

    const headerInner = isCentered
      ? [
          '\\begin{center}',
          '  {\\LARGE\\bfseries Your Name} \\\\[2pt]',
          `  {\\small ${esc(bp.roleHeadline)}} \\\\[2pt]`,
          '  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}',
          '\\end{center}',
        ]
      : [
          '\\begin{flushleft}',
          '  {\\LARGE\\bfseries Your Name} \\\\[2pt]',
          `  {\\small ${esc(bp.roleHeadline)}} \\\\[2pt]`,
          '  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India \\textbar{} \\href{https://github.com/username}{GitHub}}',
          '\\end{flushleft}',
        ];

    const sectionSequence =
      bp.style === 'fresher'
        ? [
            '\\input{sections/summary}',
            '\\input{sections/education}',
            '\\input{sections/experience}',
            '\\input{sections/projects}',
            '\\input{sections/skills}',
            ...(extraInput ? [extraInput] : []),
          ]
        : [
            '\\input{sections/summary}',
            '\\input{sections/experience}',
            '\\input{sections/projects}',
            '\\input{sections/skills}',
            '\\input{sections/education}',
            ...(extraInput ? [extraInput] : []),
          ];

    mainBodyLines = [
      secFmt,
      secSpacing,
      '% === FROGGIE_HEADER_START ===',
      ...headerInner,
      '% === FROGGIE_HEADER_END ===',
      '',
      ...sectionSequence,
    ];
  }

  const mainContent = [
    `% Template: ${esc(bp.name)}`,
    `% Froggie Template ID: ${bp.id}`,
    `% Style: ${esc(bp.layoutComment)}`,
    ...(bp.supportsPhoto ? ['% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg'] : []),
    ...preamblePackages,
    '',
    '\\begin{document}',
    ...mainBodyLines,
    '\\end{document}',
    '',
  ].join('\n');

  const files: ProjectFile[] = [
    { path: 'main.tex', content: mainContent },
    { path: 'sections/summary.tex', content: summaryContent },
    { path: 'sections/experience.tex', content: experienceContent },
    { path: 'sections/projects.tex', content: projectsContent },
    { path: 'sections/skills.tex', content: skillsContent },
    { path: 'sections/education.tex', content: educationContent },
  ];

  if (bp.extraSection) {
    files.push({
      path: bp.extraSection.path,
      content: `\\section*{${esc(bp.extraSection.heading)}}\n${esc(bp.extraSection.body)}\n`,
    });
  }

  const texSource = mainContent
    .replace('\\input{sections/summary}', summaryContent.trim())
    .replace('\\input{sections/experience}', experienceContent.trim())
    .replace('\\input{sections/projects}', projectsContent.trim())
    .replace('\\input{sections/skills}', skillsContent.trim())
    .replace('\\input{sections/education}', educationContent.trim())
    .replace(
      extraInput,
      bp.extraSection ? `\\section*{${esc(bp.extraSection.heading)}}\n${bp.extraSection.body}` : '',
    )
    .replace(/\n{3,}/g, '\n\n');

  return { files, texSource, folders: ['sections'] };
}

const BLUEPRINTS: TemplateBlueprint[] = [
  // ── 1..6: SIMPLE / ATS MONOCHROME TEMPLATES ──
  {
    id: 'classic',
    name: "Jake's LaTeX Classic",
    description: 'Clean single-column monochrome ATS resume layout optimized for software engineering roles.',
    category: 'Simple & ATS',
    style: 'classic',
    accentHex: '#171D16',
    secondaryHex: null,
    supportsPhoto: false,
    layoutComment: 'Single-Column Classic Monochrome',
    margin: '0.55in',
    roleHeadline: 'Software Engineer • Backend & Distributed Systems',
    summaryText: 'Software Engineer focused on building resilient APIs, low-latency backend services, and clean developer tooling.',
    expRole: 'Software Engineer',
    expCompany: 'CloudScale Systems',
    expPeriod: 'Jun 2024 -- Present',
    expBullets: [
      'Engineered Go and PostgreSQL microservices handling 18k RPS at p99 latency under 24 ms.',
      'Automated CI/CD test pipelines with Docker and GitHub Actions, cutting release lead time by 42\\%.',
    ],
    projName: 'Distributed Task Queue',
    projStack: 'Go, PostgreSQL, Docker',
    projLink: 'https://github.com/example/task-queue',
    projBullet: 'Built an idempotent worker scheduler with exponential backoff, dead-letter retries, and Prometheus metrics.',
    languages: 'TypeScript, Go, Python, SQL',
    frameworks: 'React, Node.js, Express',
    tools: 'PostgreSQL, Docker, Kubernetes, Linux, Git',
    school: 'National Institute of Technology',
    degree: 'B.Tech in Computer Science & Engineering',
    eduPeriod: '2020 -- 2024',
    gpa: '8.9/10',
  },
  {
    id: 'minimal',
    name: 'Swiss Typographic Minimal',
    description: 'Left-aligned modern monochrome grid with generous whitespace and crisp hierarchy.',
    category: 'Simple & ATS',
    style: 'minimal',
    accentHex: '#1F2937',
    secondaryHex: '#F9FAFB',
    supportsPhoto: false,
    layoutComment: 'Minimal Left-Aligned Sans',
    margin: '0.6in',
    roleHeadline: 'Full-Stack Developer • Product Engineering',
    summaryText: 'Product-minded Full-Stack Developer delivering accessible TypeScript interfaces and reliable cloud APIs.',
    expRole: 'Full-Stack Engineer',
    expCompany: 'Flowstack Labs',
    expPeriod: 'Jan 2024 -- Present',
    expBullets: [
      'Led migration to React 18 and Redux Toolkit, reducing core bundle size by 31\\%.',
      'Designed REST APIs with Zod validation and Postgres row-level security for 45k monthly active users.',
    ],
    projName: 'Collaborative Markdown Studio',
    projStack: 'TypeScript, React, Supabase',
    projLink: 'https://github.com/example/md-studio',
    projBullet: 'Implemented conflict-free document versioning, keyboard shortcuts, and PDF export.',
    languages: 'TypeScript, JavaScript, SQL, HTML/CSS',
    frameworks: 'React, Next.js, Tailwind CSS, Express',
    tools: 'Git, Docker, Playwright, Vite',
    school: 'Delhi Technological University',
    degree: 'B.Tech in Software Engineering',
    eduPeriod: '2020 -- 2024',
    gpa: '8.7/10',
  },
  {
    id: 'compact',
    name: '1-Page Dense Compact',
    description: 'Tight-margin monochrome template tailored to fit extensive internships and projects onto 1 A4 page.',
    category: 'Simple & ATS',
    style: 'compact',
    accentHex: '#171D16',
    secondaryHex: null,
    supportsPhoto: false,
    layoutComment: 'Compact 1-Page ATS Monochrome',
    margin: '0.42in',
    roleHeadline: 'Backend Engineer • High-Throughput Systems',
    summaryText: 'Backend specialist experienced in event-driven pipelines, database indexing, and production observability.',
    expRole: 'Software Engineer II',
    expCompany: 'PayGrid Technologies',
    expPeriod: 'Jul 2023 -- Present',
    expBullets: [
      'Optimized PostgreSQL query plans and composite indexes, improving checkout API throughput by 2.4x.',
      'Built idempotent webhook dispatchers processing 1.2M daily settlement events with 99.98\\% reliability.',
    ],
    projName: 'Telemetry Ingestion Pipeline',
    projStack: 'Go, Kafka, ClickHouse',
    projLink: 'https://github.com/example/telemetry',
    projBullet: 'Designed batched ingestion consumers sustaining 90k events/sec on a single node.',
    languages: 'Go, Python, Java, SQL',
    frameworks: 'gRPC, Express, FastAPI',
    tools: 'Kafka, Docker, Kubernetes, AWS, Grafana',
    school: 'IIIT Hyderabad',
    degree: 'B.Tech in Computer Science',
    eduPeriod: '2019 -- 2023',
    gpa: '9.1/10',
  },
  {
    id: 'academic-cv',
    name: 'Academic & Research CV',
    description: 'Structured black-and-white CV layout with dedicated Publications & Research sections for MS/PhD.',
    category: 'Simple & ATS',
    style: 'academic',
    accentHex: '#111827',
    secondaryHex: null,
    supportsPhoto: false,
    layoutComment: 'Academic Research Monochrome CV',
    margin: '0.6in',
    roleHeadline: 'ML Systems Researcher • Graduate Applicant',
    summaryText: 'Researcher focused on efficient transformer inference, quantization benchmarks, and reproducible training pipelines.',
    expRole: 'Undergraduate Research Assistant',
    expCompany: 'Vision & Language Lab',
    expPeriod: 'Aug 2023 -- May 2025',
    expBullets: [
      'Co-authored sparse attention kernels reducing GPU memory footprint by 36\\% across 7B-parameter models.',
      'Curated multi-domain evaluation suites covering 12k benchmark prompts with automated significance testing.',
    ],
    projName: 'QuantEval Open Benchmark',
    projStack: 'Python, PyTorch, CUDA',
    projLink: 'https://github.com/example/quanteval',
    projBullet: 'Open-sourced evaluation harness adopted by 400+ researchers for 4-bit LLM accuracy audits.',
    languages: 'Python, C++, LaTeX, SQL',
    frameworks: 'PyTorch, JAX, HuggingFace, NumPy',
    tools: 'Weights & Biases, Slurm, Docker, Git',
    school: 'Indian Institute of Technology Bombay',
    degree: 'B.Tech (Hons) in Computer Science',
    eduPeriod: '2021 -- 2025',
    gpa: '9.3/10',
    extraSection: {
      path: 'sections/publications.tex',
      inputName: 'sections/publications',
      heading: 'Publications',
      body: '\\textbf{Token-Aware Structured Pruning for Edge LLMs} --- Workshop Track, NeurIPS 2024 (Second Author).',
    },
  },
  {
    id: 'fresher-clean',
    name: 'Campus & Fresher Clean',
    description: 'Education-first ATS-ready monochrome layout built for internships, freshers, and campus placements.',
    category: 'Simple & ATS',
    style: 'fresher',
    accentHex: '#334155',
    secondaryHex: '#F8FAFC',
    supportsPhoto: false,
    layoutComment: 'Education-First Fresher Monochrome',
    margin: '0.55in',
    roleHeadline: 'Computer Science Graduate • SDE Aspirant',
    summaryText: '2026 CS graduate with strong DSA fundamentals, 2 internships, and deployed full-stack projects.',
    expRole: 'Software Engineering Intern',
    expCompany: 'finEdge Digital',
    expPeriod: 'May 2025 -- Jul 2025',
    expBullets: [
      'Built React analytics dashboards integrated with Express REST endpoints for 8k SME merchants.',
      'Added Jest & Playwright integration specs, increasing core module coverage from 48\\% to 86\\%.',
    ],
    projName: 'Mock Interview & ATS Grader',
    projStack: 'TypeScript, React, Express, Supabase',
    projLink: 'https://github.com/example/ats-grader',
    projBullet: 'Engineered PDF/DOCX keyword parser and Web Speech voice interview loop with integrity scoring.',
    languages: 'C++, TypeScript, Python, SQL',
    frameworks: 'React, Node.js, Express, Tailwind CSS',
    tools: 'PostgreSQL, Git, Docker, Postman',
    school: 'Vellore Institute of Technology',
    degree: 'B.Tech in Computer Science & Engineering',
    eduPeriod: '2022 -- 2026',
    gpa: '9.0/10',
  },
  {
    id: 'finance-consulting',
    name: 'Consulting & Finance Classic',
    description: 'Conservative executive black-and-white template crafted for Finance, Strategy, and Business Analysts.',
    category: 'Simple & ATS',
    style: 'finance',
    accentHex: '#1E293B',
    secondaryHex: null,
    supportsPhoto: false,
    layoutComment: 'Finance & Strategy Executive Monochrome',
    margin: '0.55in',
    roleHeadline: 'Business & Financial Analyst • Strategy Operations',
    summaryText: 'Analytical problem-solver skilled in financial modeling, cohort SQL analysis, and executive P&L reporting.',
    expRole: 'Associate Strategy Analyst',
    expCompany: 'Apex Advisory Partners',
    expPeriod: 'Jul 2024 -- Present',
    expBullets: [
      'Modeled unit economics and 3-year DCF projections across 6 SaaS buyout targets totaling \\$180M EV.',
      'Automated weekly KPI reconciliation in SQL and Python, saving 11 analyst hours every week.',
    ],
    projName: 'SaaS Retention & Cohort Engine',
    projStack: 'SQL, Python, PowerBI',
    projLink: 'https://github.com/example/cohort-engine',
    projBullet: 'Built net-dollar-retention forecast curves predicting churn risk 60 days in advance.',
    languages: 'SQL, Python, Excel VBA',
    frameworks: 'Pandas, NumPy, Statistical Modeling',
    tools: 'PowerBI, Tableau, Bloomberg Terminal, Git',
    school: "St. Xavier's / IIM Indore IPM",
    degree: 'B.A. (Hons) Economics & Quantitative Finance',
    eduPeriod: '2020 -- 2024',
    gpa: '3.85/4.0',
  },

  // ── 7..13: COLORED / BRANDED TEMPLATES (NO PHOTO) ──
  {
    id: 'emerald-header',
    name: 'Emerald Accent Stripe',
    description: 'Crisp single-column A4 resume with a signature emerald top border and modern green headings.',
    category: 'Colored Modern',
    style: 'accent-stripe',
    accentHex: '#059669',
    secondaryHex: '#ECFDF5',
    supportsPhoto: false,
    layoutComment: 'Single-Column Top Emerald Stripe',
    margin: '0.55in',
    roleHeadline: 'Senior Software Engineer • Cloud Platforms',
    summaryText: 'Engineer building reliable cloud infrastructure, developer platforms, and high-throughput web APIs.',
    expRole: 'Senior Software Engineer',
    expCompany: 'GreenGrid Cloud',
    expPeriod: 'Mar 2023 -- Present',
    expBullets: [
      'Architected multi-tenant job runner scaling cleanly to 50k concurrent builds per day.',
      'Reduced AWS compute spend by 28\\% through spot autoscaling and request batching.',
    ],
    projName: 'Zero-Downtime Schema Migrator',
    projStack: 'Go, PostgreSQL, GitHub Actions',
    projLink: 'https://github.com/example/schema-migrator',
    projBullet: 'Verified online DDL lock safety automatically before production rollout.',
    languages: 'Go, TypeScript, SQL, Bash',
    frameworks: 'Node.js, React, Express',
    tools: 'AWS, Terraform, Docker, Kubernetes, PostgreSQL',
    school: 'NIT Surathkal',
    degree: 'B.Tech in Information Technology',
    eduPeriod: '2019 -- 2023',
    gpa: '8.8/10',
  },
  {
    id: 'indigo-two-col',
    name: 'Indigo Two-Column Split',
    description: 'Modern 34/66 two-column layout with soft indigo sidebar for Skills & Education beside deep Experience.',
    category: 'Colored Two-Column',
    style: 'sidebar-light',
    accentHex: '#4F46E5',
    secondaryHex: '#EEF2FF',
    supportsPhoto: false,
    layoutComment: 'Two-Column Tinted Indigo Sidebar',
    margin: '0.45in',
    roleHeadline: 'Full-Stack Architect • TypeScript & Distributed APIs',
    summaryText: 'Architecting responsive web applications and scalable backend systems end-to-end.',
    expRole: 'Lead Full-Stack Engineer',
    expCompany: 'PulseCommerce',
    expPeriod: 'Feb 2023 -- Present',
    expBullets: [
      'Delivered checkout v2 across 120+ enterprise storefronts, boosting conversion by 14\\%.',
      'Standardized GraphQL & REST error contracts shared between backend and mobile teams.',
    ],
    projName: 'Realtime Storefront Debugger',
    projStack: 'TypeScript, WebSockets, React',
    projLink: 'https://github.com/example/storefront-debug',
    projBullet: 'Built live payload inspector tracing latency hops across edge workers and origin DB.',
    languages: 'TypeScript, JavaScript, Python, SQL',
    frameworks: 'React, Next.js, NestJS, Tailwind CSS',
    tools: 'PostgreSQL, Docker, Vercel, Cloudflare',
    school: 'BITS Pilani',
    degree: 'B.E. in Computer Science',
    eduPeriod: '2019 -- 2023',
    gpa: '8.9/10',
  },
  {
    id: 'teal-sidebar',
    name: 'Teal Dark Sidebar Pro',
    description: 'Bold dark teal left sidebar showcasing Contact, Skills, & Certs alongside a clean white main column.',
    category: 'Colored Two-Column',
    style: 'sidebar-dark',
    accentHex: '#0F766E',
    secondaryHex: '#134E4A',
    supportsPhoto: false,
    layoutComment: 'Two-Column Dark Teal Sidebar',
    margin: '0.45in',
    roleHeadline: 'DevOps & Site Reliability Engineer',
    summaryText: 'SRE automating Kubernetes reliability, observability dashboards, and zero-trust deployments.',
    expRole: 'Site Reliability Engineer',
    expCompany: 'NetVault Infrastructure',
    expPeriod: 'Jan 2023 -- Present',
    expBullets: [
      'Maintained 99.99\\% availability across 18 EKS clusters serving global fintech traffic.',
      'Cut mean-time-to-recovery (MTTR) from 42 mins to 7 mins using automated runbooks.',
    ],
    projName: 'K8s Drift Guard CLI',
    projStack: 'Go, Kubernetes, Helm',
    projLink: 'https://github.com/example/drift-guard',
    projBullet: 'Detects live Helm value drift in cluster namespaces and emits Slack alerts in <5s.',
    languages: 'Go, Python, HCL, Bash',
    frameworks: 'Terraform, Ansible, Prometheus',
    tools: 'Kubernetes, Docker, AWS, GCP, ArgoCD',
    school: 'Jadavpur University',
    degree: 'B.E. in Computer Science & Engineering',
    eduPeriod: '2019 -- 2023',
    gpa: '8.7/10',
  },
  {
    id: 'crimson-engineering',
    name: 'Crimson Systems Engineer',
    description: 'High-impact crimson accent stripe designed for C++, Rust, Embedded, and Backend engineers.',
    category: 'Colored Modern',
    style: 'accent-stripe',
    accentHex: '#B91C1C',
    secondaryHex: '#FEF2F2',
    supportsPhoto: false,
    layoutComment: 'Single-Column Top Crimson Stripe',
    margin: '0.55in',
    roleHeadline: 'Systems & Storage Engineer • Rust & C++',
    summaryText: 'Systems engineer focused on lock-free storage engines, Linux networking, and deterministic performance.',
    expRole: 'Systems Software Engineer',
    expCompany: 'CoreByte Storage',
    expPeriod: 'Aug 2023 -- Present',
    expBullets: [
      'Implemented WAL compaction in Rust reducing tail write amplification by 34\\%.',
      'Profiled Linux eBPF packet filters lowering kernel copy overhead by 19\\%.',
    ],
    projName: 'MiniLSM Embedded KV Engine',
    projStack: 'Rust, io\\_uring, C++20',
    projLink: 'https://github.com/example/minilsm',
    projBullet: 'Built SSTable bloom filters and crash-safe WAL passing Jepsen-style fault tests.',
    languages: 'Rust, C++, C, Python',
    frameworks: 'Tokio, gRPC, Catch2',
    tools: 'Linux perf, eBPF, Valgrind, CMake, Docker',
    school: 'IIT Kanpur',
    degree: 'B.Tech in Computer Science & Engineering',
    eduPeriod: '2019 -- 2023',
    gpa: '9.0/10',
  },
  {
    id: 'royal-blue-product',
    name: 'Royal Blue Product Manager',
    description: 'Outcome-driven two-column royal blue template highlighting Product Strategy, Metrics, and Launches.',
    category: 'Colored Two-Column',
    style: 'sidebar-light',
    accentHex: '#1D4ED8',
    secondaryHex: '#EFF6FF',
    supportsPhoto: false,
    layoutComment: 'Two-Column Tinted Blue Sidebar',
    margin: '0.45in',
    roleHeadline: 'Technical Product Manager • Growth & Monetization',
    summaryText: 'Product Manager shipping 0-to-1 B2B workflows, experimentation frameworks, and AI-assisted UX.',
    expRole: 'Product Manager',
    expCompany: 'ScaleDesk SaaS',
    expPeriod: 'Apr 2023 -- Present',
    expBullets: [
      'Launched usage-based billing tiers increasing expansion ARR by \\$2.4M within 2 quarters.',
      'Ran 22 A/B onboarding experiments improving Day-14 activation from 31\\% to 49\\%.',
    ],
    projName: 'Self-Serve Pricing Calculator',
    projStack: 'Product Specs, SQL, Mixpanel',
    projLink: 'https://github.com/example/pm-case-study',
    projBullet: 'Defined interactive ROI calculator converting 18\\% more enterprise demo leads.',
    languages: 'SQL, Python, HTML/CSS',
    frameworks: 'Mixpanel, Amplitude, Figma, Jira',
    tools: 'Notion, Linear, Stripe, Supabase Analytics',
    school: 'NSUT Delhi',
    degree: 'B.Tech + MBA Product Management Focus',
    eduPeriod: '2018 -- 2023',
    gpa: '8.6/10',
  },
  {
    id: 'amber-gold-executive',
    name: 'Charcoal & Amber Leadership',
    description: 'Refined amber-gold top accent for Staff Engineers, Engineering Managers, and Tech Leads.',
    category: 'Colored Modern',
    style: 'accent-stripe',
    accentHex: '#B45309',
    secondaryHex: '#FFFBEB',
    supportsPhoto: false,
    layoutComment: 'Single-Column Executive Amber Stripe',
    margin: '0.55in',
    roleHeadline: 'Engineering Manager • Platform & Developer Velocity',
    summaryText: 'Hands-on Engineering Leader scaling teams of 18+ engineers and multi-region SaaS reliability.',
    expRole: 'Engineering Manager',
    expCompany: 'Nexus Cloud Corp',
    expPeriod: 'Jan 2022 -- Present',
    expBullets: [
      'Grew core platform org from 6 to 19 engineers while improving deployment frequency by 3x.',
      'Partnered with Security & Finance to cut cloud unit cost per tenant by 33\\% YoY.',
    ],
    projName: 'Org Engineering Metrics Portal',
    projStack: 'TypeScript, PostgreSQL, Grafana',
    projLink: 'https://github.com/example/eng-metrics',
    projBullet: 'Unified DORA metrics, incident postmortems, and SLA budgets across 9 squads.',
    languages: 'TypeScript, Go, Python, SQL',
    frameworks: 'Node.js, React, Kubernetes Operators',
    tools: 'AWS, Terraform, Datadog, Linear',
    school: 'IIT Roorkee',
    degree: 'B.Tech in Electronics & Computer Science',
    eduPeriod: '2015 -- 2019',
    gpa: '8.8/10',
  },
  {
    id: 'violet-ai-research',
    name: 'Violet AI & Data Science',
    description: 'Crisp violet accent theme tailored for AI/ML Engineers, LLM Builders, and Data Scientists.',
    category: 'Colored Modern',
    style: 'accent-stripe',
    accentHex: '#6D28D9',
    secondaryHex: '#F5F3FF',
    supportsPhoto: false,
    layoutComment: 'Single-Column Violet AI Stripe',
    margin: '0.55in',
    roleHeadline: 'Applied AI Engineer • LLM Agents & Retrieval',
    summaryText: 'Applied AI Engineer building low-latency RAG pipelines, structured tool calling, and evaluation harnesses.',
    expRole: 'Machine Learning Engineer',
    expCompany: 'VectorMind AI',
    expPeriod: 'May 2023 -- Present',
    expBullets: [
      'Built hybrid BM25 + dense retrieval pipeline improving domain citation accuracy from 68\\% to 91\\%.',
      'Cut LLM inference costs 47\\% via semantic prompt caching and model routing across Groq & open weights.',
    ],
    projName: 'EvalFlow Regression Suite',
    projStack: 'Python, FastAPI, pgvector',
    projLink: 'https://github.com/example/evalflow',
    projBullet: 'Automated golden-set hallucination checks in CI for every prompt template revision.',
    languages: 'Python, TypeScript, SQL',
    frameworks: 'PyTorch, FastAPI, HuggingFace, scikit-learn',
    tools: 'pgvector, Docker, Weights & Biases, Groq API',
    school: 'IIIT Bangalore',
    degree: 'M.Tech in Data Science & AI',
    eduPeriod: '2021 -- 2023',
    gpa: '3.9/4.0',
  },

  // ── 14..20: PROFILE PHOTO TEMPLATES (SIMPLE + COLORED + TWO-COLUMN) ──
  {
    id: 'slate-photo-clean',
    name: 'Slate Clean with Photo',
    description: 'Minimalist monochrome/slate resume featuring a clean circular profile headshot at top-right.',
    category: 'With Photo',
    style: 'photo-clean',
    accentHex: '#334155',
    secondaryHex: '#F8FAFC',
    supportsPhoto: true,
    layoutComment: 'Simple Header with Top-Right Photo',
    margin: '0.55in',
    roleHeadline: 'Software Engineer • Cloud & Web Systems',
    summaryText: 'Detail-focused Software Engineer combining clean UX execution with dependable backend APIs.',
    expRole: 'Software Engineer',
    expCompany: 'ClearView Digital',
    expPeriod: 'Jul 2023 -- Present',
    expBullets: [
      'Delivered customer self-serve portal in React & TypeScript serving 30k+ verified users.',
      'Reduced API p95 response latency by 45\\% through query optimization and connection pooling.',
    ],
    projName: 'Invoice OCR & Ledger Sync',
    projStack: 'TypeScript, Express, PostgreSQL',
    projLink: 'https://github.com/example/ledger-sync',
    projBullet: 'Automated line-item validation with audit logs and CSV/PDF export.',
    languages: 'TypeScript, Python, SQL',
    frameworks: 'React, Express, Node.js',
    tools: 'PostgreSQL, Docker, Git, Playwright',
    school: 'Manipal Institute of Technology',
    degree: 'B.Tech in Computer Science',
    eduPeriod: '2019 -- 2023',
    gpa: '8.8/10',
  },
  {
    id: 'navy-executive',
    name: 'Navy Executive Photo Banner',
    description: 'Distinguished dark navy header banner with framed profile portrait for Senior & Executive candidates.',
    category: 'With Photo',
    style: 'photo-banner-dark',
    accentHex: '#1E3A8A',
    secondaryHex: '#EFF6FF',
    supportsPhoto: true,
    layoutComment: 'Executive Dark Navy Header Banner + Photo',
    margin: '0.5in',
    roleHeadline: 'Principal Architect • Enterprise SaaS',
    summaryText: 'Principal Architect guiding high-availability cloud migrations, security compliance, and cross-team delivery.',
    expRole: 'Principal Software Architect',
    expCompany: 'FinTrust Global',
    expPeriod: 'Feb 2021 -- Present',
    expBullets: [
      'Spearheaded SOC-2 Type II architecture and multi-region failover with <10s RTO.',
      'Mentored 25+ senior engineers across core payments, identity, and analytics teams.',
    ],
    projName: 'Multi-Region Auth Gateway',
    projStack: 'Go, OAuth2, PostgreSQL',
    projLink: 'https://github.com/example/auth-gateway',
    projBullet: 'Designed zero-trust JWT/OAuth broker handling 40M+ monthly logins.',
    languages: 'Go, Java, TypeScript, SQL',
    frameworks: 'Spring Boot, Node.js, gRPC',
    tools: 'AWS, Kubernetes, Terraform, Vault',
    school: 'IIT Madras',
    degree: 'B.Tech in Computer Science',
    eduPeriod: '2014 -- 2018',
    gpa: '9.1/10',
  },
  {
    id: 'forest-photo',
    name: 'Forest Green Photo Banner',
    description: 'Rich forest-green executive header banner paired with circular headshot and crisp structured layout.',
    category: 'With Photo',
    style: 'photo-banner-dark',
    accentHex: '#065F46',
    secondaryHex: '#ECFDF5',
    supportsPhoto: true,
    layoutComment: 'Forest Green Executive Banner + Photo',
    margin: '0.5in',
    roleHeadline: 'Solutions Architect • Sustainability & Energy Tech',
    summaryText: 'Solutions Architect designing IoT telemetry platforms, data lakes, and real-time energy dashboards.',
    expRole: 'Solutions Architect',
    expCompany: 'VoltSense CleanTech',
    expPeriod: 'Sep 2022 -- Present',
    expBullets: [
      'Connected 120k smart grid sensors to a streaming analytics backend with sub-second alerting.',
      'Partnered with enterprise clients to lower deployment onboarding time from 6 weeks to 5 days.',
    ],
    projName: 'Grid Load Forecaster',
    projStack: 'Python, FastAPI, TimescaleDB',
    projLink: 'https://github.com/example/grid-forecast',
    projBullet: 'Deployed time-series peak predictor achieving 94.2\\% accuracy across regional substations.',
    languages: 'Python, TypeScript, SQL',
    frameworks: 'FastAPI, React, Pandas',
    tools: 'TimescaleDB, Docker, AWS IoT, Grafana',
    school: 'NIT Trichy',
    degree: 'B.Tech in Electrical & Computer Engineering',
    eduPeriod: '2018 -- 2022',
    gpa: '8.7/10',
  },
  {
    id: 'plum-modern',
    name: 'Plum Creative Photo Split',
    description: 'Soft tinted plum header card with portrait designed for UI/UX & Design Engineers.',
    category: 'With Photo',
    style: 'photo-banner-tinted',
    accentHex: '#7E22CE',
    secondaryHex: '#FAF5FF',
    supportsPhoto: true,
    layoutComment: 'Creative Tinted Plum Header + Photo',
    margin: '0.5in',
    roleHeadline: 'Design Engineer • Design Systems & Motion UI',
    summaryText: 'Bridging Figma craft and production React/CSS systems with WCAG AA accessibility.',
    expRole: 'Senior Design Engineer',
    expCompany: 'StudioPixel',
    expPeriod: 'Nov 2022 -- Present',
    expBullets: [
      'Authored a 48-component accessible UI library adopted across 5 flagship web products.',
      'Improved Lighthouse performance scores from 72 to 98 and reduced visual regression defects 65\\%.',
    ],
    projName: 'TokenBridge Figma Plugin',
    projStack: 'TypeScript, React, CSS Variables',
    projLink: 'https://github.com/example/tokenbridge',
    projBullet: 'Syncs Figma color/spacing tokens cleanly into Tailwind v3/v4 PRs.',
    languages: 'TypeScript, HTML5, CSS3, JavaScript',
    frameworks: 'React, Next.js, Tailwind CSS, Framer Motion',
    tools: 'Figma, Storybook, Playwright, Vite',
    school: 'IDC / IIT Guwahati',
    degree: 'B.Des in Interaction & UI Engineering',
    eduPeriod: '2018 -- 2022',
    gpa: '8.9/10',
  },
  {
    id: 'cobalt-sidebar-photo',
    name: 'Cobalt Dark Sidebar Photo',
    description: 'Deep cobalt two-column sidebar highlighting your circular headshot, contact info, & core stack.',
    category: 'With Photo',
    style: 'sidebar-dark',
    accentHex: '#1E40AF',
    secondaryHex: '#1E3A8A',
    supportsPhoto: true,
    layoutComment: 'Two-Column Dark Cobalt Sidebar + Photo',
    margin: '0.45in',
    roleHeadline: 'Mobile & Cross-Platform Engineer • Flutter & React Native',
    summaryText: 'Shipping smooth 60fps Android/iOS experiences with offline sync and clean native bridges.',
    expRole: 'Senior Mobile Engineer',
    expCompany: 'SprintPay Mobile',
    expPeriod: 'Jun 2022 -- Present',
    expBullets: [
      'Led Android & iOS UPI payment flow serving 1.8M monthly transactions at 99.94\\% crash-free sessions.',
      'Cut cold startup latency by 41\\% via lazy bundle splitting and SQLite local caching.',
    ],
    projName: 'Offline Field Tracker SDK',
    projStack: 'Kotlin, Swift, React Native',
    projLink: 'https://github.com/example/offline-sdk',
    projBullet: 'Background queue syncs encrypted telemetry reliably on intermittent 2G/3G networks.',
    languages: 'TypeScript, Kotlin, Swift, Dart',
    frameworks: 'React Native, Flutter, Jetpack Compose',
    tools: 'Xcode, Android Studio, Fastlane, Sentry',
    school: 'PES University',
    degree: 'B.Tech in Computer Science',
    eduPeriod: '2018 -- 2022',
    gpa: '8.6/10',
  },
  {
    id: 'terracotta-photo-design',
    name: 'Terracotta Creative Photo Banner',
    description: 'Warm terracotta executive header banner with circular photo designed for Creative, Marketing, & Growth roles.',
    category: 'With Photo',
    style: 'photo-banner-dark',
    accentHex: '#C2410C',
    secondaryHex: '#FFF7ED',
    supportsPhoto: true,
    layoutComment: 'Terracotta Executive Banner + Photo',
    margin: '0.5in',
    roleHeadline: 'Growth Marketing & Content Lead',
    summaryText: 'Full-funnel growth strategist driving organic SEO, lifecycle CRM, and high-converting B2B launches.',
    expRole: 'Growth Marketing Lead',
    expCompany: 'LaunchPad Studio',
    expPeriod: 'Aug 2022 -- Present',
    expBullets: [
      'Scaled organic inbound pipeline 3.1x in 12 months while reducing blended CAC by 24\\%.',
      'Orchestrated 14 product launches generating 95k+ waitlist signups and press coverage.',
    ],
    projName: 'Interactive SaaS Benchmark Hub',
    projStack: 'HubSpot, Webflow, GA4, SQL',
    projLink: 'https://github.com/example/growth-hub',
    projBullet: 'Captured 18k qualified B2B leads via gated industry calculator & automated email drips.',
    languages: 'SQL, HTML/CSS, Python Basics',
    frameworks: 'SEO, Lifecycle CRM, Paid Acquisition',
    tools: 'HubSpot, GA4, Figma, Ahrefs, Notion',
    school: 'Symbiosis Institute of Media & Comm',
    degree: 'BBA / MBA in Digital Marketing & Strategy',
    eduPeriod: '2018 -- 2022',
    gpa: '3.8/4.0',
  },
  {
    id: 'ocean-photo-modern',
    name: 'Ocean Cyan Two-Column Photo',
    description: 'Light cyan-tinted left sidebar with profile headshot alongside clean metric-focused experience cards.',
    category: 'With Photo',
    style: 'sidebar-light',
    accentHex: '#0E7490',
    secondaryHex: '#ECFEFF',
    supportsPhoto: true,
    layoutComment: 'Two-Column Light Cyan Sidebar + Photo',
    margin: '0.45in',
    roleHeadline: 'Cybersecurity & Cloud Security Engineer',
    summaryText: 'Application & cloud security engineer specializing in IAM hardening, SAST/DAST automation, and threat modeling.',
    expRole: 'Security Engineer',
    expCompany: 'ShieldOps Security',
    expPeriod: 'Oct 2022 -- Present',
    expBullets: [
      'Integrated automated SAST, dependency scanning, and secret detection across 140+ repositories.',
      'Led penetration tests & zero-trust IAM least-privilege cleanup eliminating 100\\% stale admin roles.',
    ],
    projName: 'CloudIAM Drift Auditor',
    projStack: 'Python, AWS IAM, OPA Rego',
    projLink: 'https://github.com/example/iam-auditor',
    projBullet: 'Flags overly permissive wildcard policies and drafts minimal scoped JSON diffs.',
    languages: 'Python, Go, Rego, Bash',
    frameworks: 'OWASP, Open Policy Agent, FastAPI',
    tools: 'Burp Suite, Trivy, AWS Security Hub, Terraform',
    school: 'COEP Technological University',
    degree: 'B.Tech in Computer Engineering',
    eduPeriod: '2018 -- 2022',
    gpa: '8.9/10',
    extraSection: {
      path: 'sections/certifications.tex',
      inputName: 'sections/certifications',
      heading: 'Certifications',
      body: 'AWS Certified Security -- Specialty (2024) \\textbar{} Certified Kubernetes Security Specialist (CKS, 2024).',
    },
  },
];

type CoverLetterVisualStyle =
  | 'classic'
  | 'minimal'
  | 'executive'
  | 'accent-stripe'
  | 'sidebar-dark'
  | 'sidebar-light'
  | 'photo-banner-dark'
  | 'photo-banner-tinted';

interface CoverLetterBlueprint {
  id: string;
  name: string;
  description: string;
  category: string;
  style: CoverLetterVisualStyle;
  accentHex: string;
  secondaryHex: string | null;
  supportsPhoto: boolean;
  layoutComment: string;
  margin: string;
  roleHeadline: string;
  targetRole: string;
  companyLine: string;
  salutation: string;
  openingParagraph: string;
  bodyParagraphs: [string, string];
  closingLine: string;
}

function buildCoverLetterFilesAndSource(bp: CoverLetterBlueprint): {
  files: ProjectFile[];
  texSource: string;
  folders: string[];
} {
  const accentHex = bp.accentHex.replace('#', '');
  const secondaryHex = (bp.secondaryHex || '#F8FAFC').replace('#', '');
  const isTwoCol = bp.style === 'sidebar-dark' || bp.style === 'sidebar-light';
  const isDarkSidebar = bp.style === 'sidebar-dark';
  const usesSans =
    bp.style === 'minimal' ||
    bp.style === 'accent-stripe' ||
    bp.style === 'sidebar-dark' ||
    bp.style === 'sidebar-light' ||
    bp.style === 'photo-banner-dark' ||
    bp.style === 'photo-banner-tinted';

  const openingContent = [
    `% Cover Letter Opening`,
    `\\textbf{Hiring Manager} \\\\`,
    `${bp.companyLine}`,
    '\\vspace{8pt}',
    '',
    `${bp.salutation}`,
    '\\vspace{6pt}',
    '',
    `${bp.openingParagraph}`,
    '',
  ].join('\n');

  const bodyContent = [
    `% Core Experience & Impact Highlights`,
    `${bp.bodyParagraphs[0]}`,
    '',
    `${bp.bodyParagraphs[1]}`,
    '',
  ].join('\n');

  const closingContent = [
    `% Cover Letter Closing`,
    `${bp.closingLine}`,
    '\\vspace{10pt}',
    '',
    'Sincerely, \\\\[6pt]',
    '\\textbf{Your Name}',
    '',
  ].join('\n');

  const preamble = [
    `% Template: ${bp.name}`,
    `% Froggie Template ID: ${bp.id}`,
    `% Style: ${bp.layoutComment}`,
    ...(bp.supportsPhoto ? ['% Profile Photo Slot: Upload assets/avatar.png or assets/avatar.jpg'] : []),
    '\\documentclass[11pt,a4paper]{article}',
    `\\usepackage[margin=${bp.margin}]{geometry}`,
    '\\usepackage{xcolor}',
    ...(isTwoCol ? ['\\usepackage{paracol}'] : []),
    ...(isTwoCol || bp.supportsPhoto ? ['\\usepackage{tikz}'] : []),
    ...(bp.supportsPhoto ? ['\\usepackage{graphicx}', '\\graphicspath{{./}{assets/}{images/}}'] : []),
    '\\usepackage{hyperref}',
    `\\definecolor{accent}{HTML}{${accentHex}}`,
    `\\definecolor{secondary}{HTML}{${secondaryHex}}`,
    ...(isDarkSidebar ? ['\\definecolor{sidebarlink}{HTML}{E2E8F0}'] : []),
    '\\hypersetup{colorlinks=true,urlcolor=accent,linkcolor=accent}',
    ...(usesSans ? ['\\renewcommand{\\familydefault}{\\sfdefault}'] : []),
    '\\pagenumbering{gobble}',
    '\\setlength{\\parindent}{0pt}',
    '\\linespread{1.15}',
    ...(isTwoCol
      ? [
          '\\AddToHook{shipout/background}{%',
          '  \\begin{tikzpicture}[remember picture,overlay]%',
          '    \\fill[secondary] (current page.north west) rectangle ([xshift=0.355\\paperwidth]current page.south west);%',
          '  \\end{tikzpicture}%',
          '}',
        ]
      : []),
    ...(bp.supportsPhoto ? [AVATAR_HELPER_MACRO] : []),
  ];

  let bodyLines: string[] = [];

  if (isTwoCol) {
    const textCol = isDarkSidebar ? 'white' : 'black';
    const linkCol = isDarkSidebar ? 'sidebarlink' : 'accent';
    bodyLines = [
      '\\columnratio{0.31}',
      '\\setlength{\\columnsep}{24pt}',
      '\\begin{paracol}{2}',
      '\\raggedright',
      `\\color{${textCol}}`,
      `\\hypersetup{urlcolor=${linkCol}}`,
      ...(bp.supportsPhoto
        ? [
            '\\begin{center}',
            `  \\FroggieAvatar{${isDarkSidebar ? 'white' : 'accent'}}{${isDarkSidebar ? 'white' : 'accent'}}`,
            '\\end{center}',
            '\\vspace{4pt}',
          ]
        : []),
      '% === FROGGIE_HEADER_START ===',
      '{\\Large\\bfseries Your Name} \\\\[3pt]',
      `{\\small\\color{${linkCol}} ${bp.roleHeadline}} \\\\[10pt]`,
      `{\\small\\bfseries\\color{${linkCol}} CONTACT} \\\\[4pt]`,
      '\\small',
      '\\href{mailto:you@example.com}{you@example.com} \\\\[2pt]',
      '+91-98765-43210 \\\\[2pt]',
      'Bengaluru, India',
      '% === FROGGIE_HEADER_END ===',
      '\\switchcolumn',
      '\\raggedright',
      '\\color{black}',
      '\\hypersetup{urlcolor=accent}',
      '\\vspace*{2pt}',
      '\\input{sections/opening}',
      '\\input{sections/body}',
      '\\input{sections/closing}',
      '\\end{paracol}',
    ];
  } else if (bp.style === 'photo-banner-dark' || bp.style === 'photo-banner-tinted') {
    const darkBanner = bp.style === 'photo-banner-dark';
    const boxBg = darkBanner ? 'accent' : 'secondary';
    const boxText = darkBanner ? 'white' : 'black';
    const roleText = darkBanner ? 'white' : 'accent';
    const ring = darkBanner ? 'white' : 'accent';

    bodyLines = [
      '% === FROGGIE_HEADER_START ===',
      '\\setlength{\\fboxsep}{12pt}',
      `\\noindent\\colorbox{${boxBg}}{\\makebox[\\dimexpr\\textwidth-2\\fboxsep\\relax][l]{%`,
      `  \\color{${boxText}}\\hypersetup{urlcolor=${boxText}}%`,
      '  \\begin{minipage}[c]{0.75\\linewidth}',
      '    {\\LARGE\\bfseries Your Name} \\\\[3pt]',
      `    {\\small\\color{${roleText}} ${bp.roleHeadline}} \\\\[5pt]`,
      '    {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}',
      '  \\end{minipage}\\hfill',
      '  \\begin{minipage}[c]{0.20\\linewidth}',
      `    \\raggedleft\\FroggieAvatar{${ring}}{${ring}}`,
      '  \\end{minipage}%',
      '}}',
      '\\vspace{12pt}',
      '% === FROGGIE_HEADER_END ===',
      '',
      '\\input{sections/opening}',
      '\\input{sections/body}',
      '\\input{sections/closing}',
    ];
  } else {
    const hasTopStripe = bp.style === 'accent-stripe';
    const isCentered = bp.style === 'classic' || bp.style === 'executive';
    const envName = isCentered ? 'center' : 'flushleft';
    const ruleColor = hasTopStripe ? '\\color{accent}' : '';
    const namePrefix = hasTopStripe ? '\\color{accent}' : '';

    bodyLines = [
      '% === FROGGIE_HEADER_START ===',
      ...(hasTopStripe ? ['\\noindent\\textcolor{accent}{\\rule{\\linewidth}{4pt}}\\\\[6pt]'] : []),
      `\\begin{${envName}}`,
      `  {\\LARGE\\bfseries${namePrefix} Your Name} \\\\[3pt]`,
      `  {\\small ${bp.roleHeadline}} \\\\[2pt]`,
      '  {\\small \\href{mailto:you@example.com}{you@example.com} \\textbar{} +91-98765-43210 \\textbar{} Bengaluru, India}',
      `\\end{${envName}}`,
      ...(bp.style === 'executive'
        ? ['\\hrule\\vspace{1pt}\\hrule']
        : [`{${ruleColor}\\hrule}`]),
      '\\vspace{10pt}',
      '% === FROGGIE_HEADER_END ===',
      '',
      '\\input{sections/opening}',
      '\\input{sections/body}',
      '\\input{sections/closing}',
    ];
  }

  const mainContent = [
    ...preamble,
    '',
    '\\begin{document}',
    ...bodyLines,
    '\\end{document}',
    '',
  ].join('\n');

  const files: ProjectFile[] = [
    { path: 'main.tex', content: mainContent },
    { path: 'sections/opening.tex', content: openingContent },
    { path: 'sections/body.tex', content: bodyContent },
    { path: 'sections/closing.tex', content: closingContent },
  ];

  const texSource = mainContent
    .replace('\\input{sections/opening}', openingContent.trim())
    .replace('\\input{sections/body}', bodyContent.trim())
    .replace('\\input{sections/closing}', closingContent.trim())
    .replace(/\n{3,}/g, '\n\n');

  return { files, texSource, folders: ['sections'] };
}

const COVER_LETTER_BLUEPRINTS: CoverLetterBlueprint[] = [
  {
    id: 'cl-classic',
    name: 'Classic Formal Letter',
    description: 'Traditional black-and-white ATS-friendly cover letter with crisp typography and structured paragraph spacing.',
    category: 'Cover Letter • Simple',
    style: 'classic',
    accentHex: '#171D16',
    secondaryHex: null,
    supportsPhoto: false,
    layoutComment: 'Classic Serif Cover Letter',
    margin: '0.75in',
    roleHeadline: 'Software Engineer',
    targetRole: 'Senior Software Engineer',
    companyLine: 'Engineering Hiring Team --- Platform Division',
    salutation: 'Dear Hiring Manager,',
    openingParagraph:
      'I am writing to express strong interest in the Senior Software Engineer opening on your Platform team. Across four years building high-availability TypeScript and PostgreSQL services, I have consistently reduced API latency while raising release reliability.',
    bodyParagraphs: [
      'In my current role, I architected automated rate-limiting and distributed caching pipelines that handled over 1.2M daily requests with 99.98\\% uptime. Beyond raw throughput, I partnered closely with product and infrastructure leads to keep schemas clean and zero-downtime migrations routine.',
      'I admire your engineering culture around ownership and pragmatic system design, and I would welcome the chance to contribute immediately to your core roadmap.',
    ],
    closingLine: 'Thank you for your time and consideration. I look forward to speaking with your team soon.',
  },
  {
    id: 'cl-minimal',
    name: 'Minimal Swiss Cover Letter',
    description: 'Ultra-clean typographic cover letter with generous margins and effortless scannability for startups and tech teams.',
    category: 'Cover Letter • Simple',
    style: 'minimal',
    accentHex: '#1F2937',
    secondaryHex: null,
    supportsPhoto: false,
    layoutComment: 'Minimal Modern Sans Cover Letter',
    margin: '0.8in',
    roleHeadline: 'Full-Stack Developer',
    targetRole: 'Full-Stack Product Engineer',
    companyLine: 'Product Engineering Team --- SaaS Growth Group',
    salutation: 'Hello Hiring Team,',
    openingParagraph:
      'I am excited to apply for the Full-Stack Product Engineer position. With deep experience spanning React, TypeScript, and Node.js APIs, I enjoy turning ambiguous customer workflows into fast, polished interfaces backed by resilient services.',
    bodyParagraphs: [
      'Recently, I led an end-to-end checkout and onboarding overhaul that lifted conversion by 19\\% and cut client bundle weight by 34\\%. I pair fast frontend iteration with strong telemetry, automated E2E tests, and clear API contracts.',
      'Your focus on user-centric craftsmanship matches how I work best, and I am eager to bring this momentum to your product engineering group.',
    ],
    closingLine: 'I appreciate your consideration and look forward to connecting for an introductory conversation.',
  },
  {
    id: 'cl-executive-clean',
    name: 'Executive Formal Monochrome',
    description: 'Authoritative single-column executive cover letter tailored for Principal Engineer, Architect, and Consulting roles.',
    category: 'Cover Letter • Simple',
    style: 'executive',
    accentHex: '#111827',
    secondaryHex: null,
    supportsPhoto: false,
    layoutComment: 'Executive Double-Rule Cover Letter',
    margin: '0.75in',
    roleHeadline: 'Staff Systems Architect',
    targetRole: 'Principal / Staff Software Architect',
    companyLine: 'Executive Engineering Leadership',
    salutation: 'Dear Engineering Leadership,',
    openingParagraph:
      'I am pleased to submit my candidacy for the Staff Software Architect role. Over nine years designing multi-region financial and SaaS architectures, I have helped engineering organizations scale cleanly from early growth to enterprise SLAs.',
    bodyParagraphs: [
      'Most recently, I guided our migration to event-driven settlement microservices, reducing cloud infrastructure spend by 31\\% while mentoring 18 engineers across four squads through architecture reviews and RFC standards.',
      'I look forward to bringing structured technical leadership, cross-org alignment, and pragmatic execution to your next chapter of platform growth.',
    ],
    closingLine: 'Thank you for reviewing my background; I welcome a strategic conversation at your convenience.',
  },
  {
    id: 'cl-emerald-modern',
    name: 'Emerald Accent Letterhead',
    description: 'Fresh emerald header accent bar paired with clean modern letterhead styling for Software & Product applicants.',
    category: 'Cover Letter • Colored',
    style: 'accent-stripe',
    accentHex: '#059669',
    secondaryHex: '#ECFDF5',
    supportsPhoto: false,
    layoutComment: 'Emerald Top Accent Letterhead',
    margin: '0.7in',
    roleHeadline: 'Backend \\& Cloud Engineer',
    targetRole: 'Senior Backend Engineer',
    companyLine: 'Core Infrastructure Team',
    salutation: 'Dear Hiring Team,',
    openingParagraph:
      'I am thrilled to apply for the Senior Backend Engineer role. Having scaled Node.js, Go, and PostgreSQL microservices under demanding traffic spikes, I see a strong match between my production track record and your infrastructure priorities.',
    bodyParagraphs: [
      'At my recent company, I redesigned slow analytical queries and background worker queues, slashing p95 tail latency by 54\\% during peak billing windows. I also introduced repeatable deployment verification checks across staging and production.',
      'Your commitment to operational excellence strongly resonates with me, and I would love to help strengthen your core API reliability.',
    ],
    closingLine: 'Thank you very much for your consideration. I look forward to discussing how I can contribute.',
  },
  {
    id: 'cl-indigo-letterhead',
    name: 'Indigo Executive Banner Letter',
    description: 'Polished indigo letterhead styling balanced with crisp modern readability for AI, ML, and Product roles.',
    category: 'Cover Letter • Colored',
    style: 'accent-stripe',
    accentHex: '#4F46E5',
    secondaryHex: '#EEF2FF',
    supportsPhoto: false,
    layoutComment: 'Indigo Accent Letterhead',
    margin: '0.7in',
    roleHeadline: 'Applied AI \\& Platform Engineer',
    targetRole: 'AI Systems Engineer',
    companyLine: 'Applied Intelligence Group',
    salutation: 'Dear Applied AI Team,',
    openingParagraph:
      'I am excited to express interest in the AI Systems Engineer role. My work bridges low-latency LLM orchestration, deterministic evaluation harnesses, and production backend APIs that deliver measurable business impact.',
    bodyParagraphs: [
      'Over the past two years, I built structured JSON inference pipelines, multi-model fallback routing, and retrieval grounding checks that improved answer accuracy by 28\\% while cutting inference token spend by 41\\%.',
      'I am eager to help your team turn frontier foundation models into reliable, latency-predictable customer features.',
    ],
    closingLine: 'Thank you for your time—I welcome the chance to discuss your upcoming AI roadmap together.',
  },
  {
    id: 'cl-teal-sidebar',
    name: 'Teal Two-Column Cover Letter',
    description: 'Distinctive dark teal left contact sidebar paired with spacious right-hand letter body column.',
    category: 'Cover Letter • Colored',
    style: 'sidebar-dark',
    accentHex: '#0F766E',
    secondaryHex: '#134E4A',
    supportsPhoto: false,
    layoutComment: 'Teal Dark Sidebar Cover Letter',
    margin: '0.5in',
    roleHeadline: 'DevOps \\& SRE Specialist',
    targetRole: 'Senior Site Reliability Engineer',
    companyLine: 'Cloud Reliability Engineering',
    salutation: 'Dear SRE Hiring Manager,',
    openingParagraph:
      'I am writing to apply for the Senior Site Reliability Engineer opening. My background combines Terraform infrastructure automation, Kubernetes observability, and calm incident leadership across 99.99\\% availability targets.',
    bodyParagraphs: [
      'In my previous role, I automated multi-cluster canary rollouts and eliminated manual runbook bottlenecks, cutting mean time to recovery (MTTR) from 42 minutes to under 7 minutes across 60+ services.',
      'I am excited to bring proactive reliability engineering and crisp tooling directly to your cloud platform.',
    ],
    closingLine: 'I appreciate your time and look forward to discussing your infrastructure reliability goals.',
  },
  {
    id: 'cl-crimson-tech',
    name: 'Crimson Bold Engineering Letter',
    description: 'Sharp crimson-accented header rule with confident contemporary typography for competitive engineering roles.',
    category: 'Cover Letter • Colored',
    style: 'accent-stripe',
    accentHex: '#BE123C',
    secondaryHex: '#FFF1F2',
    supportsPhoto: false,
    layoutComment: 'Crimson Bold Accent Letter',
    margin: '0.7in',
    roleHeadline: 'Frontend Architect \\& UI Engineer',
    targetRole: 'Lead Frontend Engineer',
    companyLine: 'Design Systems \\& Web Experience',
    salutation: 'Dear Frontend Leadership,',
    openingParagraph:
      'I am excited to apply for the Lead Frontend Engineer role. I specialize in accessible design systems, snappy React state management, and performance-tuned web applications that feel effortless on every screen size.',
    bodyParagraphs: [
      'Across recent launches, I led component library unification across four product teams, improved Lighthouse performance scores from 68 to 97, and eliminated layout shifts across complex real-time editors.',
      'Your investment in visual craft and engineering rigor makes this role an ideal fit for my strengths.',
    ],
    closingLine: 'Thank you for considering my application; I hope to chat with your team soon.',
  },
  {
    id: 'cl-navy-photo',
    name: 'Navy Executive Photo Letter',
    description: 'Deep navy corporate header banner featuring circular portrait frame and authoritative letterhead balance.',
    category: 'Cover Letter • With Photo',
    style: 'photo-banner-dark',
    accentHex: '#1E3A8A',
    secondaryHex: '#EFF6FF',
    supportsPhoto: true,
    layoutComment: 'Navy Banner + Portrait Cover Letter',
    margin: '0.6in',
    roleHeadline: 'Product Manager --- FinTech',
    targetRole: 'Senior Product Manager',
    companyLine: 'Payments \\& Merchant Experience',
    salutation: 'Dear Hiring Committee,',
    openingParagraph:
      'I am pleased to apply for the Senior Product Manager role within your Payments organization. With six years shipping B2B financial products, I combine crisp analytical rigor with empathetic customer discovery.',
    bodyParagraphs: [
      'Recently, I owned onboarding and instant reconciliation workflows for 45k+ merchants, lifting activation by 22\\% while collaborating tightly with engineering, compliance, and risk teams to ship cleanly ahead of regulatory deadlines.',
      'I look forward to bringing customer-obsessed execution and clear prioritization to your product roadmap.',
    ],
    closingLine: 'Thank you for your consideration. I would welcome the opportunity to discuss your product vision.',
  },
  {
    id: 'cl-plum-photo',
    name: 'Plum Modern Studio Photo Letter',
    description: 'Soft plum letterhead strip with circular portrait badge tailored for Design, UX Research, and Creative leads.',
    category: 'Cover Letter • With Photo',
    style: 'photo-banner-tinted',
    accentHex: '#6D28D9',
    secondaryHex: '#F5F3FF',
    supportsPhoto: true,
    layoutComment: 'Plum Tint + Portrait Cover Letter',
    margin: '0.6in',
    roleHeadline: 'Senior Product Designer',
    targetRole: 'Lead Product Designer',
    companyLine: 'Product Design Studio',
    salutation: 'Dear Design Hiring Team,',
    openingParagraph:
      'I am thrilled to express interest in the Lead Product Designer position. Across five years designing enterprise SaaS workflows, I have championed clean typography, intuitive IA, and close designer-engineer collaboration.',
    bodyParagraphs: [
      'In my current role, I redesigned our core workspace navigation and interactive preview journeys, improving task completion speed by 37\\% across desktop and mobile cohorts while scaling a multi-theme token system.',
      'Your brand clarity and high bar for interaction quality inspire me, and I would love to contribute directly.',
    ],
    closingLine: 'Warm regards and thank you for your time—I look forward to sharing my portfolio live.',
  },
  {
    id: 'cl-slate-photo',
    name: 'Ocean Slate Two-Column Photo Letter',
    description: 'Clean light sky-blue contact rail with circular headshot paired alongside refined cover letter typography.',
    category: 'Cover Letter • With Photo',
    style: 'sidebar-light',
    accentHex: '#0369A1',
    secondaryHex: '#F0F9FF',
    supportsPhoto: true,
    layoutComment: 'Two-Column Light Blue Sidebar + Photo Letter',
    margin: '0.5in',
    roleHeadline: 'Data Scientist \\& Analytics Lead',
    targetRole: 'Senior Data Scientist',
    companyLine: 'Decision Science \\& ML Group',
    salutation: 'Dear Hiring Manager,',
    openingParagraph:
      'I am excited to apply for the Senior Data Scientist role. My work connects causal experimentation, forecasting models, and clear executive storytelling to unlock measurable revenue and retention gains.',
    bodyParagraphs: [
      'Over recent quarters, I built churn-propensity scoring and experimentation frameworks across 800k active accounts, driving an 11\\% uplift in annual renewals while automating clean monitoring pipelines in SQL and Python.',
      'I am eager to help your Decision Science team turn rich behavioral signals into high-confidence product bets.',
    ],
    closingLine: 'Thank you for reviewing my letter; I look forward to connecting with your team.',
  },
];

export function getCoverLetterSeedTemplates(): SeedTemplateRecord[] {
  return COVER_LETTER_BLUEPRINTS.map((bp) => {
    const built = buildCoverLetterFilesAndSource(bp);
    return {
      id: bp.id,
      name: bp.name,
      description: bp.description,
      category: bp.category,
      document_kind: 'cover-letter',
      thumbnail_url: null,
      tex_source: built.texSource,
      files: built.files,
      entry_file: 'main.tex',
      folders: built.folders,
      accent_hex: bp.accentHex,
      secondary_hex: bp.secondaryHex,
      supports_photo: bp.supportsPhoto,
      is_published: true,
    };
  });
}

export function getSeedTemplates(): SeedTemplateRecord[] {
  const resumeRecords = BLUEPRINTS.map((bp) => {
    const built = buildFilesAndSource(bp);
    return {
      id: bp.id,
      name: bp.name,
      description: bp.description,
      category: bp.category,
      document_kind: 'resume' as const,
      thumbnail_url: null,
      tex_source: built.texSource,
      files: built.files,
      entry_file: 'main.tex',
      folders: built.folders,
      accent_hex: bp.accentHex,
      secondary_hex: bp.secondaryHex,
      supports_photo: bp.supportsPhoto,
      is_published: true,
    };
  });

  return [...resumeRecords, ...getCoverLetterSeedTemplates()];
}

export function getAllBuiltInTemplates(): SeedTemplateRecord[] {
  return [
    ...getSeedTemplates(),
    ...getResearchPaperSeedTemplates(),
    ...getBookSeedTemplates(),
    ...getAcademicSeedTemplates(),
    ...getPresentationSeedTemplates(),
    ...getCertificateSeedTemplates(),
  ];
}
