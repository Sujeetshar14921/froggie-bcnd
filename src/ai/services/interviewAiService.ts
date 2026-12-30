import { AppError } from '../../middleware/errorHandler.js';
import type {
  InterviewQuestionItem,
  ParsedInterviewResumeProfile,
} from '../../types/domain.js';
import type {
  AiCompletionProvider,
  EvaluateInterviewInput,
  EvaluateInterviewOutput,
  InterviewQuestionsInput,
  InterviewQuestionsOutput,
} from '../types.js';

function cleanStringArray(arr: unknown, limit: number): string[] {
  if (!Array.isArray(arr)) return [];
  return arr
    .filter((item): item is string => typeof item === 'string' && item.trim().length > 0)
    .map((item) => item.trim())
    .slice(0, limit);
}

/**
 * Parses candidate resume text into structured signals, drafts a warm conversational greeting,
 * and generates a 6-question interview starting with Personal Introduction followed by
 * resume-grounded technical deep-dives in the candidate's chosen language.
 */
export async function generateInterviewQuestionsWithAi(
  provider: AiCompletionProvider,
  input: InterviewQuestionsInput,
): Promise<InterviewQuestionsOutput> {
  const role = input.targetRole?.trim() || 'Software Engineer';
  const languageLabel = input.languageLabel?.trim() || input.language?.trim() || 'English';
  const countryHint = input.voiceCountry?.trim() ? ` with natural ${input.voiceCountry.toUpperCase()} conversational phrasing` : '';
  const genderHint = input.voiceGender === 'male' ? 'male' : 'female';

  const { data } = await provider.completeJson<{
    resumeProfile?: Partial<ParsedInterviewResumeProfile>;
    openingGreeting?: string;
    questions?: InterviewQuestionItem[];
  }>({
    userId: input.userId,
    endpoint: 'interviewer-questions',
    model: input.model,
    systemPrompt: [
      `You are an experienced, witty, warm ${genderHint} senior technical interviewer speaking cleanly in ${languageLabel}${countryHint}.`,
      'Step 1: Parse the candidate resume carefully into resumeProfile (candidateName, headline, experienceLevel, extractedSkills, keyProjects, experienceHighlights, focusAreas).',
      `Step 2: Write a fun, welcoming human openingGreeting in ${languageLabel} greeting the candidate by name (or "there"), making one genuine light ice-breaker observation from their resume so the interview feels relaxing rather than robotic.`,
      `Step 3: Generate exactly 6 interview questions in ${languageLabel} tailored specifically to this candidate's resume and targetRole:`,
      '- Write `openingGreeting` and every question `prompt` as smooth spoken sentences suitable for Text-to-Speech (avoid raw underscores, slashes, or ALL-CAPS words that TTS spells letter-by-letter).',
      '- Question 1 MUST have category "Personal Introduction" and ask the candidate to introduce themselves, walk through their background/education/key projects mentioned in the resume, and share what excites them about the role (phrased naturally like a human interviewer talking).',
      '- Questions 2, 3, and 4 MUST be "Resume Technical Deep-Dive" questions directly citing specific technologies, frameworks, architectures, achievements, or projects present in their resume.',
      '- Questions 5 and 6 MUST be "Problem Solving & Scenario" or "System Design & Debugging" questions grounded in their resume stack and difficulty level.',
      `Keep technical identifiers (React, PostgreSQL, Docker, REST API, etc.) accurate even when conversing in ${languageLabel}.`,
      'Return strict JSON with keys:',
      '{ "resumeProfile": { "candidateName": string, "headline": string, "experienceLevel": string, "extractedSkills": string[], "keyProjects": string[], "experienceHighlights": string[], "focusAreas": string[] }, "openingGreeting": string, "questions": [{ "id": "iq-1", "index": 1, "category": string, "topic": string, "prompt": string, "idealKeyPoints": string[], "modelAnswer": string }] }.',
    ].join(' '),
    userPrompt: JSON.stringify({
      language: input.language || 'en-US',
      languageLabel,
      resumeTitle: input.resumeTitle,
      targetRole: role,
      difficulty: input.difficulty,
      jobDescription: input.jobDescription?.slice(0, 1500) ?? '',
      resumeCorpus: input.resumeCorpus.slice(0, 5200),
    }),
    maxTokens: 3800,
  });

  const rawProfile = data.resumeProfile ?? {};
  const resumeProfile: ParsedInterviewResumeProfile = {
    candidateName:
      typeof rawProfile.candidateName === 'string' && rawProfile.candidateName.trim()
        ? rawProfile.candidateName.trim()
        : 'Candidate',
    headline:
      typeof rawProfile.headline === 'string' && rawProfile.headline.trim()
        ? rawProfile.headline.trim()
        : role,
    experienceLevel:
      typeof rawProfile.experienceLevel === 'string' && rawProfile.experienceLevel.trim()
        ? rawProfile.experienceLevel.trim()
        : input.difficulty,
    extractedSkills: cleanStringArray(rawProfile.extractedSkills, 12),
    keyProjects: cleanStringArray(rawProfile.keyProjects, 6),
    experienceHighlights: cleanStringArray(rawProfile.experienceHighlights, 5),
    focusAreas: cleanStringArray(rawProfile.focusAreas, 5),
  };

  const questions = Array.isArray(data.questions)
    ? data.questions
        .filter((q) => q && typeof q.prompt === 'string' && q.prompt.trim().length > 0)
        .slice(0, 6)
        .map((q, idx) => ({
          id: q.id || `iq-${idx + 1}`,
          index: idx + 1,
          category:
            q.category || (idx === 0 ? 'Personal Introduction' : 'Resume Technical Deep-Dive'),
          topic: q.topic || (idx === 0 ? 'Self Introduction' : role),
          prompt: q.prompt.trim(),
          idealKeyPoints: cleanStringArray(q.idealKeyPoints, 4),
          modelAnswer:
            typeof q.modelAnswer === 'string' && q.modelAnswer.trim()
              ? q.modelAnswer.trim()
              : 'Structure your answer using Context -> Decision -> Trade-off -> Outcome.',
        }))
    : [];

  if (questions.length === 0) {
    throw new AppError(502, 'GROQ_EMPTY_QUESTIONS', 'AI could not generate interview questions.');
  }

  const openingGreeting =
    typeof data.openingGreeting === 'string' && data.openingGreeting.trim()
      ? data.openingGreeting.trim()
      : `Welcome ${resumeProfile.candidateName}! I have reviewed your resume for the ${role} interview. Let's begin comfortably with your introduction.`;

  return { resumeProfile, openingGreeting, questions };
}

