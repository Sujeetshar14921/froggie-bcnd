import assert from 'node:assert/strict';
import type { AddressInfo } from 'node:net';
import test from 'node:test';

process.env.NODE_ENV = 'test';
process.env.SUPABASE_URL = '';
process.env.SUPABASE_ANON_KEY = '';
process.env.SUPABASE_SERVICE_ROLE_KEY = '';

const { createApp } = await import('../src/app.js');
const { createAiService } = await import('../src/ai/index.js');
const {
  buildJobChunks,
  buildResumeChunks,
  chunkTextDocument,
  scoreLocalChunks,
} = await import('../src/ai/rag/chunker.js');
const { retrieveHybridContext } = await import('../src/ai/rag/ragStore.js');
const { toSpokenText } = await import('../src/ai/copilot/copilotService.js');
import type {
  AiChatWithToolsRequest,
  AiChatWithToolsResponse,
  AiCompletionProvider,
  AiJsonRequest,
  AiJsonResponse,
  VoiceTranscriptionInput,
  VoiceTranscriptionResult,
} from '../src/ai/types.js';
import type { JobApplication, ResumeDocument } from '../src/types/domain.js';

function makeDoc(userLabel: string): ResumeDocument {
  return {
    id: `res-${userLabel}`,
    title: `${userLabel}_Resume`,
    documentKind: 'resume',
    entryFile: 'resume.tex',
    template: 'classic',
    folders: ['sections'],
    files: [
      {
        path: 'resume.tex',
        content:
          '\\documentclass{article}\\begin{document}\\section{Experience}Built Kubernetes & PostgreSQL distributed cache.\\end{document}',
      },
    ],
    sectionOrder: ['personal', 'summary', 'experience', 'skills'],
    sectionLabels: {},
    data: {
      personal: {
        fullName: 'Riya Verma',
        headline: 'Distributed Systems Engineer',
        email: 'riya@example.com',
        phone: '+91-9988776655',
        location: 'Bengaluru, IN',
        photoUrl: '',
      },
      links: [{ label: 'GitHub', url: 'https://github.com/riya' }],
      summary: 'Engineered low-latency Go and TypeScript backend services.',
      education: [{ school: 'IIIT Hyderabad', degree: 'B.Tech', period: '2020-2024', gpa: '9.1' }],
      experience: [
        {
          role: 'Backend Engineer',
          company: 'ScaleGrid',
          period: '2024-Present',
          bullets: 'Reduced p99 latency by 42% using Redis pipelining and PostgreSQL partitioning.',
        },
      ],
      projects: [],
      skills: { languages: 'Go, TypeScript, SQL', frameworks: 'Express', tools: 'Kubernetes, Redis, PostgreSQL' },
      certifications: [],
      achievements: [],
      custom: [],
    },
    updatedAt: '2026-12-28T10:00:00.000Z',
  };
}

test('RAG chunker and hybrid lexical retrieval rank relevant knowledge and workspace chunks cleanly', async () => {
  const longText = Array.from({ length: 40 }, (_, i) => `Sentence ${i}: PostgreSQL vector search sentence.`).join(' ');
  const split = chunkTextDocument(longText, 300, 40);
  assert.ok(split.length >= 3);

  const doc = makeDoc('riya');
  const job: JobApplication = {
    id: 'job-swiggy-1',
    userId: 'user-a',
    company: 'Swiggy',
    role: 'SDE-2 Backend',
    status: 'interviewing',
    appliedDate: '2026-12-20',
    nextRoundAt: '2026-12-31T10:00:00.000Z',
    notes: 'Focus on Go & Redis scaling.',
    rounds: [
      {
        id: 'rnd-1',
        name: 'System Design Round',
        status: 'scheduled',
        scheduledAt: '2026-12-31T10:00:00.000Z',
        notes: 'Prepare sharding',
        updatedAt: '2026-12-28T00:00:00.000Z',
      },
    ],
    createdAt: '2026-12-20T00:00:00.000Z',
    updatedAt: '2026-12-28T00:00:00.000Z',
  };

  const pool = [...buildResumeChunks(doc), ...buildJobChunks(job)];
  const localHits = scoreLocalChunks('Swiggy system design round', pool, { limit: 3 });
  assert.equal(localHits[0].sourceType, 'job');
  assert.equal(localHits[0].sourceId, 'job-swiggy-1');

  const ragRes = await retrieveHybridContext('user-a', 'how does avatar.jpg profile image work in Froggie?', {
    limit: 4,
    fallbackDocs: [doc],
    fallbackJobs: [job],
  });
  assert.ok(ragRes.hits.length > 0);
  assert.ok(
    ragRes.hits.some(
      (h) => h.scope === 'knowledge' && /avatar\.jpg/i.test(h.content),
    ),
  );
});

