import crypto from 'node:crypto';
import { AppError } from '../../middleware/errorHandler.js';
import { retrieveHybridContext } from '../rag/ragStore.js';
import type {
  AiChatMessage,
  AiCompletionProvider,
  AiToolCall,
  CopilotChatRequest,
  CopilotChatResponse,
  CopilotCitation,
  CopilotClientAction,
} from '../types.js';
import { tryFastPathIntent } from './copilotIntentRouter.js';
import { buildCopilotSystemPrompt, toSpokenText } from './copilotPrompts.js';
import {
  appendCopilotMessage,
  ensureCopilotSession,
  getUserCopilotSessionMessages,
  listUserCopilotSessions,
  loadRecentCopilotHistory,
} from './copilotSessions.js';
import {
  COPILOT_TOOL_DEFINITIONS,
  executeCopilotTool,
  type CopilotExecutionContext,
} from './copilotTools.js';

export { getUserCopilotSessionMessages, listUserCopilotSessions, toSpokenText };

export type CopilotStreamEvent =
  | { type: 'session'; sessionId: string }
  | { type: 'status'; message: string }
  | { type: 'tool'; toolName: string; phase: 'start' | 'done' }
  | { type: 'citation'; citations: CopilotCitation[] }
  | { type: 'delta'; text: string }
  | { type: 'done'; response: CopilotChatResponse }
  | { type: 'error'; message: string };

const MAX_TOOL_ITERATIONS = 5;

function safeJsonParse(raw: string): Record<string, unknown> {
  try {
    const parsed = JSON.parse(raw || '{}');
    return parsed && typeof parsed === 'object' ? (parsed as Record<string, unknown>) : {};
  } catch {
    return {};
  }
}

/** Recovers `<tool_call>{"name":...,"arguments":...}</tool_call>` if an OSS model emits JSON inline. */
function extractInlineToolCalls(rawContent: string): {
  cleanContent: string;
  inlineCalls: AiToolCall[];
} {
  const inlineCalls: AiToolCall[] = [];
  const cleanContent = rawContent
    .replace(/<tool_call>\s*([\s\S]*?)\s*<\/tool_call>/gi, (_full, body: string) => {
      const parsed = safeJsonParse(body.trim());
      if (typeof parsed.name === 'string' && parsed.name.trim()) {
        inlineCalls.push({
          id: `inline-${crypto.randomUUID().slice(0, 8)}`,
          name: parsed.name.trim(),
          argumentsJson: JSON.stringify(
            parsed.arguments && typeof parsed.arguments === 'object' ? parsed.arguments : {},
          ),
        });
      }
      return '';
    })
    .trim();

  return { cleanContent, inlineCalls };
}

function dedupeActions(actions: CopilotClientAction[]): CopilotClientAction[] {
  const seen = new Set<string>();
  const unique: CopilotClientAction[] = [];
  for (const act of actions) {
    const key =
      act.type === 'invalidate_tags'
        ? `${act.type}:${act.tags.join(',')}`
        : act.type === 'navigate'
          ? `${act.type}:${act.route}`
          : act.type === 'hydrate_document'
            ? `${act.type}:${act.document.id}`
            : JSON.stringify(act);
    if (!seen.has(key)) {
      seen.add(key);
      unique.push(act);
    }
  }
  return unique;
}

