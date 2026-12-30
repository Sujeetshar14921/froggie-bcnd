import type { ProjectFile } from '../../types/domain.js';
import type { SeedTemplateRecord } from '../defaultTemplates.js';
import { toCachedTexText } from './templateTexHelpers.js';

export interface CertificateBlueprint {
  id: string;
  name: string;
  description: string;
  category: string;
  style: 'emerald-gold-frame' | 'royal-navy-crest';
  accentHex: string;
  secondaryHex: string;
  highlightHex: string;
  organizationName: string;
  credentialBanner: string;
  certificateHeading: string;
  introPhrase: string;
  recipientName: string;
  achievementTitle: string;
  citationBody: string;
  highlights: [string, string, string];
  issuedDate: string;
  credentialId: string;
  sealLabel: string;
  signatoryLeftName: string;
  signatoryLeftRole: string;
  signatoryRightName: string;
  signatoryRightRole: string;
}

function buildCertificateTex(bp: CertificateBlueprint): {
  texSource: string;
  files: ProjectFile[];
  folders: string[];
} {
  const esc = toCachedTexText;

  const frameOverlay =
    bp.style === 'emerald-gold-frame'
      ? [
          '\\begin{tikzpicture}[remember picture,overlay]',
          '  \\fill[ctSoft!55] (current page.south west) rectangle (current page.north east);',
          '  \\fill[white] ([xshift=0.35in,yshift=0.35in]current page.south west) rectangle ([xshift=-0.35in,yshift=-0.35in]current page.north east);',
          '  \\draw[ctAccent, line width=3pt] ([xshift=0.35in,yshift=0.35in]current page.south west) rectangle ([xshift=-0.35in,yshift=-0.35in]current page.north east);',
          '  \\draw[ctGold, line width=1.1pt] ([xshift=0.47in,yshift=0.47in]current page.south west) rectangle ([xshift=-0.47in,yshift=-0.47in]current page.north east);',
          '  \\fill[ctAccent] (current page.north west) -- ([xshift=1.35in]current page.north west) -- ([yshift=-1.35in]current page.north west) -- cycle;',
          '  \\fill[ctGold!90] ([xshift=1.35in]current page.north west) -- ([xshift=1.52in]current page.north west) -- ([yshift=-1.52in]current page.north west) -- ([yshift=-1.35in]current page.north west) -- cycle;',
          '  \\fill[ctAccent] (current page.south east) -- ([xshift=-1.35in]current page.south east) -- ([yshift=1.35in]current page.south east) -- cycle;',
          '  \\fill[ctGold!90] ([xshift=-1.35in]current page.south east) -- ([xshift=-1.52in]current page.south east) -- ([yshift=1.52in]current page.south east) -- ([yshift=1.35in]current page.south east) -- cycle;',
          '\\end{tikzpicture}',
        ]
      : [
          '\\begin{tikzpicture}[remember picture,overlay]',
          '  \\fill[ctSoft!40] (current page.south west) rectangle (current page.north east);',
          '  \\fill[white] ([xshift=0.32in,yshift=0.32in]current page.south west) rectangle ([xshift=-0.32in,yshift=-0.32in]current page.north east);',
          '  \\fill[ctAccent] ([xshift=0.32in,yshift=-0.32in]current page.north west) rectangle ([xshift=-0.32in,yshift=-1.28in]current page.north east);',
          '  \\fill[ctGold] ([xshift=0.32in,yshift=-1.28in]current page.north west) rectangle ([xshift=-0.32in,yshift=-1.34in]current page.north east);',
          '  \\draw[ctAccent, line width=2.2pt] ([xshift=0.32in,yshift=0.32in]current page.south west) rectangle ([xshift=-0.32in,yshift=-0.32in]current page.north east);',
          '  \\draw[ctAccent!35, line width=0.8pt] ([xshift=0.45in,yshift=0.45in]current page.south west) rectangle ([xshift=-0.45in,yshift=-0.45in]current page.north east);',
          '\\end{tikzpicture}',
        ];

  const topHeader =
    bp.style === 'royal-navy-crest'
      ? [
          '\\vspace*{0.1in}',
          '\\begin{center}',
          `  {\\footnotesize\\bfseries\\color{white!90} ${esc(bp.organizationName)}} \\\\[4pt]`,
          `  {\\fontsize{17}{20}\\selectfont\\sffamily\\color{white} ${esc(bp.certificateHeading)}}`,
          '\\end{center}',
          '\\vspace{0.28in}',
        ]
      : [
          '\\vspace*{0.22in}',
          '\\begin{center}',
          `  {\\footnotesize\\bfseries\\color{ctAccent} ${esc(bp.organizationName)}} \\\\[5pt]`,
          `  {\\fontsize{17}{20}\\selectfont\\sffamily\\color{ctInk} ${esc(bp.certificateHeading)}} \\\\[4pt]`,
          `  {\\scriptsize\\bfseries\\color{ctGold} \\rule{1.2in}{0.8pt} \\hspace{6pt} ${esc(bp.credentialBanner)} \\hspace{6pt} \\rule{1.2in}{0.8pt}}`,
          '\\end{center}',
          '\\vspace{0.16in}',
        ];

  const citationSectionContent = [
    '% Modular Certificate Citation & Highlights',
    '\\begin{center}',
    `  {\\footnotesize\\scshape\\color{ctMuted} ${esc(bp.introPhrase)}} \\\\[8pt]`,
    `  {\\fontsize{17}{22}\\selectfont\\sffamily\\bfseries\\color{ctAccent} ${esc(bp.recipientName)}} \\\\[6pt]`,
    '  \\noindent{\\color{ctGold}\\rule{4.6in}{0.9pt}} \\\\[8pt]',
    `  {\\normalsize\\bfseries\\color{ctInk} ${esc(bp.achievementTitle)}} \\\\[6pt]`,
    '  \\begin{minipage}{8.2in}',
    '    \\begin{center}',
    `      {\\small\\color{ctMuted} ${esc(bp.citationBody)}}`,
    '    \\end{center}',
    '  \\end{minipage}',
    '\\end{center}',
    '\\vspace{0.12in}',
    '\\begin{center}',
    '\\begin{minipage}{8.6in}',
    '  \\begin{tcolorbox}[colback=ctSoft,colframe=ctAccent!40,boxrule=0.7pt,arc=3pt,left=10pt,right=10pt,top=6pt,bottom=6pt]',
    '    \\centering',
    `    {\\footnotesize\\bfseries\\color{ctAccent} Verified Distinction:} {\\footnotesize\\color{ctInk} ${bp.highlights.map((h) => esc(h)).join(' \\textbullet{} ')}}`,
    '  \\end{tcolorbox}',
    '\\end{minipage}',
    '\\end{center}',
  ].join('\n');

  const signatureAndSealFooter = [
    '\\vfill',
    '\\begin{center}',
    '\\begin{minipage}{9.3in}',
    '  \\begin{minipage}[b]{0.33\\textwidth}',
    '    \\begin{center}',
    `      {\\small\\bfseries\\color{ctInk} ${esc(bp.signatoryLeftName)}} \\\\[2pt]`,
    '      {\\color{ctMuted}\\rule{2.3in}{0.6pt}} \\\\[3pt]',
    `      {\\scriptsize\\color{ctMuted} ${esc(bp.signatoryLeftRole)}} \\\\[2pt]`,
    `      {\\scriptsize\\bfseries\\color{ctAccent} Issued: ${esc(bp.issuedDate)}}`,
    '    \\end{center}',
    '  \\end{minipage}\\hfill',
    '  \\begin{minipage}[b]{0.26\\textwidth}',
    '    \\begin{center}',
    '      \\begin{tikzpicture}',
    '        \\fill[ctSoft] (0,0) circle (0.62in);',
    '        \\draw[ctGold, line width=1.6pt] (0,0) circle (0.62in);',
    '        \\draw[ctAccent, line width=0.9pt, dashed] (0,0) circle (0.50in);',
    `        \\node[align=center,font=\\scriptsize\\bfseries,text=ctAccent] at (0,0.06) {${esc(bp.sealLabel)}};`,
    `        \\node[align=center,font=\\tiny\\bfseries,text=ctMuted] at (0,-0.22) {${esc(bp.credentialId)}};`,
    '      \\end{tikzpicture}',
    '    \\end{center}',
    '  \\end{minipage}\\hfill',
    '  \\begin{minipage}[b]{0.33\\textwidth}',
    '    \\begin{center}',
    `      {\\small\\bfseries\\color{ctInk} ${esc(bp.signatoryRightName)}} \\\\[2pt]`,
    '      {\\color{ctMuted}\\rule{2.3in}{0.6pt}} \\\\[3pt]',
    `      {\\scriptsize\\color{ctMuted} ${esc(bp.signatoryRightRole)}} \\\\[2pt]`,
    `      {\\scriptsize\\bfseries\\color{ctAccent} ID: ${esc(bp.credentialId)}}`,
    '    \\end{center}',
    '  \\end{minipage}',
    '\\end{minipage}',
    '\\end{center}',
    '\\vspace*{0.42in}',
  ].join('\n');

  const texSource = [
    `% Froggie Certificate Template: ${bp.name}`,
    '\\documentclass[10pt]{article}',
    '\\usepackage[paperwidth=11.69in,paperheight=8.27in,margin=0.45in]{geometry}',
    '\\usepackage{tcolorbox,tikz,xcolor}',
    '',
    `\\definecolor{ctAccent}{HTML}{${bp.accentHex.replace('#', '')}}`,
    `\\definecolor{ctSoft}{HTML}{${bp.secondaryHex.replace('#', '')}}`,
    `\\definecolor{ctGold}{HTML}{${bp.highlightHex.replace('#', '')}}`,
    '\\definecolor{ctInk}{HTML}{171D16}',
    '\\definecolor{ctMuted}{HTML}{475569}',
    '',
    '\\setlength{\\parindent}{0pt}',
    '\\setlength{\\parskip}{0pt}',
    '\\pagestyle{empty}',
    '',
    '\\begin{document}',
    ...frameOverlay,
    ...topHeader,
    '\\input{sections/citation.tex}',
    signatureAndSealFooter,
    '\\end{document}',
    '',
  ].join('\n');

  const files: ProjectFile[] = [
    { path: 'main.tex', content: texSource },
    { path: 'sections/citation.tex', content: citationSectionContent },
  ];

  return { texSource, files, folders: ['sections'] };
}

