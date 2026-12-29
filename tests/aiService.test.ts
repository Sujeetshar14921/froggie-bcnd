import assert from 'node:assert/strict';
import type { AddressInfo } from 'node:net';
import test from 'node:test';

process.env.NODE_ENV = 'test';
process.env.SUPABASE_URL = '';
process.env.SUPABASE_ANON_KEY = '';
process.env.SUPABASE_SERVICE_ROLE_KEY = '';

const { createApp } = await import('../src/app.js');
const {
  createAiService,
  getAiProvider,
  listRegisteredProviders,
  registerAiProvider,
} = await import('../src/ai/index.js');
const { resolveGroqModel } = await import('../src/lib/groq.js');
import type { AiCompletionProvider, AiJsonRequest, AiJsonResponse } from '../src/ai/index.js';
import type { ResumeDocument } from '../src/types/domain.js';

function buildSampleResume(): ResumeDocument {
  return {
    id: 'resume-sample-1',
    title: 'Backend_Resume',
    template: 'classic',
    entryFile: 'main.tex',
    folders: ['sections'],
    files: [{ path: 'main.tex', content: '\\documentclass{article}\\begin{document}Hi\\end{document}' }],
    sectionOrder: ['personal', 'summary', 'experience', 'skills'],
    sectionLabels: {},
    data: {
      personal: {
        fullName: 'Aarav Sharma',
        headline: 'Backend Engineer',
        email: 'aarav@example.com',
        phone: '+91-9876543210',
        location: 'Bengaluru, IN',
        photoUrl: '',
      },
      links: [],
      summary: 'Built REST APIs using Node.js and PostgreSQL.',
      education: [{ school: 'NIT Trichy', degree: 'B.Tech CSE', period: '2020-2024', gpa: '8.8' }],
      experience: [
        {
          role: 'Software Engineer',
          company: 'Acme Cloud',
          period: '2024-Present',
          bullets: 'Built REST endpoints\nImproved SQL queries',
        },
      ],
      projects: [],
      skills: { languages: 'TypeScript', frameworks: 'Express', tools: 'PostgreSQL' },
      certifications: [],
      achievements: [],
      custom: [],
    },
    updatedAt: '2026-12-25T00:00:00.000Z',
  };
}

function createMockProvider(
  responder: (req: AiJsonRequest) => unknown,
  id = 'mock-ai',
  configured = true,
): AiCompletionProvider {
  return {
    id,
    isConfigured: () => configured,
    getDefaultModel: () => 'mock-model-v1',
    listSupportedModels: () => ['mock-model-v1'],
    async completeJson<T>(request: AiJsonRequest): Promise<AiJsonResponse<T>> {
      return {
        data: responder(request) as T,
        provider: id,
        model: request.model || 'mock-model-v1',
        latencyMs: 5,
        tokensUsed: 120,
      };
    },
  };
}

