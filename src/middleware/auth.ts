import type { NextFunction, Request, Response } from 'express';
import { getSupabaseAdmin } from '../lib/supabase.js';
import type { AuthUser, UserProfileDetails, UserRole } from '../types/domain.js';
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

const SAFE_IMAGE_DATA_URL_REGEX =
  /^data:image\/(?:png|jpeg|jpg|webp);base64,[A-Za-z0-9+/=]+$/i;

export function normalizeSafeAvatarUrl(raw: unknown): string | undefined {
  if (typeof raw !== 'string') return undefined;
  const trimmed = raw.trim();
  if (!trimmed) return undefined;

  if (trimmed.startsWith('data:')) {
    if (trimmed.length <= 220_000 && SAFE_IMAGE_DATA_URL_REGEX.test(trimmed)) {
      return trimmed;
    }
    return undefined;
  }

  if (trimmed.length > 1024) return undefined;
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

export function extractProfileDetailsFromPreferences(
  rawPrefs: Record<string, unknown> | null | undefined,
): UserProfileDetails | undefined {
  const raw = rawPrefs?.profile;
  if (!raw || typeof raw !== 'object') return undefined;
  const obj = raw as Record<string, unknown>;
  const pickText = (val: unknown, maxLen: number) =>
    typeof val === 'string' && val.trim() ? val.trim().slice(0, maxLen) : undefined;
  const pickLink = (val: unknown) => {
    if (typeof val !== 'string' || !val.trim()) return undefined;
    try {
      const u = new URL(val.trim());
      return u.protocol === 'https:' || u.protocol === 'http:' ? u.toString() : undefined;
    } catch {
      return undefined;
    }
  };

  const result: UserProfileDetails = {
    ...(pickText(obj.headline, 120) ? { headline: pickText(obj.headline, 120) } : {}),
    ...(pickText(obj.phone, 40) ? { phone: pickText(obj.phone, 40) } : {}),
    ...(pickText(obj.location, 120) ? { location: pickText(obj.location, 120) } : {}),
    ...(pickText(obj.bio, 500) ? { bio: pickText(obj.bio, 500) } : {}),
    ...(pickLink(obj.linkedinUrl) ? { linkedinUrl: pickLink(obj.linkedinUrl) } : {}),
    ...(pickLink(obj.githubUrl) ? { githubUrl: pickLink(obj.githubUrl) } : {}),
    ...(pickLink(obj.websiteUrl) ? { websiteUrl: pickLink(obj.websiteUrl) } : {}),
  };

  return Object.keys(result).length > 0 ? result : undefined;
}

export function extractAvatarUrlFromAuthInput(authUserInput: {
  user_metadata?: Record<string, unknown>;
  identities?: AuthIdentityLike[];
}): string | undefined {
  const fromMeta =
    normalizeSafeAvatarUrl(authUserInput.user_metadata?.avatar_url) ??
    normalizeSafeAvatarUrl(authUserInput.user_metadata?.picture) ??
    normalizeSafeAvatarUrl(authUserInput.user_metadata?.photo_url);
  if (fromMeta) return fromMeta;

  const identities = Array.isArray(authUserInput.identities) ? authUserInput.identities : [];
  const prioritized = [
    ...identities.filter((it) => it?.provider === 'google'),
    ...identities.filter((it) => it?.provider !== 'google'),
  ];
  for (const identity of prioritized) {
    const idData = identity?.identity_data;
    const fromId =
      normalizeSafeAvatarUrl(idData?.avatar_url) ??
      normalizeSafeAvatarUrl(idData?.picture) ??
      normalizeSafeAvatarUrl(idData?.photo_url);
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
    const avatarRemoved = rawPrefs.avatarRemoved === true;
    const storedAvatarUrl =
      normalizeSafeAvatarUrl(rawPrefs.avatarUrl) ??
      normalizeSafeAvatarUrl(rawPrefs.avatar_url);
    const effectiveAvatarUrl = avatarRemoved
      ? undefined
      : (storedAvatarUrl ?? metadataAvatarUrl);
    const profileDetails = extractProfileDetailsFromPreferences(rawPrefs);

    if (!avatarRemoved && !storedAvatarUrl && metadataAvatarUrl) {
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
      ...(profileDetails ? { profile: profileDetails } : {}),
      preferences: {
        theme: rawPrefs.theme === 'dark' ? 'dark' : 'light',
        emailNotifications:
          typeof rawPrefs.emailNotifications === 'boolean' ? rawPrefs.emailNotifications : true,
        ...(typeof rawPrefs.aiLanguage === 'string' && rawPrefs.aiLanguage.trim()
          ? { aiLanguage: rawPrefs.aiLanguage.trim() }
          : {}),
        ...(typeof rawPrefs.aiVoiceCountry === 'string' && rawPrefs.aiVoiceCountry.trim()
          ? { aiVoiceCountry: rawPrefs.aiVoiceCountry.trim().toUpperCase() }
          : {}),
        ...(rawPrefs.aiVoiceGender === 'male' || rawPrefs.aiVoiceGender === 'female'
          ? { aiVoiceGender: rawPrefs.aiVoiceGender }
          : {}),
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
    insertedPrefs.avatarRemoved === true
      ? undefined
      : (normalizeSafeAvatarUrl(insertedPrefs.avatarUrl) ??
          normalizeSafeAvatarUrl(insertedPrefs.avatar_url) ??
          metadataAvatarUrl);
  const insertedProfileDetails = extractProfileDetailsFromPreferences(insertedPrefs);

  return {
    id: inserted.id as string,
    name: (inserted.full_name as string) || fallbackName,
    email: (inserted.email as string) || fallbackEmail,
    ...(finalAvatarUrl ? { avatarUrl: finalAvatarUrl } : {}),
    provider: inserted.auth_provider === 'google' ? 'google' : 'email',
    role: inserted.role === 'admin' ? 'admin' : 'user',
    ...(insertedProfileDetails ? { profile: insertedProfileDetails } : {}),
    preferences: {
      theme: insertedPrefs.theme === 'dark' ? 'dark' : 'light',
      emailNotifications:
        typeof insertedPrefs.emailNotifications === 'boolean'
          ? insertedPrefs.emailNotifications
          : true,
      ...(typeof insertedPrefs.aiLanguage === 'string' && insertedPrefs.aiLanguage.trim()
        ? { aiLanguage: insertedPrefs.aiLanguage.trim() }
        : {}),
      ...(typeof insertedPrefs.aiVoiceCountry === 'string' && insertedPrefs.aiVoiceCountry.trim()
        ? { aiVoiceCountry: insertedPrefs.aiVoiceCountry.trim().toUpperCase() }
        : {}),
      ...(insertedPrefs.aiVoiceGender === 'male' || insertedPrefs.aiVoiceGender === 'female'
        ? { aiVoiceGender: insertedPrefs.aiVoiceGender }
        : {}),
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
