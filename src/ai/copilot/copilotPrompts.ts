import type { CopilotUiContext } from '../types.js';

/** Cleans markdown/code syntax into smooth conversational phrasing for Text-to-Speech. */
export function toSpokenText(markdown: string): string {
  const plain = markdown
    .replace(/```[\s\S]*?```/g, ' Code snippet shown on screen. ')
    .replace(/`([^`]+)`/g, '$1')
    .replace(/!\[[^\]]*\]\([^)]*\)/g, '')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/^#{1,6}\s+/gm, '')
    .replace(/[*_~>]/g, ' ')
    .replace(/\b([a-z]+)_([a-z]+)/gi, '$1 $2')
    .replace(/\s+/g, ' ')
    .trim();

  if (plain.length <= 420) return plain;
  const cut = plain.slice(0, 420);
  const lastPeriod = Math.max(cut.lastIndexOf('. '), cut.lastIndexOf('! '), cut.lastIndexOf('? '));
  return (lastPeriod > 140 ? cut.slice(0, lastPeriod + 1) : `${cut}...`).trim();
}

export function formatUiContextBlock(uiContext?: CopilotUiContext): string {
  if (!uiContext) return 'User is inside Froggie AI Smart Studio.';
  return [
    `Current Route: ${uiContext.currentRoute || '/dashboard'}`,
    uiContext.activeDocumentId ? `Active Document ID: ${uiContext.activeDocumentId}` : '',
    uiContext.activeDocumentTitle ? `Active Document Title: ${uiContext.activeDocumentTitle}` : '',
    uiContext.activeDocumentKind ? `Document Kind: ${uiContext.activeDocumentKind}` : '',
    uiContext.activeFilePath ? `Active File: ${uiContext.activeFilePath}` : '',
    uiContext.activeCompileError ? `Active LaTeX Compile Error: ${uiContext.activeCompileError}` : '',
    typeof uiContext.activeAtsScore === 'number'
      ? `Active ATS Score: ${uiContext.activeAtsScore}%`
      : '',
    uiContext.aiLanguage ? `Preferred AI Language: ${uiContext.aiLanguage}` : '',
    uiContext.aiVoiceCountry ? `Voice Country / Accent: ${uiContext.aiVoiceCountry}` : '',
    uiContext.aiVoiceGender ? `Voice Persona Gender: ${uiContext.aiVoiceGender}` : '',
  ]
    .filter(Boolean)
    .join('\n');
}

function describePersonaStyle(uiContext?: CopilotUiContext): string {
  const lang = (uiContext?.aiLanguage || 'en-IN').trim();
  const country = (uiContext?.aiVoiceCountry || 'IN').trim().toUpperCase();
  const gender = uiContext?.aiVoiceGender === 'male' ? 'male' : 'female';
  const langHint =
    lang === 'hinglish' || lang === 'hi-IN'
      ? 'Use natural everyday Hinglish/Hindi in crisp conversational style (avoid broken mixed symbols).'
      : `Reply naturally in language "${lang}" matching a friendly ${country} conversational accent and idioms.`;
  return `${langHint} Adopt a lively, witty, warm ${gender} Froggie assistant persona.`;
}

export function buildCopilotSystemPrompt(
  uiContext: CopilotUiContext | undefined,
  ragSnippets: Array<{ title: string; sourceType: string; scope: string; content: string }>,
  voiceMode: boolean,
): string {
  const ragBlock =
    ragSnippets.length > 0
      ? ragSnippets
          .map(
            (s, i) =>
              `[${i + 1}] (${s.scope}/${s.sourceType}) ${s.title}\n${s.content.slice(0, 650)}`,
          )
          .join('\n\n')
      : 'Use live tools whenever inspecting user resumes, ATS reports, jobs, or interview progress.';

  return [
    'You are Froggie Copilot, a fast, witty, action-capable AI assistant built into Froggie AI Smart Studio.',
    describePersonaStyle(uiContext),
    'You control every Froggie route and feature: /dashboard, /templates, /resume (LaTeX Studio), /ats (ATS Checker), /interviewer (AI Interviewer), /jobs (Job Tracker), and /settings.',
    'CRITICAL RULES:',
    '1. Whenever the user asks to OPEN/GO TO a page, EDIT/UPDATE a resume section (title, headline, summary, skills), FIX LaTeX, RUN ATS, ADD/SCHEDULE/UPDATE a job, or START an interview — YOU MUST CALL THE MATCHING TOOL! Never pretend in text that you opened a page or updated data without calling the tool.',
    '2. Never invent metrics, employers, interview scores, or job dates — cite only retrieved RAG facts or tool outputs.',
    '3. Keep conversation warm, encouraging, and lightly playful ("baatein kar sake" feel) when appropriate.',
    voiceMode
      ? '4. VOICE MODE IS ACTIVE: Reply cleanly in 1-3 crisp natural spoken sentences. Avoid markdown, asterisks, underscores, slashes, or ALL-CAPS words so speech sounds completely human.'
      : '4. Be concise, crisp, and actionable.',
    '5. When a tool returns `requiresConfirmation: true`, tell the user to click Confirm Delete below.',
    '',
    '=== ACTIVE SCREEN CONTEXT ===',
    formatUiContextBlock(uiContext),
    '',
    '=== HYBRID RAG CONTEXT ===',
    ragBlock,
  ].join('\n');
}