test('aiService delegates LaTeX, ATS, tailoring, and interview workflows cleanly with pluggable providers', async () => {
  const provider = createMockProvider((req) => {
    if (req.endpoint === 'fix-latex') {
      return {
        fixedSource: '\\section{Experience}\nFixed escaped \\% cleanly',
        summary: 'Escaped % symbol',
        explanation: 'Escaped unescaped percent sign.',
      };
    }
    if (req.endpoint === 'optimize-ats') {
      return {
        summaryText: 'Backend engineer scaling Node.js & PostgreSQL systems.',
        experienceBullets: [['Designed low-latency REST endpoints', 'Tuned PostgreSQL indexes cutting p95 by 35%']],
        skills: { languages: 'TypeScript, SQL', frameworks: 'Express', tools: 'PostgreSQL, Docker' },
        changeSummary: 'Strengthened impact verbs and keyword alignment.',
        estimatedDelta: 8,
      };
    }
    if (req.endpoint === 'ats-analyze') {
      return {
        executiveSummary: 'Solid backend API alignment; expand quantified impact on PostgreSQL.',
        topStrengths: ['Strong TypeScript & REST API experience'],
        priorityActions: ['Quantify database latency gains', 'Highlight Docker deployment workflows'],
        suggestions: [
          {
            categoryLabel: 'AI Summary Upgrade',
            impactLevel: 'high',
            deltaPoints: 5,
            targetSection: 'summary',
            rationale: 'Aligns summary directly with Senior Backend Engineer target role.',
            beforeText: 'Built REST APIs using Node.js and PostgreSQL.',
            afterText: 'Backend Engineer building high-throughput Node.js, TypeScript & PostgreSQL APIs.',
            highlightTerm: 'TypeScript',
            confirmationLabel: 'I confirm this summary reflects my background',
          },
        ],
      };
    }
    if (req.endpoint === 'tailor-resume') {
      return {
        tailoredHeadline: 'Senior Backend Engineer • Node.js & PostgreSQL',
        tailoredSummary: 'Distributed Systems Engineer aligned with Senior Backend role.',
        reorderedExperienceBullets: [['Tuned PostgreSQL queries', 'Built scalable REST services']],
        tailoredProjectBullets: [['Built containerized microservice workflows']],
        tailoredSkills: {
          languages: 'TypeScript, SQL',
          frameworks: 'Express',
          tools: 'PostgreSQL',
        },
        changesSummary: ['Aligned headline & summary', 'Prioritized PostgreSQL experience bullets'],
        estimatedScoreLiftPct: 11,
      };
    }
    if (req.endpoint === 'generate-cover-letter') {
      return {
        companyName: 'Acme Corp',
        salutation: 'Dear Hiring Team at Acme Corp,',
        paragraphs: [
          'I am excited to apply for the Senior Backend Engineer role at Acme Corp.',
          'At Acme Cloud, I built REST endpoints and tuned PostgreSQL queries.',
          'I look forward to contributing to your backend architecture.',
        ],
        closing: 'Sincerely,',
        referralMessage: 'Hi [Name], applying for Senior Backend Engineer at Acme Corp — built Node.js & PostgreSQL systems at Acme Cloud. Would love a referral chat!',
      };
    }
    if (req.endpoint === 'interviewer-questions') {
      return {
        questions: [
          {
            id: 'q1',
            index: 1,
            category: 'System Design',
            topic: 'PostgreSQL Indexing',
            prompt: 'How did you diagnose slow SQL queries at Acme Cloud?',
            idealKeyPoints: ['EXPLAIN ANALYZE', 'Composite indexes'],
            modelAnswer: 'Used EXPLAIN ANALYZE to spot sequential scans.',
          },
        ],
      };
    }
    if (req.endpoint === 'interviewer-evaluate') {
      return {
        speaker: 'interviewer',
        taughtByAi: false,
        scoreOutOf10: 9,
        verdictLabel: 'Strong Answer',
        spokenFeedback: 'Clear explanation of query plan analysis.',
        writtenBreakdown: 'Good depth on indexing.',
      };
    }
    return {};
  });

  const service = createAiService(provider);
  const caps = service.getCapabilities();
  assert.equal(caps.activeProvider, 'mock-ai');
  assert.equal(caps.rateLimitEnabled, false);
  assert.equal(caps.configured, true);

  const fixed = await service.fixLatex({
    filePath: 'main.tex',
    latexSource: '\\section{Experience}\n50% improvement',
    issueTitle: 'Unescaped %',
    issueDescription: 'Percent sign breaks LaTeX compile',
  });
  assert.equal(fixed.provider, 'mock-ai');
  assert.match(fixed.fixedSource, /Fixed escaped/);

  const doc = buildSampleResume();
  const optimized = await service.optimizeAts({
    target: 'optimize-all',
    doc,
    latexSource: '',
    jobDescription: 'Senior Backend Engineer with Node.js, TypeScript, and PostgreSQL experience.',
  });
  assert.equal(optimized.updatedDoc.data.summary, 'Backend engineer scaling Node.js & PostgreSQL systems.');
  assert.match(optimized.updatedLatexSource, /Tuned PostgreSQL indexes/);
  assert.equal(optimized.estimatedDelta, 8);

  const tailored = await service.tailorResume({
    sourceDoc: doc,
    jobDescription: 'Hiring Senior Backend Engineer for distributed PostgreSQL and Express services.',
    targetRole: 'Senior Backend Engineer',
  });
  assert.equal(tailored.tailoredDoc.parentResumeId, doc.id);
  assert.equal(tailored.tailoredDoc.documentKind, 'resume');
  assert.equal(tailored.tailoredDoc.data.personal.headline, 'Senior Backend Engineer • Node.js & PostgreSQL');
  assert.equal(tailored.tailoredDoc.tailoredForRole, 'Senior Backend Engineer');
  assert.equal(tailored.tailoredTitle, 'Backend_Resume_Senior_Backend_Enginee');

  const atsEnriched = await service.enrichAtsAnalysis({
    targetRole: 'Senior Backend Engineer',
    overallScore: 76,
    matchedKeywords: ['TypeScript', 'PostgreSQL'],
    missingKeywords: ['Docker'],
    plainTextPreview: 'Backend Engineer',
    jobDescription: 'Senior Backend Engineer',
    fallbackSummary: 'Fallback summary',
    fallbackSuggestions: [],
  });
  assert.equal(atsEnriched.enriched, true);
  assert.equal(atsEnriched.suggestions.length, 1);
  assert.equal(atsEnriched.suggestions[0].targetSection, 'summary');

  const cover = await service.generateCoverLetter({
    sourceDoc: doc,
    jobDescription: 'Senior Backend Engineer at Acme Corp using Node.js and PostgreSQL.',
    targetRole: 'Senior Backend Engineer',
  });
  assert.equal(cover.companyName, 'Acme Corp');
  assert.equal(cover.paragraphs.length, 3);
  assert.match(cover.latexSource, /\\begin\{document\}/);
  assert.match(cover.referralMessage, /Acme Corp/);

  const qs = await service.generateInterviewQuestions({
    resumeTitle: doc.title,
    resumeCorpus: 'Backend engineer working with Express and PostgreSQL.',
    targetRole: 'Backend Engineer',
    difficulty: 'mid',
  });
  assert.equal(qs.questions.length, 1);
  assert.equal(qs.questions[0].topic, 'PostgreSQL Indexing');

  const evaluated = await service.evaluateInterviewTurn({
    question: qs.questions[0],
    candidateAnswer: 'We ran EXPLAIN ANALYZE and added a composite B-tree index.',
    resumeTitle: doc.title,
    resumeCorpus: 'Backend engineer working with Express and PostgreSQL.',
    difficulty: 'mid',
    wantsTeachOrSkip: false,
  });
  assert.equal(evaluated.scoreOutOf10, 9);
  assert.equal(evaluated.speaker, 'interviewer');
});