export async function runFroggieCopilot(
  provider: AiCompletionProvider,
  request: CopilotChatRequest,
  options?: {
    onEvent?: (event: CopilotStreamEvent) => void;
    repos?: CopilotExecutionContext['repos'];
  },
): Promise<CopilotChatResponse> {
  const startedAt = Date.now();
  const cleanMessage = request.message.trim();
  if (!cleanMessage) {
    throw new AppError(400, 'COPILOT_EMPTY_MESSAGE', 'Message cannot be empty.');
  }

  const ctx: CopilotExecutionContext = {
    userId: request.userId,
    provider,
    model: request.model,
    uiContext: request.uiContext,
    clientActions: [],
    pendingConfirmations: [],
    citations: [],
    repos: options?.repos,
  };

  let finalReply = '';
  let toolsUsed: string[] = [];
  let usedModel = request.model || provider.getDefaultModel();

  // 1. Ultra-fast <15ms deterministic command router (zero blocking on DB session writes!)
  const fastHit = await tryFastPathIntent(ctx, cleanMessage);
  if (fastHit) {
    finalReply = fastHit.reply;
    toolsUsed = fastHit.toolsUsed;
    usedModel = 'fast-intent-router';
    options?.onEvent?.({ type: 'delta', text: finalReply });

    const sessionId =
      request.sessionId?.trim() || `cop-${crypto.randomUUID().slice(0, 14)}`;
    options?.onEvent?.({ type: 'session', sessionId });

    const messageId = `msg-${crypto.randomUUID().slice(0, 12)}`;
    const uniqueActions = dedupeActions(ctx.clientActions);

    // Non-blocking session log write so instant commands return in milliseconds
    void ensureCopilotSession(
      request.userId,
      sessionId,
      cleanMessage,
      request.uiContext?.currentRoute,
    )
      .then(async (persistedId) => {
        await appendCopilotMessage(request.userId, {
          id: `msg-${crypto.randomUUID().slice(0, 12)}`,
          sessionId: persistedId,
          role: 'user',
          content: cleanMessage,
          citations: [],
          clientActions: [],
          createdAt: new Date().toISOString(),
        });
        await appendCopilotMessage(request.userId, {
          id: messageId,
          sessionId: persistedId,
          role: 'assistant',
          content: finalReply,
          citations: [],
          clientActions: uniqueActions,
          createdAt: new Date().toISOString(),
        });
      })
      .catch(() => {});

    const fastPayload: CopilotChatResponse = {
      sessionId,
      messageId,
      reply: finalReply,
      spokenReply: toSpokenText(finalReply),
      toolsUsed,
      citations: [],
      clientActions: uniqueActions,
      pendingConfirmations: [],
      model: usedModel,
      provider: provider.id,
      latencyMs: Date.now() - startedAt,
    };
    options?.onEvent?.({ type: 'done', response: fastPayload });
    return fastPayload;
  }

  const sessionId = await ensureCopilotSession(
    request.userId,
    request.sessionId,
    cleanMessage,
    request.uiContext?.currentRoute,
  );
  options?.onEvent?.({ type: 'session', sessionId });

  void appendCopilotMessage(request.userId, {
    id: `msg-${crypto.randomUUID().slice(0, 12)}`,
    sessionId,
    role: 'user',
    content: cleanMessage,
    citations: [],
    clientActions: [],
    createdAt: new Date().toISOString(),
  }).catch(() => {});

  {
    options?.onEvent?.({ type: 'status', message: 'Searching workspace & Froggie knowledge...' });

    const [history, fallbackDocs, fallbackJobs] = await Promise.all([
      loadRecentCopilotHistory(request.userId, sessionId),
      options?.repos?.listResumes ? options.repos.listResumes(request.userId) : Promise.resolve(undefined),
      options?.repos?.listJobs ? options.repos.listJobs(request.userId) : Promise.resolve(undefined),
    ]);

    const ragQuery = [
      cleanMessage,
      request.uiContext?.activeDocumentTitle ?? '',
      request.uiContext?.currentRoute ?? '',
    ]
      .filter(Boolean)
      .join(' ');

    const ragResult = await retrieveHybridContext(request.userId, ragQuery, {
      limit: 5,
      fallbackDocs,
      fallbackJobs,
    });

    for (const hit of ragResult.hits) {
      ctx.citations.push({
        id: hit.id,
        scope: hit.scope,
        sourceType: hit.sourceType,
        sourceId: hit.sourceId,
        title: hit.title,
        snippet: hit.content.slice(0, 220),
        score: hit.score,
      });
    }
    if (ctx.citations.length > 0) {
      options?.onEvent?.({ type: 'citation', citations: ctx.citations.slice(0, 5) });
    }

    const messages: AiChatMessage[] = [
      {
        role: 'system',
        content: buildCopilotSystemPrompt(
          request.uiContext,
          ragResult.hits,
          Boolean(request.voiceMode),
        ),
      },
      ...history.slice(-9).map((m) => ({
        role: m.role as 'user' | 'assistant',
        content: m.content,
      })),
      { role: 'user', content: cleanMessage },
    ];

    if (provider.isConfigured() && typeof provider.completeChatWithTools === 'function') {
      for (let step = 0; step < MAX_TOOL_ITERATIONS; step += 1) {
        const response = await provider.completeChatWithTools({
          endpoint: 'copilot',
          model: request.model,
          userId: request.userId,
          messages,
          tools: COPILOT_TOOL_DEFINITIONS,
          temperature: 0.25,
          maxTokens: request.voiceMode ? 850 : 1800,
          onTextDelta: options?.onEvent
            ? (delta) => options.onEvent?.({ type: 'delta', text: delta })
            : undefined,
        });

        usedModel = response.model;
        const { cleanContent, inlineCalls } = extractInlineToolCalls(response.content || '');
        const effectiveCalls =
          response.toolCalls && response.toolCalls.length > 0
            ? response.toolCalls
            : inlineCalls;

        if (effectiveCalls.length === 0) {
          finalReply = cleanContent.trim();
          break;
        }

        messages.push({
          role: 'assistant',
          content: cleanContent || null,
          toolCalls: effectiveCalls,
        });

        for (const tc of effectiveCalls) {
          toolsUsed.push(tc.name);
          options?.onEvent?.({ type: 'tool', toolName: tc.name, phase: 'start' });
          const parsedArgs = safeJsonParse(tc.argumentsJson);
          let toolOutput: Record<string, unknown>;
          try {
            toolOutput = await executeCopilotTool(ctx, tc.name, parsedArgs, {
              allowDestructiveWithConfirmFlag: false,
            });
          } catch (err) {
            toolOutput = {
              error: err instanceof Error ? err.message : 'Tool execution failed.',
            };
          }
          options?.onEvent?.({ type: 'tool', toolName: tc.name, phase: 'done' });

          messages.push({
            role: 'tool',
            name: tc.name,
            toolCallId: tc.id,
            content: JSON.stringify(toolOutput).slice(0, 8000),
          });
        }
      }
    } else {
      const topKnowledge = ragResult.hits.slice(0, 3);
      finalReply =
        topKnowledge.length > 0
          ? [
              'Groq AI key is currently offline in this environment, so here is what I found in your Froggie workspace knowledge:',
              ...topKnowledge.map((k) => `- **${k.title}**: ${k.content.slice(0, 180)}...`),
            ].join('\n')
          : 'Groq AI provider is not configured on the backend yet. Add `GROQ_API_KEY` in `froggie-backend/.env` to enable live conversational tool calling.';
      options?.onEvent?.({ type: 'delta', text: finalReply });
    }
  }

  if (!finalReply) {
    finalReply = 'Done! Your Froggie workspace action is complete.';
  }

  const uniqueActions = dedupeActions(ctx.clientActions);
  const topCitations = ctx.citations.slice(0, 6);
  const messageId = `msg-${crypto.randomUUID().slice(0, 12)}`;

  void appendCopilotMessage(request.userId, {
    id: messageId,
    sessionId,
    role: 'assistant',
    content: finalReply,
    citations: topCitations,
    clientActions: uniqueActions,
    createdAt: new Date().toISOString(),
  }).catch(() => {});

  const payload: CopilotChatResponse = {
    sessionId,
    messageId,
    reply: finalReply,
    spokenReply: toSpokenText(finalReply),
    toolsUsed: Array.from(new Set(toolsUsed)),
    citations: topCitations,
    clientActions: uniqueActions,
    pendingConfirmations: ctx.pendingConfirmations,
    model: usedModel,
    provider: provider.id,
    latencyMs: Date.now() - startedAt,
  };

  options?.onEvent?.({ type: 'done', response: payload });
  return payload;
}