/**
 * Evaluates a candidate's interview response or coaches them interactively
 * in the configured language with natural human interviewer dialogue.
 */
export async function evaluateInterviewTurnWithAi(
  provider: AiCompletionProvider,
  input: EvaluateInterviewInput,
): Promise<EvaluateInterviewOutput> {
  const languageLabel = input.languageLabel?.trim() || input.language?.trim() || 'English';
  const countryHint = input.voiceCountry?.trim() ? ` with natural ${input.voiceCountry.toUpperCase()} warmth and phrasing` : '';
  const genderHint = input.voiceGender === 'male' ? 'male' : 'female';

  const { data, latencyMs } = await provider.completeJson<{
    speaker?: 'interviewer' | 'coach';
    taughtByAi?: boolean;
    scoreOutOf10?: number;
    verdictLabel?: string;
    spokenFeedback?: string;
    writtenBreakdown?: string;
    weakTopic?: string;
    followUpQuestion?: string;
  }>({
    userId: input.userId,
    endpoint: 'interviewer-evaluate',
    model: input.model,
    systemPrompt: [
      `You are a conversational, witty, encouraging ${genderHint} senior technical AI Interviewer & Coach speaking strictly in ${languageLabel}${countryHint}.`,
      `Write all user-facing fields (verdictLabel, spokenFeedback, writtenBreakdown, optional followUpQuestion) naturally in ${languageLabel} while keeping tech terms clean for speech.`,
      'If wantsTeachOrSkip is true or the candidate says they do not know / asks to learn, act as an encouraging, friendly "coach" (taughtByAi: true, scoreOutOf10: 5) and explain the concept warmly with an easy analogy connecting back to their resume.',
      'Otherwise grade their answer fairly 1..10: react naturally with human warmth and occasional playful encouragement, praise strong points, and give one crisp improvement. Keep spokenFeedback smooth for Text-to-Speech (2-3 spoken sentences, zero markdown/asterisks/underscores/ALL-CAPS so TTS never spells letters), and put structured markdown in writtenBreakdown.',
      'If their answer was brief or scored under 7, include an optional short probing followUpQuestion to simulate real dialogue.',
      'Return strict JSON with keys: speaker ("interviewer" | "coach"), taughtByAi (boolean), scoreOutOf10 (number), verdictLabel (string), spokenFeedback (string), writtenBreakdown (string), weakTopic (optional string when score < 7 or coached), followUpQuestion (optional concise follow-up string).',
    ].join(' '),
    userPrompt: JSON.stringify({
      language: input.language || 'en-US',
      languageLabel,
      difficulty: input.difficulty,
      wantsTeachOrSkip: input.wantsTeachOrSkip,
      question: input.question,
      candidateAnswer: input.candidateAnswer,
      recentTurns: (input.conversationHistory ?? []).slice(-6),
      nextQuestionHint: input.nextQuestionPrompt ?? null,
      resumeTitle: input.resumeTitle,
      resumeSnippet: input.resumeCorpus.slice(0, 2600),
    }),
    maxTokens: 1800,
  });

  const taughtByAi = Boolean(data.taughtByAi ?? input.wantsTeachOrSkip);
  const score = Math.min(
    10,
    Math.max(1, Math.round(typeof data.scoreOutOf10 === 'number' ? data.scoreOutOf10 : taughtByAi ? 5 : 6)),
  );
  const spokenFeedback =
    typeof data.spokenFeedback === 'string' && data.spokenFeedback.trim()
      ? data.spokenFeedback.trim()
      : input.question.modelAnswer;

  return {
    mode: 'live',
    speaker: taughtByAi ? 'coach' : data.speaker === 'coach' ? 'coach' : 'interviewer',
    taughtByAi,
    scoreOutOf10: score,
    verdictLabel:
      data.verdictLabel ||
      (taughtByAi
        ? 'Coached by AI — Review Topic'
        : score >= 8
          ? 'Strong Answer'
          : score >= 6
            ? 'Needs More Depth'
            : 'Incomplete'),
    spokenFeedback,
    writtenBreakdown:
      typeof data.writtenBreakdown === 'string' && data.writtenBreakdown.trim()
        ? data.writtenBreakdown.trim()
        : spokenFeedback,
    ...(typeof data.followUpQuestion === 'string' && data.followUpQuestion.trim()
      ? { followUpQuestion: data.followUpQuestion.trim() }
      : {}),
    ...(data.weakTopic
      ? { weakTopic: data.weakTopic }
      : score < 7 || taughtByAi
        ? { weakTopic: input.question.topic }
        : {}),
    latencyMs,
  };
}