const CERTIFICATE_BLUEPRINTS: CertificateBlueprint[] = [
  {
    id: 'ct-emerald-excellence',
    name: 'Emerald Gold Excellence Certificate',
    description:
      'Landscape A4 certificate of achievement with emerald-gold double border, official seal badge, and dual signatories.',
    category: 'Certificate • Award',
    style: 'emerald-gold-frame',
    accentHex: '#047857',
    secondaryHex: '#ECFDF5',
    highlightHex: '#B45309',
    organizationName: 'FROGGIE INSTITUTE OF ENGINEERING & RESEARCH EXCELLENCE',
    credentialBanner: 'OFFICIAL HONORS CITATION',
    certificateHeading: 'CERTIFICATE OF EXCELLENCE',
    introPhrase: 'THIS DOCUMENT PROUDLY RECOGNIZES THAT',
    recipientName: 'Aarav Sharma',
    achievementTitle: 'Outstanding Capstone Architecture & Systems Innovation',
    citationBody:
      'In recognition of exemplary engineering execution, fault-tolerant distributed design, and technical mentorship demonstrated during the 2026 Annual Engineering Symposium.',
    highlights: [
      'Rank \\#1 Systems Track',
      '99.98\\% Benchmark Uptime',
      'Open-Source Artifact Distinction',
    ],
    issuedDate: 'December 30, 2026',
    credentialId: 'FRG-AWD-2026-841',
    sealLabel: 'VERIFIED SEAL',
    signatoryLeftName: 'Dr. Ananya Deshmukh',
    signatoryLeftRole: 'Dean of Engineering Programs',
    signatoryRightName: 'Vikramjit Rao',
    signatoryRightRole: 'Chair, Evaluation Committee',
  },
  {
    id: 'ct-royal-completion',
    name: 'Royal Navy Completion Certificate',
    description:
      'Structured landscape completion diploma with navy header ribbon, verified credential ID, and curriculum distinction bar.',
    category: 'Certificate • Completion',
    style: 'royal-navy-crest',
    accentHex: '#1E3A8A',
    secondaryHex: '#EFF6FF',
    highlightHex: '#D97706',
    organizationName: 'FROGGIE ACADEMY • PROFESSIONAL CREDENTIAL BOARD',
    credentialBanner: 'ACCREDITED CURRICULUM',
    certificateHeading: 'CERTIFICATE OF COMPLETION',
    introPhrase: 'IS HEREBY AWARDED TO',
    recipientName: 'Priya Nair',
    achievementTitle: 'Applied Machine Learning, LLMs & Production LaTeX Tooling',
    citationBody:
      'For successfully completing all 120 instructional hours, graded architecture assessments, and live production engineering evaluations with honors distinction.',
    highlights: [
      '120 Hours Verified',
      'Score: 96.4\\% Overall',
      'Full Capstone Defence Cleared',
    ],
    issuedDate: 'December 30, 2026',
    credentialId: 'FRG-CMP-2026-509',
    sealLabel: 'OFFICIAL AWARD',
    signatoryLeftName: 'Prof. R. Subramanian',
    signatoryLeftRole: 'Director of Academic Curriculum',
    signatoryRightName: 'Neha Kulkarni',
    signatoryRightRole: 'Principal Faculty Lead',
  },
];

export function getCertificateSeedTemplates(): SeedTemplateRecord[] {
  return CERTIFICATE_BLUEPRINTS.map((bp) => {
    const built = buildCertificateTex(bp);
    return {
      id: bp.id,
      name: bp.name,
      description: bp.description,
      category: bp.category,
      document_kind: 'certificate',
      thumbnail_url: null,
      tex_source: built.texSource,
      files: built.files,
      entry_file: 'main.tex',
      folders: built.folders,
      accent_hex: bp.accentHex,
      secondary_hex: bp.secondaryHex,
      supports_photo: false,
      is_published: true,
    };
  });
}
