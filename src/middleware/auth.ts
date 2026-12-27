import type { NextFunction, Request, Response } from 'express';
import { getSupabaseAdmin } from '../lib/supabase.js';
import type { AuthUser, UserRole } from '../types/domain.js';
import { AppError, asyncHandler } from './errorHandler.js';

export interface AuthenticatedContext {
  user: AuthUser;
  accessToken: string;
}

declare global {
  namespace Express {
    interface Request {
      auth?: AuthenticatedContext;
    }
  }
}

export interface AuthIdentityLike {
  provider?: string;
  identity_data?: Record<string, unknown>;
}

function normalizeHttpAvatarUrl(raw: unknown): string | undefined {
  if (typeof raw !== 'string') return undefined;
  const trimmed = raw.trim();
  if (!trimmed || trimmed.length > 1024) return undefined;
  try {
    const parsed = new URL(trimmed);
    if (parsed.protocol === 'https:' || parsed.protocol === 'http:') {
      return parsed.toString();
    }
  } catch {
    return undefined;
  }
  return undefined;
}

export function extractAvatarUrlFromAuthInput(authUserInput: {
  user_metadata?: Record<string, unknown>;
  identities?: AuthIdentityLike[];
}): string | undefined {
  const fromMeta =
    normalizeHttpAvatarUrl(authUserInput.user_metadata?.avatar_url) ??
    normalizeHttpAvatarUrl(authUserInput.user_metadata?.picture) ??
    normalizeHttpAvatarUrl(authUserInput.user_metadata?.photo_url);
  if (fromMeta) return fromMeta;

  const identities = Array.isArray(authUserInput.identities) ? authUserInput.identities : [];
  const prioritized = [
    ...identities.filter((it) => it?.provider === 'google'),
    ...identities.filter((it) => it?.provider !== 'google'),
  ];
  for (const identity of prioritized) {
    const idData = identity?.identity_data;
    const fromId =
      normalizeHttpAvatarUrl(idData?.avatar_url) ??
      normalizeHttpAvatarUrl(idData?.picture) ??
      normalizeHttpAvatarUrl(idData?.photo_url);
    if (fromId) return fromId;
  }
  return undefined;
}

export async function loadOrCreateUserProfile(authUserInput: {
  id: string;
  email?: string | null;
  app_metadata?: Record<string, unknown>;
  user_metadata?: Record<string, unknown>;
  identities?: AuthIdentityLike[];
}): Promise<AuthUser> {
  const supabase = getSupabaseAdmin();
  const { data: existing } = await supabase
    .from('profiles')
    .select('id, full_name, email, auth_provider, role, preferences')
    .eq('id', authUserInput.id)
    .maybeSingle();

  const rawProvider = String(authUserInput.app_metadata?.provider ?? 'email').toLowerCase();
  const fallbackProvider = rawProvider === 'google' ? 'google' : 'email';
  const fallbackEmail = (authUserInput.email ?? '').trim().toLowerCase();
  const fallbackName =
    String(
      authUserInput.user_metadata?.full_name ??
        authUserInput.user_metadata?.name ??
        (fallbackEmail.split('@')[0] || 'Froggie User'),
    ).trim() || 'Froggie User';
  const metadataAvatarUrl = extractAvatarUrlFromAuthInput(authUserInput);

  if (existing) {
    const rawPrefs = (existing.preferences as Record<string, unknown> | null) ?? {};
    const storedAvatarUrl =
      normalizeHttpAvatarUrl(rawPrefs.avatarUrl) ??
      normalizeHttpAvatarUrl(rawPrefs.avatar_url);
    const effectiveAvatarUrl = metadataAvatarUrl ?? storedAvatarUrl;

    if (metadataAvatarUrl && metadataAvatarUrl !== storedAvatarUrl) {
      await supabase
        .from('profiles')
        .update({
          preferences: { ...rawPrefs, avatarUrl: metadataAvatarUrl },
          updated_at: new Date().toISOString(),
        })
        .eq('id', existing.id as string)
        .then(
          () => {},
          () => {},
        );
    }

    return {
      id: existing.id as string,
      name: (existing.full_name as string) || fallbackName,
      email: (existing.email as string) || fallbackEmail,
      ...(effectiveAvatarUrl ? { avatarUrl: effectiveAvatarUrl } : {}),
      provider: existing.auth_provider === 'google' ? 'google' : 'email',
      role: existing.role === 'admin' ? 'admin' : 'user',
      preferences: {
        theme: rawPrefs.theme === 'dark' ? 'dark' : 'light',
        emailNotifications:
          typeof rawPrefs.emailNotifications === 'boolean' ? rawPrefs.emailNotifications : true,
      },
    };
  }

  const initialPreferences = {
    theme: 'light' as const,
    emailNotifications: true,
    ...(metadataAvatarUrl ? { avatarUrl: metadataAvatarUrl } : {}),
  };

  const { data: inserted, error } = await supabase
    .from('profiles')
    .upsert(
      {
        id: authUserInput.id,
        full_name: fallbackName,
        email: fallbackEmail,
        auth_provider: fallbackProvider,
        preferences: initialPreferences,
      },
      { onConflict: 'id' },
    )
    .select('id, full_name, email, auth_provider, role, preferences')
    .single();

  if (error || !inserted) {
    return {
      id: authUserInput.id,
      name: fallbackName,
      email: fallbackEmail,
      ...(metadataAvatarUrl ? { avatarUrl: metadataAvatarUrl } : {}),
      provider: fallbackProvider,
      role: 'user',
    };
  }

  const insertedPrefs = (inserted.preferences as Record<string, unknown> | null) ?? {};
  const finalAvatarUrl =
    metadataAvatarUrl ??
    normalizeHttpAvatarUrl(insertedPrefs.avatarUrl) ??
    normalizeHttpAvatarUrl(insertedPrefs.avatar_url);

  return {
    id: inserted.id as string,
    name: (inserted.full_name as string) || fallbackName,
    email: (inserted.email as string) || fallbackEmail,
    ...(finalAvatarUrl ? { avatarUrl: finalAvatarUrl } : {}),
    provider: inserted.auth_provider === 'google' ? 'google' : 'email',
    role: inserted.role === 'admin' ? 'admin' : 'user',
    preferences: {
      theme: insertedPrefs.theme === 'dark' ? 'dark' : 'light',
      emailNotifications:
        typeof insertedPrefs.emailNotifications === 'boolean'
          ? insertedPrefs.emailNotifications
          : true,
    },
  };
}

