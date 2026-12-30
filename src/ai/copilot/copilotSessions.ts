import crypto from 'node:crypto';
import { env } from '../../config/env.js';
import { getSupabaseAdmin } from '../../lib/supabase.js';
import { AppError } from '../../middleware/errorHandler.js';
import type {
  CopilotCitation,
  CopilotClientAction,
  CopilotMessageRecord,
  CopilotSessionSummary,
} from '../types.js';

const MAX_HISTORY_TURNS = 10;

// Safe offline fallback store when Supabase isn't configured (unit tests / local dev without DB)
const memorySessions = new Map<string, CopilotSessionSummary & { userId: string }>();
const memoryMessages = new Map<string, Array<CopilotMessageRecord & { userId: string }>>();

export async function ensureCopilotSession(
  userId: string,
  requestedSessionId: string | undefined,
  firstMessage: string,
  lastRoute?: string,
): Promise<string> {
  const nowIso = new Date().toISOString();
  const title = firstMessage.trim().slice(0, 72) || 'Froggie Copilot Chat';
  const sessionId =
    requestedSessionId?.trim() || `cop-${crypto.randomUUID().slice(0, 14)}`;

  if (!env.isSupabaseConfigured) {
    const existing = memorySessions.get(sessionId);
    if (!existing) {
      memorySessions.set(sessionId, {
        id: sessionId,
        userId,
        title,
        lastRoute: lastRoute ?? null,
        createdAt: nowIso,
        updatedAt: nowIso,
      });
    } else if (existing.userId !== userId) {
      throw new AppError(403, 'COPILOT_FORBIDDEN', 'Session belongs to another account.');
    } else {
      existing.updatedAt = nowIso;
      if (lastRoute) existing.lastRoute = lastRoute;
    }
    return sessionId;
  }

  const supabase = getSupabaseAdmin();
  if (requestedSessionId?.trim()) {
    const { data: existing } = await supabase
      .from('copilot_sessions')
      .select('id, user_id')
      .eq('id', sessionId)
      .maybeSingle();

    if (existing) {
      if ((existing as { user_id: string }).user_id !== userId) {
        throw new AppError(403, 'COPILOT_FORBIDDEN', 'Session belongs to another account.');
      }
      await supabase
        .from('copilot_sessions')
        .update({ updated_at: nowIso, ...(lastRoute ? { last_route: lastRoute } : {}) })
        .eq('id', sessionId)
        .eq('user_id', userId);
      return sessionId;
    }
  }

  const { error } = await supabase.from('copilot_sessions').insert({
    id: sessionId,
    user_id: userId,
    title,
    last_route: lastRoute ?? null,
    created_at: nowIso,
    updated_at: nowIso,
  });

  if (error) {
    memorySessions.set(sessionId, {
      id: sessionId,
      userId,
      title,
      lastRoute: lastRoute ?? null,
      createdAt: nowIso,
      updatedAt: nowIso,
    });
  }

  return sessionId;
}

export async function loadRecentCopilotHistory(
  userId: string,
  sessionId: string,
): Promise<CopilotMessageRecord[]> {
  if (!env.isSupabaseConfigured) {
    return (memoryMessages.get(sessionId) ?? [])
      .filter((m) => m.userId === userId && (m.role === 'user' || m.role === 'assistant'))
      .slice(-MAX_HISTORY_TURNS);
  }

  const supabase = getSupabaseAdmin();
  const { data, error } = await supabase
    .from('copilot_messages')
    .select('id, session_id, role, content, citations, client_actions, created_at')
    .eq('session_id', sessionId)
    .eq('user_id', userId)
    .in('role', ['user', 'assistant'])
    .order('created_at', { ascending: false })
    .limit(MAX_HISTORY_TURNS);

  if (error || !data) {
    return (memoryMessages.get(sessionId) ?? [])
      .filter((m) => m.userId === userId && (m.role === 'user' || m.role === 'assistant'))
      .slice(-MAX_HISTORY_TURNS);
  }

  return (data as Array<{
    id: string;
    session_id: string;
    role: 'user' | 'assistant' | 'tool';
    content: string;
    citations: CopilotCitation[];
    client_actions: CopilotClientAction[];
    created_at: string;
  }>)
    .reverse()
    .map((r) => ({
      id: r.id,
      sessionId: r.session_id,
      role: r.role,
      content: r.content,
      citations: Array.isArray(r.citations) ? r.citations : [],
      clientActions: Array.isArray(r.client_actions) ? r.client_actions : [],
      createdAt: r.created_at,
    }));
}