test('provider registry supports registering future custom AI providers cleanly', () => {
  const futureProvider = createMockProvider(() => ({ ok: true }), 'custom-ml');
  registerAiProvider(futureProvider);
  assert.ok(listRegisteredProviders().includes('custom-ml'));
  assert.equal(getAiProvider('custom-ml').id, 'custom-ml');
});

test('enrichAtsAnalysis falls back cleanly when AI provider throws or is unconfigured', async () => {
  const unconfiguredService = createAiService(createMockProvider(() => ({}), 'mock-off', false));
  const offRes = await unconfiguredService.enrichAtsAnalysis({
    targetRole: 'Backend Engineer',
    overallScore: 72,
    matchedKeywords: ['Node.js'],
    missingKeywords: ['Redis'],
    plainTextPreview: 'Node.js engineer',
    jobDescription: 'Backend Engineer',
    fallbackSummary: 'Fallback ATS summary.',
    fallbackSuggestions: [
      {
        id: 'fallback-1',
        impactLabel: 'Medium Impact (+3%)',
        impactLevel: 'medium',
        deltaPoints: 3,
        targetSection: 'skills',
        beforeText: 'PostgreSQL',
        afterText: 'PostgreSQL, Redis',
        highlightTerm: 'Redis',
        confirmationLabel: 'Confirm Redis experience',
      },
    ],
  });
  assert.equal(offRes.enriched, false);
  assert.equal(offRes.executiveSummary, 'Fallback ATS summary.');
  assert.equal(offRes.suggestions.length, 1);

  const throwingProvider: AiCompletionProvider = {
    id: 'mock-err',
    isConfigured: () => true,
    getDefaultModel: () => 'err-model',
    listSupportedModels: () => ['err-model'],
    async completeJson() {
      throw new Error('Upstream unavailable');
    },
  };
  const errService = createAiService(throwingProvider);
  const errRes = await errService.enrichAtsAnalysis({
    targetRole: 'Backend Engineer',
    overallScore: 72,
    matchedKeywords: ['Node.js'],
    missingKeywords: ['Redis'],
    plainTextPreview: 'Node.js engineer',
    jobDescription: 'Backend Engineer',
    fallbackSummary: 'Fallback ATS summary.',
    fallbackSuggestions: [],
  });
  assert.equal(errRes.enriched, false);
  assert.equal(errRes.executiveSummary, 'Fallback ATS summary.');
});