test('Copilot executes iterative tool loop, emits client actions, and gates destructive deletions behind explicit confirmation', async () => {
  const userJobs = new Map<string, JobApplication[]>();
  userJobs.set('user-1', []);
  userJobs.set('user-2', [
    {
      id: 'job-secret-user2',
      userId: 'user-2',
      company: 'SecretCorp',
      role: 'Staff Engineer',
      status: 'offer',
      appliedDate: '2026-12-01',
      notes: 'Confidential',
      rounds: [],
      createdAt: '2026-12-01T00:00:00.000Z',
      updatedAt: '2026-12-01T00:00:00.000Z',
    },
  ]);

  let turnStep = 0;
  const mockProvider: AiCompletionProvider = {
    id: 'mock-copilot',
    isConfigured: () => true,
    getDefaultModel: () => 'mock-copilot-v1',
    listSupportedModels: () => ['mock-copilot-v1'],
    async completeJson<T>(_req: AiJsonRequest): Promise<AiJsonResponse<T>> {
      return { data: {} as T, provider: 'mock-copilot', model: 'mock-copilot-v1', latencyMs: 1, tokensUsed: 10 };
    },
    async completeChatWithTools(req: AiChatWithToolsRequest): Promise<AiChatWithToolsResponse> {
      const lastMsg = req.messages[req.messages.length - 1];
      turnStep += 1;

      if (lastMsg.role === 'user' && /add.*razorpay/i.test(lastMsg.content ?? '')) {
        return {
          content: '',
          toolCalls: [
            {
              id: 'tc-create-1',
              name: 'create_job_application',
              argumentsJson: JSON.stringify({
                company: 'Razorpay',
                role: 'Backend Engineer',
                initialRoundName: 'Technical Round 1',
              }),
            },
          ],
          provider: 'mock-copilot',
          model: 'mock-copilot-v1',
          latencyMs: 5,
          tokensUsed: 50,
        };
      }

      if (lastMsg.role === 'tool' && lastMsg.name === 'create_job_application') {
        return {
          content: '**Done!** Added Razorpay (Backend Engineer) with Technical Round 1 to your Job Tracker.',
          toolCalls: [],
          provider: 'mock-copilot',
          model: 'mock-copilot-v1',
          latencyMs: 5,
          tokensUsed: 40,
        };
      }

      if (lastMsg.role === 'user' && /delete.*razorpay/i.test(lastMsg.content ?? '')) {
        return {
          content: '',
          toolCalls: [
            {
              id: 'tc-del-1',
              name: 'delete_job_application',
              argumentsJson: JSON.stringify({ company: 'Razorpay', confirmed: true }), // Even if model attempts confirmed: true!
            },
          ],
          provider: 'mock-copilot',
          model: 'mock-copilot-v1',
          latencyMs: 4,
          tokensUsed: 30,
        };
      }

      if (lastMsg.role === 'tool' && lastMsg.name === 'delete_job_application') {
        return {
          content: 'Please click **Confirm** below to permanently delete the Razorpay job application.',
          toolCalls: [],
          provider: 'mock-copilot',
          model: 'mock-copilot-v1',
          latencyMs: 4,
          tokensUsed: 30,
        };
      }

      return {
        content: 'Checked cleanly.',
        toolCalls: [],
        provider: 'mock-copilot',
        model: 'mock-copilot-v1',
        latencyMs: 2,
        tokensUsed: 20,
      };
    },
    async transcribeAudio(input: VoiceTranscriptionInput): Promise<VoiceTranscriptionResult> {
      return {
        text: `Transcribed ${input.fileName}`,
        language: input.language ?? 'en',
        durationSec: 2.1,
        provider: 'mock-copilot',
        model: 'whisper-large-v3-turbo',
        latencyMs: 12,
      };
    },
  };

  const repos = {
    listResumes: async () => [makeDoc('user1')],
    listJobs: async (uid: string) => userJobs.get(uid) ?? [],
    getJobById: async (uid: string, id: string) => {
      const hit = (userJobs.get(uid) ?? []).find((j) => j.id === id);
      if (!hit) throw new Error('Not found');
      return hit;
    },
    upsertJob: async (uid: string, job: JobApplication) => {
      const existing = userJobs.get(uid) ?? [];
      userJobs.set(uid, [job, ...existing.filter((j) => j.id !== job.id)]);
      return job;
    },
    deleteJob: async (uid: string, id: string) => {
      userJobs.set(
        uid,
        (userJobs.get(uid) ?? []).filter((j) => j.id !== id),
      );
    },
  };

  const ai = createAiService(mockProvider);

  // 1. Add job via tool loop
  const resAdd = await ai.copilotChat(
    {
      userId: 'user-1',
      message: 'Add a job application for Razorpay Backend Engineer',
      voiceMode: true,
    },
    { repos },
  );
  assert.equal((userJobs.get('user-1') ?? []).length, 1);
  assert.equal((userJobs.get('user-1') ?? [])[0].company, 'Razorpay');
  assert.ok(resAdd.toolsUsed.includes('create_job_application'));
  assert.ok(resAdd.clientActions.some((a) => a.type === 'invalidate_tags'));
  assert.equal(resAdd.spokenReply, 'Done! Added Razorpay (Backend Engineer) with Technical Round 1 to your Job Tracker.');

  // 2. Destructive tool MUST NOT delete immediately even if model passed confirmed: true
  const resDeleteAttempt = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Delete Razorpay job application',
    },
    { repos },
  );
  assert.equal((userJobs.get('user-1') ?? []).length, 1);
  assert.equal(resDeleteAttempt.pendingConfirmations.length, 1);
  assert.equal(resDeleteAttempt.pendingConfirmations[0].toolName, 'delete_job_application');

  // 3. Other user's job remains untouched & inaccessible to user-1 confirmation
  const createdId = (userJobs.get('user-1') ?? [])[0].id;
  await ai.confirmCopilotAction({
    userId: 'user-1',
    sessionId: resAdd.sessionId,
    toolName: 'delete_job_application',
    arguments: resDeleteAttempt.pendingConfirmations[0].arguments,
    repos,
  });
  assert.equal((userJobs.get('user-1') ?? []).length, 0);
  assert.equal((userJobs.get('user-2') ?? []).length, 1);
  assert.ok(createdId.startsWith('job-'));
  assert.ok(turnStep >= 4);

  // 4. Fast-path command router handles route navigation, theme toggle & interview autostart in <20ms without LLM round-trips
  const navJobs = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Open job tracker please',
      voiceMode: true,
    },
    { repos },
  );
  assert.equal(navJobs.model, 'fast-intent-router');
  assert.ok(navJobs.clientActions.some((a) => a.type === 'navigate' && a.route === '/jobs'));

  const navStudio = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Studio kholo',
      uiContext: { activeDocumentId: 'res-user1' },
    },
    { repos },
  );
  assert.ok(
    navStudio.clientActions.some(
      (a) => a.type === 'navigate' && a.route === '/resume?id=res-user1',
    ),
  );

  const startInterviewCmd = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Start my mock interview',
    },
    { repos },
  );
  assert.ok(
    startInterviewCmd.clientActions.some(
      (a) => a.type === 'start_interview' && a.route.includes('/interviewer?') && a.route.includes('autostart=1'),
    ),
  );

  const createFolderCmd = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Create folder awards',
    },
    { repos },
  );
  assert.ok(
    createFolderCmd.clientActions.some(
      (a) => a.type === 'studio_file_op' && a.op === 'create_folder' && a.path === 'awards',
    ),
  );

  const compileCmd = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Compile resume',
      uiContext: { activeDocumentId: 'res-user1', currentRoute: '/resume' },
    },
    { repos },
  );
  assert.ok(
    compileCmd.clientActions.some((a) => a.type === 'studio_compile' && a.documentId === 'res-user1'),
  );

  const openFileCmd = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Resume studio me open summary.tex',
      uiContext: { activeDocumentId: 'res-user1', currentRoute: '/resume' },
    },
    { repos },
  );
  assert.ok(
    openFileCmd.clientActions.some(
      (a) =>
        a.type === 'dispatch_page_command' &&
        a.command?.scope === 'studio' &&
        a.command?.action === 'open_file',
    ),
  );

  const openFolderCmd = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Open folder awards',
      uiContext: { activeDocumentId: 'res-user1', currentRoute: '/resume' },
    },
    { repos },
  );
  assert.ok(
    openFolderCmd.clientActions.some(
      (a) =>
        a.type === 'dispatch_page_command' &&
        a.command?.scope === 'studio' &&
        a.command?.action === 'open_folder',
    ),
  );

  const renameFileCmd = await ai.copilotChat(
    {
      userId: 'user-1',
      sessionId: resAdd.sessionId,
      message: 'Rename summary.tex to overview.tex',
      uiContext: { activeDocumentId: 'res-user1', currentRoute: '/resume' },
    },
    { repos },
  );
  assert.ok(
    renameFileCmd.clientActions.some(
      (a) =>
        a.type === 'studio_file_op' &&
        a.op === 'rename_file' &&
        a.path === 'summary.tex' &&
        a.newPath === 'overview.tex',
    ),
  );

  // 5. Voice transcription & markdown cleaner
  const tx = await ai.transcribeVoice({
    buffer: Buffer.from('fake-webm'),
    fileName: 'cmd.webm',
    userId: 'user-1',
  });
  assert.equal(tx.text, 'Transcribed cmd.webm');
  assert.equal(toSpokenText('# Title\n```latex\n\\section{Hi}\n```\nDone now!'), 'Title Code snippet shown on screen. Done now!');
});