export async function appendCopilotMessage(
  userId: string,
  record: CopilotMessageRecord,
): Promise<void> {
  if (!env.isSupabaseConfigured) {
    const existing = memoryMessages.get(record.sessionId) ?? [];
    existing.push({ ...record, userId });
    memoryMessages.set(record.sessionId, existing);
    return;
  }

  const supabase = getSupabaseAdmin();
  const { error } = await supabase.from('copilot_messages').insert({
    id: record.id,
    session_id: record.sessionId,
    user_id: userId,
    role: record.role,
    content: record.content,
    citations: record.citations,
    client_actions: record.clientActions,
    created_at: record.createdAt,
  });

  if (error) {
    const existing = memoryMessages.get(record.sessionId) ?? [];
    existing.push({ ...record, userId });
    memoryMessages.set(record.sessionId, existing);
  }
}

export async function listUserCopilotSessions(
  userId: string,
): Promise<CopilotSessionSummary[]> {
  if (!env.isSupabaseConfigured) {
    return Array.from(memorySessions.values())
      .filter((s) => s.userId === userId)
      .sort((a, b) => b.updatedAt.localeCompare(a.updatedAt))
      .slice(0, 20)
      .map(({ userId: _u, ...rest }) => rest);
  }

  const supabase = getSupabaseAdmin();
  const { data, error } = await supabase
    .from('copilot_sessions')
    .select('id, title, last_route, created_at, updated_at')
    .eq('user_id', userId)
    .order('updated_at', { ascending: false })
    .limit(20);

  if (error || !data) {
    return Array.from(memorySessions.values())
      .filter((s) => s.userId === userId)
      .map(({ userId: _u, ...rest }) => rest);
  }

  return (data as Array<{
    id: string;
    title: string;
    last_route: string | null;
    created_at: string;
    updated_at: string;
  }>).map((r) => ({
    id: r.id,
    title: r.title,
    lastRoute: r.last_route,
    createdAt: r.created_at,
    updatedAt: r.updated_at,
  }));
}

export async function getUserCopilotSessionMessages(
  userId: string,
  sessionId: string,
): Promise<CopilotMessageRecord[]> {
  if (!env.isSupabaseConfigured) {
    return (memoryMessages.get(sessionId) ?? [])
      .filter((m) => m.userId === userId)
      .map(({ userId: _u, ...rest }) => rest);
  }

  const supabase = getSupabaseAdmin();
  const { data, error } = await supabase
    .from('copilot_messages')
    .select('id, session_id, role, content, citations, client_actions, created_at')
    .eq('session_id', sessionId)
    .eq('user_id', userId)
    .order('created_at', { ascending: true });

  if (error || !data) {
    return (memoryMessages.get(sessionId) ?? [])
      .filter((m) => m.userId === userId)
      .map(({ userId: _u, ...rest }) => rest);
  }

  return (data as Array<{
    id: string;
    session_id: string;
    role: 'user' | 'assistant' | 'tool';
    content: string;
    citations: CopilotCitation[];
    client_actions: CopilotClientAction[];
    created_at: string;
  }>).map((r) => ({
    id: r.id,
    sessionId: r.session_id,
    role: r.role,
    content: r.content,
    citations: Array.isArray(r.citations) ? r.citations : [],
    clientActions: Array.isArray(r.client_actions) ? r.client_actions : [],
    createdAt: r.created_at,
  }));
}
