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

export async function loadOrCreateUserProfile(authUserInput: {
  id: string;
  email?: string | null;
  app_metadata?: Record<string, unknown>;
  user_metadata?: Record<string, unknown>;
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

  if (existing) {
    return {
      id: existing.id as string,
      name: (existing.full_name as string) || fallbackName,
      email: (existing.email as string) || fallbackEmail,
      provider: existing.auth_provider === 'google' ? 'google' : 'email',
      role: existing.role === 'admin' ? 'admin' : 'user',
      preferences: (existing.preferences as AuthUser['preferences']) ?? {
        theme: 'light',
        emailNotifications: true,
      },
    };
  }

  const { data: inserted, error } = await supabase
    .from('profiles')
    .upsert(
      {
        id: authUserInput.id,
        full_name: fallbackName,
        email: fallbackEmail,
        auth_provider: fallbackProvider,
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
      provider: fallbackProvider,
      role: 'user',
    };
  }

  return {
    id: inserted.id as string,
    name: (inserted.full_name as string) || fallbackName,
    email: (inserted.email as string) || fallbackEmail,
    provider: inserted.auth_provider === 'google' ? 'google' : 'email',
    role: inserted.role === 'admin' ? 'admin' : 'user',
    preferences: (inserted.preferences as AuthUser['preferences']) ?? {
      theme: 'light',
      emailNotifications: true,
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