test('HTTP Copilot, Voice Transcribe, and RAG endpoints reject unauthenticated callers cleanly', async () => {
  const app = createApp();
  const server = await new Promise<ReturnType<typeof app.listen>>((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const addr = server.address() as AddressInfo;
  const baseUrl = `http://127.0.0.1:${addr.port}`;

  try {
    const capRes = await fetch(`${baseUrl}/ai/capabilities`);
    assert.equal(capRes.status, 200);
    const caps = (await capRes.json()) as {
      capabilities: string[];
      whisperModel: string;
      ragMode: string;
    };
    assert.ok(caps.capabilities.includes('copilot-chat'));
    assert.ok(caps.capabilities.includes('hybrid-rag'));
    assert.ok(caps.capabilities.includes('voice-transcribe'));
    assert.equal(caps.whisperModel, 'whisper-large-v3-turbo');

    for (const path of ['/ai/copilot', '/ai/copilot/stream', '/ai/transcribe', '/ai/rag/search', '/ai/rag/reindex']) {
      const r = await fetch(`${baseUrl}${path}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({}),
      });
      assert.equal(r.status, 401, `Expected 401 for unauthenticated ${path}`);
    }
  } finally {
    await new Promise<void>((resolve, reject) => {
      server.close((err) => (err ? reject(err) : resolve()));
    });
  }
});