export async function confirmCopilotPendingAction(
  provider: AiCompletionProvider,
  params: {
    userId: string;
    sessionId?: string;
    toolName: string;
    arguments: Record<string, unknown>;
    repos?: CopilotExecutionContext['repos'];
  },
): Promise<{
  ok: boolean;
  result: Record<string, unknown>;
  clientActions: CopilotClientAction[];
}> {
  const allowedDestructive = new Set(['delete_job_application', 'delete_document']);
  if (!allowedDestructive.has(params.toolName)) {
    throw new AppError(
      400,
      'UNSUPPORTED_CONFIRMATION',
      `Tool "${params.toolName}" does not support confirmation execution.`,
    );
  }

  const ctx: CopilotExecutionContext = {
    userId: params.userId,
    provider,
    clientActions: [],
    pendingConfirmations: [],
    citations: [],
    repos: params.repos,
  };

  const result = await executeCopilotTool(
    ctx,
    params.toolName,
    { ...params.arguments, confirmed: true },
    { allowDestructiveWithConfirmFlag: true },
  );

  if (params.sessionId) {
    await appendCopilotMessage(params.userId, {
      id: `msg-${crypto.randomUUID().slice(0, 12)}`,
      sessionId: params.sessionId,
      role: 'assistant',
      content: `Confirmed and executed \`${params.toolName}\`.`,
      citations: [],
      clientActions: dedupeActions(ctx.clientActions),
      createdAt: new Date().toISOString(),
    });
  }

  return {
    ok: true,
    result,
    clientActions: dedupeActions(ctx.clientActions),
  };
}