function extractBearerToken(req: Request): string | null {
  const header = req.headers.authorization;
  if (!header) return null;
  const [scheme, token] = header.split(' ');
  if (scheme?.toLowerCase() !== 'bearer' || !token?.trim()) return null;
  return token.trim();
}

export const requireAuth = asyncHandler(async (req: Request, _res: Response, next: NextFunction) => {
  const token = extractBearerToken(req);
  if (!token) {
    throw new AppError(401, 'UNAUTHORIZED', 'Authentication required. Please log in to continue.');
  }

  const supabase = getSupabaseAdmin();
  const { data, error } = await supabase.auth.getUser(token);
  if (error || !data?.user) {
    throw new AppError(401, 'INVALID_TOKEN', 'Session expired or invalid. Please log in again.');
  }

  const profile = await loadOrCreateUserProfile({
    id: data.user.id,
    email: data.user.email,
    app_metadata: data.user.app_metadata,
    user_metadata: data.user.user_metadata,
    identities: data.user.identities as AuthIdentityLike[] | undefined,
  });

  req.auth = {
    user: profile,
    accessToken: token,
  };
  next();
});

export const optionalAuth = asyncHandler(async (req: Request, _res: Response, next: NextFunction) => {
  const token = extractBearerToken(req);
  if (!token) {
    next();
    return;
  }

  try {
    const supabase = getSupabaseAdmin();
    const { data, error } = await supabase.auth.getUser(token);
    if (!error && data?.user) {
      const profile = await loadOrCreateUserProfile({
        id: data.user.id,
        email: data.user.email,
        app_metadata: data.user.app_metadata,
        user_metadata: data.user.user_metadata,
        identities: data.user.identities as AuthIdentityLike[] | undefined,
      });
      req.auth = { user: profile, accessToken: token };
    }
  } catch {
    // Optional auth ignores invalid tokens
  }
  next();
});

export function requireRole(role: UserRole) {
  return (req: Request, _res: Response, next: NextFunction) => {
    if (!req.auth) {
      next(new AppError(401, 'UNAUTHORIZED', 'Authentication required.'));
      return;
    }
    if ((req.auth.user.role ?? 'user') !== role) {
      next(new AppError(403, 'FORBIDDEN', 'Administrator access is required for this route.'));
      return;
    }
    next();
  };
}
