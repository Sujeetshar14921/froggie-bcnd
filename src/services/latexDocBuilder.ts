import type { ProjectFile, ResumeDocument, SectionId } from '../types/domain.js';

export function escapeLatex(text: string): string {
  return text
    .replace(/\\/g, '\\textbackslash{}')
    .replace(/([&%$#_{}])/g, '\\$1')
    .replace(/~/g, '\\textasciitilde{}')
    .replace(/\^/g, '\\textasciicircum{}');
}

const SECTION_LABEL_MAP: Record<string, string> = {
  personal: 'Personal Details',
  links: 'Links',
  summary: 'Summary',
  education: 'Education',
  experience: 'Experience',
  projects: 'Projects',
  skills: 'Skills',
  certifications: 'Certifications',
  achievements: 'Achievements',
};

function sectionLabel(secId: SectionId, doc: ResumeDocument): string {
  if (secId.startsWith('custom:')) {
    const cid = secId.slice('custom:'.length);
    return doc.data.custom.find((c) => c.id === cid)?.heading.trim() || 'Custom Section';
  }
  return doc.sectionLabels?.[secId as keyof typeof doc.sectionLabels] || SECTION_LABEL_MAP[secId] || secId;
}

export function renderSectionLatex(secId: SectionId, doc: ResumeDocument): string[] {
  const { summary, education, experience, projects, skills, certifications, achievements, custom } = doc.data;
  const title = escapeLatex(sectionLabel(secId, doc));

  if (secId.startsWith('custom:')) {
    const cid = secId.slice('custom:'.length);
    const item = custom.find((c) => c.id === cid);
    if (!item || (!item.heading.trim() && !item.items.trim())) return [];
    const lines = item.items.split('\n').map((l) => l.trim()).filter(Boolean);
    const bullets = lines.filter((l) => l.startsWith('•') || l.startsWith('- '));
    if (bullets.length > 0 && bullets.length === lines.length) {
      return [
        `\\section*{${title}}`,
        '\\begin{itemize}',
        ...bullets.map((b) => `  \\item ${escapeLatex(b.replace(/^[•-]\s*/, ''))}`),
        '\\end{itemize}',
      ];
    }
    return [`\\section*{${title}}`, lines.map((l) => escapeLatex(l)).join(' \\\\\n')];
  }

  switch (secId) {
    case 'personal':
    case 'links':
      return [];
    case 'summary':
      return summary.trim() ? [`\\section*{${title}}`, escapeLatex(summary.trim())] : [];
    case 'education':
      return education.length
        ? [
            `\\section*{${title}}`,
            ...education.map(
              (e) =>
                `\\textbf{${escapeLatex(e.school)}} \\hfill ${escapeLatex(e.period)} \\\\\n${escapeLatex(e.degree)}${e.gpa ? ` (GPA: ${escapeLatex(e.gpa)})` : ''}`,
            ),
          ]
        : [];
    case 'experience':
      return experience.length
        ? [
            `\\section*{${title}}`,
            ...experience.flatMap((ex) => {
              const bullets = ex.bullets
                .split('\n')
                .map((b) => b.trim())
                .filter(Boolean)
                .map((b) => `  \\item ${escapeLatex(b)}`);
              return [
                `\\textbf{${escapeLatex(ex.role)} --- ${escapeLatex(ex.company)}} \\hfill ${escapeLatex(ex.period)}`,
                ...(bullets.length ? ['\\begin{itemize}', ...bullets, '\\end{itemize}'] : []),
              ];
            }),
          ]
        : [];
    case 'projects':
      return projects.length
        ? [
            `\\section*{${title}}`,
            ...projects.map(
              (pr) =>
                `\\textbf{${escapeLatex(pr.name)}} (${escapeLatex(pr.stack)})${pr.bullets ? ` \\\\\n${escapeLatex(pr.bullets)}` : ''}`,
            ),
          ]
        : [];
    case 'skills':
      if (!skills.languages && !skills.frameworks && !skills.tools) return [];
      return [
        `\\section*{${title}}`,
        ...(skills.languages ? [`\\textbf{Languages:} ${escapeLatex(skills.languages)} \\\\`] : []),
        ...(skills.frameworks ? [`\\textbf{Frameworks:} ${escapeLatex(skills.frameworks)} \\\\`] : []),
        ...(skills.tools ? [`\\textbf{Tools:} ${escapeLatex(skills.tools)}`] : []),
      ];
    case 'certifications':
      return certifications.length
        ? [
            `\\section*{${title}}`,
            ...certifications.map(
              (c) => `\\textbf{${escapeLatex(c.name)}} --- ${escapeLatex(c.issuer)} (${escapeLatex(c.year)})`,
            ),
          ]
        : [];
    case 'achievements':
      return achievements.length
        ? [
            `\\section*{${title}}`,
            ...achievements.map((a) => `\\textbf{${escapeLatex(a.title)}} --- ${escapeLatex(a.detail)}`),
          ]
        : [];
    default:
      return [];
  }
}

export function generateMonolithicLatex(doc: ResumeDocument): string {
  const { personal, links } = doc.data;
  const fontSize = doc.template === 'compact' ? '9pt' : '10pt';
  const margin = doc.template === 'compact' ? '0.45in' : '0.6in';
  const align = doc.template === 'minimal' ? 'flushleft' : 'center';

  const linkJoined = links
    .map((l) =>
      l.url && /^https?:\/\//i.test(l.url)
        ? `\\href{${l.url}}{${escapeLatex(l.label)}}`
        : escapeLatex(l.label),
    )
    .filter(Boolean)
    .join(' $|$ ');
  const contact = [
    escapeLatex(personal.email),
    escapeLatex(personal.phone),
    escapeLatex(personal.location),
    linkJoined,
  ]
    .filter(Boolean)
    .join(' $|$ ');

  const bodyLines = doc.sectionOrder.flatMap((id) => renderSectionLatex(id, doc));
  return [
    `% Template: ${doc.template || 'classic'}`,
    `\\documentclass[${fontSize},a4paper]{article}`,
    `\\usepackage[margin=${margin}]{geometry}`,
    `\\usepackage{hyperref}`,
    `\\begin{document}`,
    `\\begin{${align}}`,
    `  {\\LARGE \\textbf{${escapeLatex(personal.fullName || 'Your Name')}}} \\\\`,
    ...(personal.headline ? [`  ${escapeLatex(personal.headline)} \\\\`] : []),
    `  ${contact}`,
    `\\end{${align}}`,
    '',
    ...bodyLines,
    '',
    '\\end{document}',
  ].join('\n');
}

export function buildProjectFiles(doc: ResumeDocument): {
  files: ProjectFile[];
  folders: string[];
} {
  const files: ProjectFile[] = [];
  const inputLines: string[] = [];
  const used = new Set<string>(['resume.tex']);

  for (const secId of doc.sectionOrder) {
    if (secId === 'personal' || secId === 'links') continue;
    const lines = renderSectionLatex(secId, doc);
    if (lines.length === 0) continue;

    const slugBase = sectionLabel(secId, doc)
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '_')
      .replace(/^_+|_+$/g, '')
      .slice(0, 32) || 'section';

    let filePath = `sections/${slugBase}.tex`;
    let suffix = 2;
    while (used.has(filePath)) {
      filePath = `sections/${slugBase}_${suffix}.tex`;
      suffix += 1;
    }
    used.add(filePath);
    files.push({ path: filePath, content: `${lines.join('\n')}\n` });
    inputLines.push(`\\input{${filePath.replace(/\.tex$/, '')}}`);
  }

  const { personal, links } = doc.data;
  const fontSize = doc.template === 'compact' ? '9pt' : '10pt';
  const margin = doc.template === 'compact' ? '0.45in' : '0.6in';
  const align = doc.template === 'minimal' ? 'flushleft' : 'center';
  const linkJoined = links
    .map((l) =>
      l.url && /^https?:\/\//i.test(l.url)
        ? `\\href{${l.url}}{${escapeLatex(l.label)}}`
        : escapeLatex(l.label),
    )
    .filter(Boolean)
    .join(' $|$ ');
  const contact = [
    escapeLatex(personal.email),
    escapeLatex(personal.phone),
    escapeLatex(personal.location),
    linkJoined,
  ]
    .filter(Boolean)
    .join(' $|$ ');

  const mainContent = [
    `% Template: ${doc.template || 'classic'}`,
    `\\documentclass[${fontSize},a4paper]{article}`,
    `\\usepackage[margin=${margin}]{geometry}`,
    `\\usepackage{hyperref}`,
    `\\begin{document}`,
    `\\begin{${align}}`,
    `  {\\LARGE \\textbf{${escapeLatex(personal.fullName || 'Your Name')}}} \\\\`,
    ...(personal.headline ? [`  ${escapeLatex(personal.headline)} \\\\`] : []),
    `  ${contact}`,
    `\\end{${align}}`,
    '',
    ...inputLines,
    '',
    '\\end{document}',
  ].join('\n');

  return {
    files: [{ path: 'resume.tex', content: mainContent }, ...files],
    folders: ['sections'],
  };
}

/** Builds clean compiled-ready LaTeX source for an AI-tailored cover letter document. */
export function buildCoverLetterLatexDocument(params: {
  fullName: string;
  email?: string;
  phone?: string;
  location?: string;
  targetRole: string;
  companyName?: string;
  salutation: string;
  paragraphs: string[];
  closing: string;
}): string {
  const safeName = escapeLatex(params.fullName.trim() || 'Candidate Name');
  const contactParts = [params.email, params.phone, params.location]
    .map((p) => (p ? escapeLatex(p.trim()) : ''))
    .filter(Boolean);
  const contactLine = contactParts.join(' $|$ ') || 'candidate@email.com';
  const todayStr = new Date().toLocaleDateString('en-US', {
    month: 'long',
    day: 'numeric',
    year: 'numeric',
  });
  const headerTeam = params.companyName?.trim()
    ? `${escapeLatex(params.companyName.trim())} --- ${escapeLatex(params.targetRole)}`
    : `${escapeLatex(params.targetRole)} Hiring Team`;

  const bodyLines = params.paragraphs
    .map((p) => escapeLatex(p.trim()))
    .filter(Boolean)
    .flatMap((p) => [p, '']);

  return [
    '\\documentclass[11pt,a4paper]{article}',
    '\\usepackage[margin=0.8in]{geometry}',
    '\\usepackage{hyperref}',
    '\\begin{document}',
    '',
    '\\begin{flushleft}',
    `{\\LARGE \\textbf{${safeName}}} \\\\`,
    `${contactLine}`,
    '\\end{flushleft}',
    '\\hrule',
    '',
    escapeLatex(todayStr),
    '',
    '\\textbf{Hiring Manager} \\\\',
    headerTeam,
    '',
    escapeLatex(params.salutation.trim() || 'Dear Hiring Manager,'),
    '',
    ...bodyLines,
    `${escapeLatex(params.closing.trim() || 'Sincerely,')} \\\\`,
    `\\textbf{${safeName}}`,
    '',
    '\\end{document}',
    '',
  ].join('\n');
}