test('HTTP AI service exposes /ai/health & /api/ai/health without AI request rate limits', async () => {
  const app = createApp();
  const server = await new Promise<ReturnType<typeof app.listen>>((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const addr = server.address() as AddressInfo;
  const baseUrl = `http://127.0.0.1:${addr.port}`;

  try {
    const res = await fetch(`${baseUrl}/ai/health`);
    assert.equal(res.status, 200);
    const json = (await res.json()) as {
      service: string;
      rateLimitEnabled: boolean;
      capabilities: string[];
    };
    assert.equal(json.service, 'froggie-ai-service');
    assert.equal(json.rateLimitEnabled, false);
    assert.ok(json.capabilities.includes('fix-latex'));

    const aliasRes = await fetch(`${baseUrl}/api/ai/capabilities`);
    assert.equal(aliasRes.status, 200);

    // Rapid bursts against /ai/fix-latex must never trigger 429 rate limiting (returns 401 unauthenticated)
    for (let i = 0; i < 25; i += 1) {
      const postRes = await fetch(`${baseUrl}/ai/fix-latex`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({}),
      });
      assert.equal(postRes.status, 401);
      assert.equal(postRes.headers.get('x-ratelimit-limit'), null);
    }
  } finally {
    await new Promise<void>((resolve, reject) => {
      server.close((err) => (err ? reject(err) : resolve()));
    });
  }
});

test('resolveGroqModel automatically migrates legacy deprecated IDs to live Groq chat models', () => {
  assert.equal(resolveGroqModel('llama-3.3-70b-versatile'), 'qwen/qwen3.8-27b');
  assert.equal(resolveGroqModel('mixtral-8x7b-32768'), 'qwen/qwen3.8-27b');
  assert.equal(resolveGroqModel('openai/gpt-oss-20b'), 'openai/gpt-oss-20b');
  assert.equal(resolveGroqModel('whisper-large-v3'), 'qwen/qwen3.8-27b');
});

test('fixLatexWithAi repairs ONLY the targeted issue line and preserves other errors in the file', async () => {
  const originalSource = [
    '\\section{Experience}',
    'Built Analytics & Reporting engine',
    '\\begin{itemize}',
    '  \\item Cut costs by 40% YoY',
    '\\end{itemize}',
  ].join('\n');

  // Even when a provider returns a fixedSource attempting to fix BOTH line 2 (&) and line 4 (%),
  // only the hunk matching targetLine=4 must be applied.
  const greedyProvider = createMockProvider(() => ({
    fixedSource: [
      '\\section{Experience}',
      'Built Analytics \\& Reporting engine',
      '\\begin{itemize}',
      '  \\item Cut costs by 40\\% YoY',
      '\\end{itemize}',
    ].join('\n'),
    summary: 'Escaped % on line 4',
    explanation: 'Escaped percent sign on line 4 only.',
  }));

  const serviceGreedy = createAiService(greedyProvider);
  const resGreedy = await serviceGreedy.fixLatex({
    filePath: 'sections/experience.tex',
    latexSource: originalSource,
    issueTitle: "Line 4: Unescaped '%' after number truncates line",
    issueDescription: 'Escape % as \\%.',
    targetLine: 4,
  });

  const greedyLines = resGreedy.fixedSource.split('\n');
  assert.equal(greedyLines[1], 'Built Analytics & Reporting engine');
  assert.equal(greedyLines[3], '  \\item Cut costs by 40\\% YoY');

  // Patch-style response (startLine/endLine/replacement) also strips accidental line-number prefixes.
  const patchProvider = createMockProvider(() => ({
    startLine: 2,
    endLine: 2,
    replacement: '>>> 2: Built Analytics \\& Reporting engine',
    summary: 'Escaped & on line 2',
    explanation: 'Escaped ampersand on line 2 only.',
  }));

  const servicePatch = createAiService(patchProvider);
  const resPatch = await servicePatch.fixLatex({
    filePath: 'sections/experience.tex',
    latexSource: originalSource,
    issueTitle: "Line 2: Unescaped '&' character outside table",
    issueDescription: 'Escape & as \\&.',
    targetLine: 2,
  });

  const patchLines = resPatch.fixedSource.split('\n');
  assert.equal(patchLines[1], 'Built Analytics \\& Reporting engine');
  assert.equal(patchLines[3], '  \\item Cut costs by 40% YoY');
});
