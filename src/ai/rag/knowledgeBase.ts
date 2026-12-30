import { computeContentHash, type IndexedChunkInput } from './chunker.js';

interface RawKnowledgeEntry {
  id: string;
  category: 'feature-guide' | 'latex-guide' | 'ats-rubric' | 'interview-guide';
  sourceRef: string;
  title: string;
  content: string;
  route?: string;
}

const RAW_KNOWLEDGE_ENTRIES: RawKnowledgeEntry[] = [
  {
    id: 'kb:app:overview',
    category: 'feature-guide',
    sourceRef: '/dashboard',
    route: '/dashboard',
    title: 'Froggie AI Smart Studio — Core Platform Map & Navigation',
    content: [
      'Froggie AI Smart Studio is an all-in-one career engineering workspace with 7 core modules:',
      '1. Dashboard (/dashboard): Daily activity streaks, LeetCode-style heatmap, interview readiness bar chart comparing latest vs previous sessions, and next scheduled job interview highlights.',
      '2. Templates (/templates): 30+ curated A4 LaTeX resume and cover letter templates. Users select a template here first before launching a new document in the Studio.',
      '3. LaTeX Studio (/resume & /resume/:id): Overleaf-grade multi-file LaTeX IDE compiled on backend with Tectonic into crisp PDF pages, with single-line AI Error Fix, PDF color inversion, and ZIP/PDF/DOCX/.tex export.',
      '4. ATS Checker (/ats): Checks saved or uploaded (PDF/DOCX/.tex/.txt) resumes against any Job Description, computing keyword/impact/formatting scores and one-click AI tailoring & cover letter generation.',
      '5. AI Interviewer (/interviewer): Multilingual proctored mock interviews tailored directly from the selected resume across 11 languages, scoring answers out of 10 and tracking weak topics.',
      '6. Job Tracker (/jobs): Kanban/pipeline tracker for applications (applied, screening, assessment, interviewing, hr, offer, rejected, withdrawn) with per-round scheduling and meeting URLs.',
      '7. Settings (/settings): AI language preference, profile details, and account deletion feedback.',
    ].join('\n'),
  },
  {
    id: 'kb:latex:entry-files-and-images',
    category: 'latex-guide',
    sourceRef: '/resume',
    route: '/resume',
    title: 'LaTeX Project Structure, Main File Naming & Multiple Images (avatar.jpg/png)',
    content: [
      'Main Entry File Rules in Froggie Studio:',
      '- Blank new projects and all built-in templates open with main.tex as their main entry file while keeping each template folder layout intact (sections/, chapters/, slides/).',
      '- Users can create any document type (resumes, cover letters, research papers, books, academic docs, 16:9 presentations, certificates) without file or folder restrictions.',
      '- Uploading external Overleaf ZIP projects preserves .cls/.sty packages, sections/, and multiple image assets.',
      '- Multiple images can be uploaded per project: specifically naming a portrait file avatar.jpg or avatar.png binds it automatically as the template profile photo.',
      '- Other uploaded filenames (e.g., signature.png, company-logo.png, qr.png) remain in the project files tree for manual \\includegraphics{...} references.',
      '- When a compile error occurs, Log drawer pinpoints the exact file and line number so AI Fix repairs ONLY that specific error without touching unrelated lines.',
    ].join('\n'),
  },
  {
    id: 'kb:ats:rubric',
    category: 'ats-rubric',
    sourceRef: '/ats',
    route: '/ats',
    title: 'Froggie ATS Scoring Rubric & Honest AI Tailoring Guidelines',
    content: [
      'Froggie evaluates resumes across 4 weighted pillars: Keyword Match %, Experience Impact % (action verbs + quantified metrics), Skills Alignment %, and Machine-Readable Formatting %.',
      'Truthfulness Policy: Froggie Copilot and AI Tailoring never fabricate employers, degrees, certifications, or fake metrics — suggestions explicitly ask user confirmation when adding keywords or quantified claims.',
      'Listed-but-unproven check: Skills placed in a Skills block without supporting evidence in Experience or Project bullets get flagged so the candidate can ground them in real work bullets.',
      'Candidates can generate both a JD-tailored resume copy (tailor_resume) and a targeted cover letter + recruiter referral message from any ATS scan.',
    ].join('\n'),
  },
  {
    id: 'kb:interviewer:scoring',
    category: 'interview-guide',
    sourceRef: '/interviewer',
    route: '/interviewer',
    title: 'AI Interviewer Flow, Multilingual Settings & Readiness Tracking',
    content: [
      'AI Interviewer reads your chosen saved resume (or newly uploaded file) plus optional Target Role/JD and generates technical & project deep-dive questions.',
      'AI Language is configured globally in Settings (/settings -> AI Language) across 11 languages including English, Hindi, Hinglish, Spanish, French, German, Japanese, etc.',
      'Candidates can answer live or say Teach me / Skip to receive a structured model answer.',
      'Completed sessions record overallScorePct, integrityScorePct, weakTopics, and transcript in interview_sessions, driving the Dashboard Interview Readiness chart and daily practice streaks.',
    ].join('\n'),
  },
  {
    id: 'kb:jobs:workflow',
    category: 'feature-guide',
    sourceRef: '/jobs',
    route: '/jobs',
    title: 'Job Tracker Stages, Interview Round Scheduling & Dashboard Sync',
    content: [
      'Job Tracker tracks every application with status: applied -> screening -> assessment -> interviewing -> hr -> offer | rejected | withdrawn.',
      'Each job supports multiple scheduled rounds (e.g., OA, Technical Round 1, System Design, HR) with date/time, meeting URL, notes, and outcome (scheduled, cleared, pending_result, failed, cancelled).',
      'Froggie automatically computes nextRoundAt for the earliest upcoming scheduled round and surfaces it on the Dashboard.',
      'Voice & Copilot Commands supported: "Add a job for Swiggy Backend Engineer", "Schedule Technical Round 1 tomorrow at 4pm", "Show all applications waiting for interviews".',
    ].join('\n'),
  },
  {
    id: 'kb:copilot:voice-commands',
    category: 'feature-guide',
    sourceRef: '/copilot',
    route: '/dashboard',
    title: 'Froggie Copilot Voice Commands & Safe Confirmation Policy',
    content: [
      'Froggie Copilot is available across every authenticated screen via the floating Froggie button or shortcut.',
      'Voice Commands: Click the microphone button to speak in English or Hinglish. Audio is transcribed via Groq Whisper (whisper-large-v3-turbo) or browser Web Speech API, executed against live tools/RAG, and optionally read aloud.',
      'Capabilities: Summarize resumes or cover letters, inspect ATS scores and missing skills, analyze interview weak topics & growth streak, navigate pages, run ATS scans, tailor resumes, generate cover letters, fix LaTeX errors, and add/schedule jobs.',
      'Safety Gate: Destructive actions (deleting a resume project or deleting a job application) always pause for explicit user button confirmation before mutating database records.',
    ].join('\n'),
  },
];

export const FROGGIE_KNOWLEDGE_CHUNKS: IndexedChunkInput[] = RAW_KNOWLEDGE_ENTRIES.map((entry) => ({
  id: entry.id,
  scope: 'knowledge',
  sourceType: entry.category,
  sourceId: entry.sourceRef,
  title: entry.title,
  content: entry.content,
  metadata: {
    category: entry.category,
    route: entry.route ?? entry.sourceRef,
  },
  contentHash: computeContentHash(`${entry.title}::${entry.content}`),
}));
