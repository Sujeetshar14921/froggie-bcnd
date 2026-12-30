import { Router, type Request } from 'express';
import { z } from 'zod';
import { env } from '../config/env.js';
import { createSupabaseAnonClient, createSupabaseUserClient, getSupabaseAdmin } from '../lib/supabase.js';
import {
  extractProfileDetailsFromPreferences,
  loadOrCreateUserProfile,
  normalizeSafeAvatarUrl,
  optionalAuth,
  requireAuth,
  type AuthIdentityLike,
} from '../middleware/auth.js';
import { AppError, asyncHandler } from '../middleware/errorHandler.js';
import { authEndpointLimiter, createSlidingWindowLimiter } from '../middleware/rateLimiter.js';
import {
  defaultLoginRateLimiter,
  formatLockoutDuration,
  getClientIp,
  verifyTurnstileToken,
  writeAuthAuditLog,
} from '../services/authRateLimitService.js';

export const authRouter = Router();

const emailSchema = z.string().trim().email('Enter a valid email address.');

const loginBodySchema = z.object({
  email: emailSchema,
  password: z.string().min(1, 'Password is required.'),
  turnstileToken: z.string().optional(),
});

const signupBodySchema = z.object({
  fullName: z.string().trim().min(2, 'Full name must be at least 2 characters.').max(120),
  email: emailSchema,
  password: z.string().min(8, 'Password must be at least 8 characters.').max(128),
});

const refreshBodySchema = z.object({
  refreshToken: z.string().min(10, 'Refresh token is required.'),
});

const forgotPasswordBodySchema = z.object({
  email: emailSchema,
});

const resetPasswordBodySchema = z
  .object({
    accessToken: z.string().min(10).optional(),
    tokenHash: z.string().min(6).optional(),
    email: emailSchema.optional(),
    code: z.string().trim().min(4).max(16).optional(),
    newPassword: z.string().min(8, 'Password must be at least 8 characters.').max(128),
  })
  .refine((val) => Boolean(val.accessToken || val.tokenHash || (val.email && val.code)), {
    message: 'Provide a valid recovery link token or email + verification code.',
  });

const oauthExchangeSchema = z
  .object({
    accessToken: z.string().min(10).optional(),
    refreshToken: z.string().optional(),
    expiresAt: z.number().optional(),
    code: z.string().min(4).optional(),
  })
  .refine((val) => Boolean(val.accessToken || val.code), {
    message: 'Missing OAuth accessToken or authorization code.',
  });

const resendConfirmationSchema = z.object({
  email: emailSchema,
});

const confirmEmailSchema = z
  .object({
    tokenHash: z.string().min(6).optional(),
    accessToken: z.string().min(10).optional(),
    code: z.string().min(4).optional(),
    type: z.enum(['signup', 'email', 'magiclink']).optional(),
  })
  .refine((val) => Boolean(val.tokenHash || val.accessToken || val.code), {
    message: 'Missing email verification token or code.',
  });

const preferencesSchema = z.object({
  theme: z.enum(['light', 'dark']).optional(),
  emailNotifications: z.boolean().optional(),
  aiLanguage: z
    .enum([
      'en-IN',
      'en-US',
      'hinglish',
      'hi-IN',
      'es-ES',
      'fr-FR',
      'de-DE',
      'ta-IN',
      'te-IN',
      'bn-IN',
      'mr-IN',
      'ja-JP',
    ])
    .optional(),
  aiVoiceCountry: z
    .enum(['IN', 'US', 'GB', 'AU', 'CA', 'IE', 'DE', 'FR', 'ES', 'JP'])
    .optional(),
  aiVoiceGender: z.enum(['female', 'male']).optional(),
});

export const profileUpdateSchema = z.object({
  name: z.string().trim().min(2, 'Full name must be at least 2 characters.').max(120),
  avatarUrl: z.string().trim().max(220_000).nullable().optional(),
  headline: z.string().trim().max(120).optional().default(''),
  phone: z.string().trim().max(40).optional().default(''),
  location: z.string().trim().max(120).optional().default(''),
  bio: z.string().trim().max(500).optional().default(''),
  linkedinUrl: z.string().trim().max(300).optional().default(''),
  githubUrl: z.string().trim().max(300).optional().default(''),
  websiteUrl: z.string().trim().max(300).optional().default(''),
});

export function sanitizeOptionalProfileLink(raw: string | undefined, fieldLabel: string): string {
  const trimmed = (raw ?? '').trim();
  if (!trimmed) return '';
  if (/^(?:javascript|data|vbscript):/i.test(trimmed)) {
    throw new AppError(400, 'INVALID_PROFILE_LINK', `${fieldLabel} must use http or https.`);
  }
  const candidate = /^https?:\/\//i.test(trimmed) ? trimmed : `https://${trimmed}`;
  try {
    const parsed = new URL(candidate);
    if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') {
      throw new AppError(400, 'INVALID_PROFILE_LINK', `${fieldLabel} must use http or https.`);
    }
    return parsed.toString();
  } catch (err) {
    if (err instanceof AppError) throw err;
    throw new AppError(400, 'INVALID_PROFILE_LINK', `Enter a valid ${fieldLabel}.`);
  }
}

export const deleteAccountBodySchema = z.object({
  reason: z
    .string()
    .trim()
    .min(3, 'Please tell us why you are deleting your account.')
    .max(240, 'Reason must be 240 characters or fewer.'),
  details: z
    .string()
    .trim()
    .max(1000, 'Additional feedback must be 1000 characters or fewer.')
    .optional(),
});

export const publicFeedbackBodySchema = z.object({
  rating: z.coerce.number().int().min(1).max(5).default(5),
  category: z
    .enum(['general', 'latex', 'ats', 'interviewer', 'jobs', 'feature', 'bug'])
    .default('general'),
  name: z.string().trim().max(120).optional().default(''),
  email: z
    .string()
    .trim()
    .max(160)
    .refine((val) => !val || emailSchema.safeParse(val).success, {
      message: 'Enter a valid email address.',
    })
    .optional()
    .default(''),
  message: z
    .string()
    .trim()
    .min(3, 'Please share at least a few words of feedback.')
    .max(1000, 'Feedback must be 1000 characters or fewer.'),
});

const sensitiveAuthLimiter = createSlidingWindowLimiter({
  name: 'password reset',
  windowMs: 15 * 60 * 1000,
  maxRequests: 10,
  keyBy: 'ip',
  message: 'Too many password reset requests. Please wait a few minutes before retrying.',
});

authRouter.get(
  '/login-status',
  authEndpointLimiter,
  asyncHandler(async (req, res) => {
    const email = typeof req.query.email === 'string' ? req.query.email.trim().toLowerCase() : '';
    const ip = getClientIp(req);
    const status = await defaultLoginRateLimiter.getStatus(email, ip);
    res.json(status);
  }),
);

authRouter.post(
  '/login',
  asyncHandler(async (req, res) => {
    const parsed = loginBodySchema.parse(req.body);
    const normalizedEmail = parsed.email.trim().toLowerCase();
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';

    const preCheck = await defaultLoginRateLimiter.guardAttempt(normalizedEmail, ip);
    if (preCheck.isBlocked) {
      await writeAuthAuditLog({
        email: normalizedEmail,
        ipAddress: ip,
        userAgent,
        eventType: 'login_blocked',
        detail: `Pre-check lockout (${preCheck.failedAttempts} failures, ${preCheck.retryAfterSeconds}s left)`,
      });
      res.setHeader('Retry-After', String(preCheck.retryAfterSeconds));
      res.status(429).json({
        error: 'AUTH_RATE_LIMITED',
        message: `Too many failed login attempts (>${env.AUTH_MAX_FAILED_ATTEMPTS}). Login is blocked for ${formatLockoutDuration(preCheck.remainingMs)}.`,
        rateLimit: preCheck,
      });
      return;
    }

    if (preCheck.requiresTurnstile) {
      const okTurnstile = await verifyTurnstileToken(parsed.turnstileToken ?? '', ip);
      if (!okTurnstile) {
        await writeAuthAuditLog({
          email: normalizedEmail,
          ipAddress: ip,
          userAgent,
          eventType: 'turnstile_failed',
          detail: 'Missing or invalid Cloudflare Turnstile token',
        });
        res.status(400).json({
          error: 'TURNSTILE_REQUIRED',
          message: 'Complete the bot verification check before retrying.',
          rateLimit: preCheck,
        });
        return;
      }
    }

    const supabaseAnon = createSupabaseAnonClient();
    const { data, error } = await supabaseAnon.auth.signInWithPassword({
      email: normalizedEmail,
      password: parsed.password,
    });

    if (error && /email\s*not\s*confirmed|confirm\s*your\s*email|not\s*confirmed/i.test(error.message)) {
      await writeAuthAuditLog({
        email: normalizedEmail,
        ipAddress: ip,
        userAgent,
        eventType: 'login_blocked_unverified',
        detail: 'Blocked email/password sign-in prior to email confirmation',
      });
      res.status(403).json({
        error: 'EMAIL_NOT_CONFIRMED',
        email: normalizedEmail,
        message:
          'Confirm your email address first using the verification link sent to your Gmail/inbox before logging in with email and password.',
      });
      return;
    }

    if (error || !data.user || !data.session) {
      const updatedLimit = await defaultLoginRateLimiter.recordFailure(normalizedEmail, ip);
      await writeAuthAuditLog({
        email: normalizedEmail,
        ipAddress: ip,
        userAgent,
        eventType: updatedLimit.isBlocked ? 'login_blocked' : 'login_failed',
        detail: error?.message ?? 'Invalid email or password',
      });

      if (updatedLimit.isBlocked) {
        res.setHeader('Retry-After', String(updatedLimit.retryAfterSeconds));
        res.status(429).json({
          error: 'AUTH_RATE_LIMITED',
          message: `Too many failed login attempts (>${env.AUTH_MAX_FAILED_ATTEMPTS}). Login is blocked for ${formatLockoutDuration(updatedLimit.remainingMs)}.`,
          rateLimit: updatedLimit,
        });
        return;
      }

      const warningSuffix =
        updatedLimit.remainingAttempts === 0
          ? ` ${env.AUTH_MAX_FAILED_ATTEMPTS} failed attempts reached — next failed request will block login for ${env.AUTH_LOCKOUT_HOURS} hours.`
          : updatedLimit.failedAttempts >= 4
            ? ` (${updatedLimit.remainingAttempts} ${updatedLimit.remainingAttempts === 1 ? 'attempt' : 'attempts'} left before ${env.AUTH_LOCKOUT_HOURS}-hour block.)`
            : '';

      res.status(401).json({
        error: 'INVALID_CREDENTIALS',
        message: `Invalid email or password.${warningSuffix}`,
        rateLimit: updatedLimit,
      });
      return;
    }

    if (!data.user.email_confirmed_at && !data.user.confirmed_at) {
      await writeAuthAuditLog({
        userId: data.user.id,
        email: normalizedEmail,
        ipAddress: ip,
        userAgent,
        eventType: 'login_blocked_unverified',
        detail: 'Blocked unconfirmed email/password sign-in',
      });
      res.status(403).json({
        error: 'EMAIL_NOT_CONFIRMED',
        email: normalizedEmail,
        message:
          'Confirm your email address first using the verification link sent to your Gmail/inbox before logging in with email and password.',
      });
      return;
    }

    await defaultLoginRateLimiter.clearOnSuccess(normalizedEmail, ip);
    const profile = await loadOrCreateUserProfile({
      id: data.user.id,
      email: data.user.email,
      app_metadata: data.user.app_metadata,
      user_metadata: data.user.user_metadata,
      identities: data.user.identities as AuthIdentityLike[] | undefined,
    });

    await writeAuthAuditLog({
      userId: profile.id,
      email: profile.email,
      ipAddress: ip,
      userAgent,
      eventType: 'login_success',
      detail: 'Email/password sign-in succeeded',
    });

    res.json({
      user: profile,
      session: {
        accessToken: data.session.access_token,
        refreshToken: data.session.refresh_token,
        expiresAt: data.session.expires_at ?? Math.floor(Date.now() / 1000) + 3600,
      },
    });
  }),
);

authRouter.post(
  '/signup',
  authEndpointLimiter,
  asyncHandler(async (req, res) => {
    const parsed = signupBodySchema.parse(req.body);
    const normalizedEmail = parsed.email.trim().toLowerCase();
    const fullName = parsed.fullName.trim();
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';
    const emailRedirectTo = `${resolveAppCallbackOrigin(req)}/auth/callback?type=signup&next=/login`;

    const supabaseAdmin = getSupabaseAdmin();
    const { data: existingProfile } = await supabaseAdmin
      .from('profiles')
      .select('id')
      .eq('email', normalizedEmail)
      .maybeSingle();

    if (existingProfile?.id) {
      const { data: existingAuthUser } = await supabaseAdmin.auth.admin.getUserById(
        String(existingProfile.id),
      );
      if (existingAuthUser?.user?.email_confirmed_at || existingAuthUser?.user?.confirmed_at) {
        throw new AppError(
          409,
          'EMAIL_EXISTS',
          'An account with this email already exists. Log in or use Google Sign-In.',
        );
      }
    }

    const supabaseAnon = createSupabaseAnonClient();
    const { data, error } = await supabaseAnon.auth.signUp({
      email: normalizedEmail,
      password: parsed.password,
      options: {
        data: { full_name: fullName },
        emailRedirectTo,
      },
    });

    if (error) {
      await writeAuthAuditLog({
        email: normalizedEmail,
        ipAddress: ip,
        userAgent,
        eventType: 'signup_failed',
        detail: error.message,
      });
      if (/rate limit/i.test(error.message)) {
        throw new AppError(
          429,
          'SIGNUP_RATE_LIMIT',
          'Email rate limit reached on Supabase Auth. Please wait a few minutes and try again.',
        );
      }
      if (/error sending/i.test(error.message)) {
        throw new AppError(
          502,
          'EMAIL_SEND_FAILED',
          'Supabase could not send the confirmation email. Check Supabase Dashboard -> Authentication -> Emails -> SMTP Settings and Logs -> Auth Logs.',
        );
      }
      const isConflict = /already|registered|exists/i.test(error.message);
      throw new AppError(
        isConflict ? 409 : 400,
        isConflict ? 'EMAIL_EXISTS' : 'SIGNUP_FAILED',
        isConflict
          ? 'An account with this email already exists. Log in or use Google Sign-In.'
          : error.message,
      );
    }

    if (!data.user) {
      throw new AppError(400, 'SIGNUP_FAILED', 'Unable to create user account.');
    }

    if (Array.isArray(data.user.identities) && data.user.identities.length === 0) {
      throw new AppError(
        409,
        'EMAIL_EXISTS',
        'An account with this email already exists. Log in or confirm your email from your inbox.',
      );
    }

    // Guard against Supabase "Confirm email = OFF" bypass: force verification required
    if (data.session || data.user.email_confirmed_at) {
      await supabaseAdmin.auth.admin.deleteUser(data.user.id).catch(() => {});
      throw new AppError(
        503,
        'EMAIL_VERIFICATION_UNCONFIGURED',
        'Email confirmation is disabled on Supabase Auth. Enable "Confirm email" in Supabase Auth -> Providers -> Email.',
      );
    }

    const profile = await loadOrCreateUserProfile({
      id: data.user.id,
      email: normalizedEmail,
      app_metadata: data.user.app_metadata,
      user_metadata: { full_name: fullName },
    });

    await writeAuthAuditLog({
      userId: profile.id,
      email: profile.email,
      ipAddress: ip,
      userAgent,
      eventType: 'signup_success',
      detail: 'Signed up; confirmation email sent via Supabase Auth template',
    });

    res.status(201).json({
      user: profile,
      session: null,
      requiresEmailVerification: true,
      message: `Confirmation email sent to ${normalizedEmail}. Open your Gmail/inbox and confirm before logging in with email & password.`,
    });
  }),
);

authRouter.post(
  '/resend-confirmation',
  sensitiveAuthLimiter,
  asyncHandler(async (req, res) => {
    const parsed = resendConfirmationSchema.parse(req.body);
    const normalizedEmail = parsed.email.trim().toLowerCase();
    const emailRedirectTo = `${resolveAppCallbackOrigin(req)}/auth/callback?type=signup&next=/login`;

    const supabaseAdmin = getSupabaseAdmin();
    const { data: profileRow } = await supabaseAdmin
      .from('profiles')
      .select('id')
      .eq('email', normalizedEmail)
      .maybeSingle();

    if (profileRow?.id) {
      const { data: authUserRes } = await supabaseAdmin.auth.admin.getUserById(
        String(profileRow.id),
      );
      if (authUserRes?.user?.email_confirmed_at || authUserRes?.user?.confirmed_at) {
        res.json({
          email: normalizedEmail,
          alreadyConfirmed: true,
          message: 'Your email is already confirmed! You can log in with your email and password now.',
        });
        return;
      }
    }

    const supabaseAnon = createSupabaseAnonClient();
    const { error } = await supabaseAnon.auth.resend({
      type: 'signup',
      email: normalizedEmail,
      options: { emailRedirectTo },
    });
    if (error && !/already|not found/i.test(error.message)) {
      if (/error sending/i.test(error.message)) {
        throw new AppError(
          502,
          'EMAIL_SEND_FAILED',
          'Supabase could not send the confirmation email. Check Supabase Dashboard -> Authentication -> Emails -> SMTP Settings.',
        );
      }
      throw new AppError(
        /rate limit/i.test(error.message) ? 429 : 400,
        'RESEND_FAILED',
        error.message,
      );
    }

    res.json({
      email: normalizedEmail,
      message: `Confirmation email re-sent to ${normalizedEmail}. Check your Gmail inbox and spam folder.`,
    });
  }),
);

authRouter.post(
  '/confirm-email',
  authEndpointLimiter,
  asyncHandler(async (req, res) => {
    const parsed = confirmEmailSchema.parse(req.body);
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';
    const supabaseAnon = createSupabaseAnonClient();
    const supabaseAdmin = getSupabaseAdmin();

    let verifiedUser: {
      id: string;
      email?: string | null;
      email_confirmed_at?: string | null;
      confirmed_at?: string | null;
      app_metadata?: Record<string, unknown>;
      user_metadata?: Record<string, unknown>;
      identities?: AuthIdentityLike[];
    } | null = null;

    if (parsed.tokenHash) {
      const otpType =
        parsed.type === 'magiclink'
          ? 'magiclink'
          : parsed.type === 'email'
            ? 'email'
            : 'signup';
      const { data, error } = await supabaseAnon.auth.verifyOtp({
        token_hash: parsed.tokenHash,
        type: otpType,
      });
      if (error || !data.user) {
        throw new AppError(400, 'CONFIRM_FAILED', error?.message ?? 'Invalid or expired confirmation link.');
      }
      verifiedUser = data.user;
    } else if (parsed.code) {
      const { data, error } = await supabaseAnon.auth.exchangeCodeForSession(parsed.code);
      if (error || !data.user) {
        throw new AppError(400, 'CONFIRM_FAILED', error?.message ?? 'Invalid or expired confirmation code.');
      }
      verifiedUser = data.user;
    } else if (parsed.accessToken) {
      const { data, error } = await supabaseAdmin.auth.getUser(parsed.accessToken);
      if (error || !data.user) {
        throw new AppError(400, 'CONFIRM_FAILED', error?.message ?? 'Invalid or expired verification token.');
      }
      verifiedUser = data.user;
    }

    if (!verifiedUser || (!verifiedUser.email_confirmed_at && !verifiedUser.confirmed_at)) {
      throw new AppError(400, 'CONFIRM_FAILED', 'Email confirmation could not be verified.');
    }

    const profile = await loadOrCreateUserProfile({
      id: verifiedUser.id,
      email: verifiedUser.email,
      app_metadata: { ...verifiedUser.app_metadata, provider: 'email' },
      user_metadata: verifiedUser.user_metadata,
      identities: verifiedUser.identities,
    });

    await writeAuthAuditLog({
      userId: profile.id,
      email: profile.email,
      ipAddress: ip,
      userAgent,
      eventType: 'email_confirmed',
      detail: 'Email address verified via confirmation link',
    });

    res.json({
      verified: true,
      email: profile.email,
      message: `Email (${profile.email}) confirmed! You can now log in with your email and password.`,
    });
  }),
);

function resolveAppCallbackOrigin(req: Request): string {
  const originHeader = req.get('origin')?.trim().replace(/\/+$/, '');
  if (originHeader && env.appOrigins.includes(originHeader)) {
    return originHeader;
  }
  const refererHeader = req.get('referer')?.trim();
  if (refererHeader) {
    try {
      const refOrigin = new URL(refererHeader).origin.replace(/\/+$/, '');
      if (env.appOrigins.includes(refOrigin)) {
        return refOrigin;
      }
    } catch {
      // Ignore malformed Referer header
    }
  }
  return env.appPublicUrl;
}

async function isGoogleProviderEnabledInSupabase(): Promise<boolean | null> {
  if (!env.isSupabaseConfigured || env.NODE_ENV === 'test') {
    return null;
  }
  try {
    const baseUrl = env.SUPABASE_URL.replace(/\/+$/, '');
    const res = await fetch(`${baseUrl}/auth/v1/settings`, {
      headers: {
        apikey: env.SUPABASE_ANON_KEY,
        Accept: 'application/json',
      },
      signal: AbortSignal.timeout(4000),
    });
    if (!res.ok) return null;
    const data = (await res.json()) as { external?: Record<string, boolean> };
    if (data?.external && typeof data.external.google === 'boolean') {
      return data.external.google;
    }
  } catch {
    // Non-fatal precheck failure; fall back to normal OAuth URL generation
  }
  return null;
}

authRouter.get(
  '/google/url',
  authEndpointLimiter,
  asyncHandler(async (req, res) => {
    const redirectParam = typeof req.query.redirect === 'string' ? req.query.redirect : '/dashboard';
    const safeNext =
      redirectParam.startsWith('/') && !redirectParam.startsWith('//') ? redirectParam : '/dashboard';
    const callbackUrl = `${resolveAppCallbackOrigin(req)}/auth/callback?next=${encodeURIComponent(safeNext)}`;

    const supabaseAnon = createSupabaseAnonClient();
    const googleEnabled = await isGoogleProviderEnabledInSupabase();
    if (googleEnabled === false) {
      throw new AppError(
        503,
        'GOOGLE_OAUTH_DISABLED',
        'Google Sign-In is disabled on Supabase Auth. Enable Google in Supabase Dashboard -> Authentication -> Providers -> Google (Client ID & Client Secret) and add /auth/callback to Redirect URLs.',
      );
    }

    const { data, error } = await supabaseAnon.auth.signInWithOAuth({
      provider: 'google',
      options: {
        redirectTo: callbackUrl,
        skipBrowserRedirect: true,
        queryParams: {
          access_type: 'offline',
          prompt: 'select_account',
        },
      },
    });

    if (error || !data?.url) {
      throw new AppError(
        502,
        'OAUTH_URL_ERROR',
        error?.message ?? 'Unable to initialize Google OAuth URL.',
      );
    }

    res.json({ url: data.url });
  }),
);

authRouter.post(
  '/oauth/callback',
  authEndpointLimiter,
  asyncHandler(async (req, res) => {
    const parsed = oauthExchangeSchema.parse(req.body);
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';

    let accessToken = parsed.accessToken;
    let refreshToken = parsed.refreshToken ?? '';
    let expiresAt = parsed.expiresAt ?? Math.floor(Date.now() / 1000) + 3600;

    if (!accessToken && parsed.code) {
      const supabaseAnon = createSupabaseAnonClient();
      const { data, error } = await supabaseAnon.auth.exchangeCodeForSession(parsed.code);
      if (error || !data.session) {
        throw new AppError(401, 'OAUTH_EXCHANGE_FAILED', error?.message ?? 'Invalid OAuth code.');
      }
      accessToken = data.session.access_token;
      refreshToken = data.session.refresh_token;
      expiresAt = data.session.expires_at ?? expiresAt;
    }

    if (!accessToken) {
      throw new AppError(401, 'OAUTH_EXCHANGE_FAILED', 'Missing access token from Google OAuth.');
    }

    const supabaseAdmin = getSupabaseAdmin();
    const { data: userData, error: userErr } = await supabaseAdmin.auth.getUser(accessToken);
    if (userErr || !userData?.user) {
      throw new AppError(401, 'INVALID_TOKEN', 'Invalid or expired OAuth access token.');
    }

    const hasGoogleIdentity =
      userData.user.app_metadata?.provider === 'google' ||
      (Array.isArray(userData.user.identities) &&
        userData.user.identities.some((id) => id.provider === 'google'));

    const profile = await loadOrCreateUserProfile({
      id: userData.user.id,
      email: userData.user.email,
      app_metadata: {
        ...userData.user.app_metadata,
        provider: hasGoogleIdentity ? 'google' : String(userData.user.app_metadata?.provider ?? 'email'),
      },
      user_metadata: userData.user.user_metadata,
      identities: userData.user.identities as AuthIdentityLike[] | undefined,
    });

    await writeAuthAuditLog({
      userId: profile.id,
      email: profile.email,
      ipAddress: ip,
      userAgent,
      eventType: 'oauth_exchange',
      detail: 'Google OAuth session verified',
    });

    res.json({
      user: profile,
      session: {
        accessToken,
        refreshToken,
        expiresAt,
      },
    });
  }),
);

authRouter.post(
  '/refresh',
  authEndpointLimiter,
  asyncHandler(async (req, res) => {
    const parsed = refreshBodySchema.parse(req.body);
    const supabaseAnon = createSupabaseAnonClient();
    const { data, error } = await supabaseAnon.auth.refreshSession({
      refresh_token: parsed.refreshToken,
    });

    if (error || !data.session || !data.user) {
      throw new AppError(401, 'REFRESH_FAILED', 'Session expired. Please sign in again.');
    }

    const profile = await loadOrCreateUserProfile({
      id: data.user.id,
      email: data.user.email,
      app_metadata: data.user.app_metadata,
      user_metadata: data.user.user_metadata,
      identities: data.user.identities as AuthIdentityLike[] | undefined,
    });

    res.json({
      user: profile,
      session: {
        accessToken: data.session.access_token,
        refreshToken: data.session.refresh_token,
        expiresAt: data.session.expires_at ?? Math.floor(Date.now() / 1000) + 3600,
      },
    });
  }),
);

authRouter.post(
  '/forgot-password',
  sensitiveAuthLimiter,
  asyncHandler(async (req, res) => {
    const parsed = forgotPasswordBodySchema.parse(req.body);
    const normalizedEmail = parsed.email.trim().toLowerCase();
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';
    const resetRedirectTo = `${resolveAppCallbackOrigin(req)}/forgot-password`;

    const supabaseAnon = createSupabaseAnonClient();
    const { error } = await supabaseAnon.auth.resetPasswordForEmail(normalizedEmail, {
      redirectTo: resetRedirectTo,
    });

    await writeAuthAuditLog({
      email: normalizedEmail,
      ipAddress: ip,
      userAgent,
      eventType: 'password_reset_request',
      detail: error ? `Error: ${error.message}` : 'Reset email requested via Supabase Auth template',
    });

    if (error) {
      if (/rate limit/i.test(error.message)) {
        throw new AppError(
          429,
          'RESET_RATE_LIMIT',
          'Too many password reset email requests. Please wait a few minutes and try again.',
        );
      }
      if (/error sending/i.test(error.message)) {
        throw new AppError(
          502,
          'EMAIL_SEND_FAILED',
          'Supabase could not send the password reset email. Check Supabase Dashboard -> Authentication -> Emails -> SMTP Settings.',
        );
      }
    }

    res.json({
      email: normalizedEmail,
      message:
        'If an account exists for this email, a password reset link has been sent to your inbox. Open the link to change your password.',
    });
  }),
);

authRouter.post(
  '/reset-password',
  sensitiveAuthLimiter,
  asyncHandler(async (req, res) => {
    const parsed = resetPasswordBodySchema.parse(req.body);
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';

    let recoveryAccessToken = parsed.accessToken;
    let resolvedEmail = parsed.email?.trim().toLowerCase() ?? '';

    if (!recoveryAccessToken && parsed.tokenHash) {
      const supabaseAnon = createSupabaseAnonClient();
      const { data: verifyData, error: verifyErr } = await supabaseAnon.auth.verifyOtp({
        token_hash: parsed.tokenHash,
        type: 'recovery',
      });
      if (verifyErr || !verifyData.session) {
        throw new AppError(
          400,
          'INVALID_RESET_LINK',
          verifyErr?.message ?? 'Invalid or expired password reset link. Request a fresh link.',
        );
      }
      recoveryAccessToken = verifyData.session.access_token;
      resolvedEmail = verifyData.user?.email?.toLowerCase() ?? resolvedEmail;
    } else if (!recoveryAccessToken && parsed.email && parsed.code) {
      const supabaseAnon = createSupabaseAnonClient();
      const { data: verifyData, error: verifyErr } = await supabaseAnon.auth.verifyOtp({
        email: parsed.email.trim().toLowerCase(),
        token: parsed.code.trim(),
        type: 'recovery',
      });
      if (verifyErr || !verifyData.session) {
        throw new AppError(
          400,
          'INVALID_RESET_CODE',
          verifyErr?.message ?? 'Invalid or expired recovery code. Request a fresh password reset email.',
        );
      }
      recoveryAccessToken = verifyData.session.access_token;
      resolvedEmail = verifyData.user?.email?.toLowerCase() ?? resolvedEmail;
    }

    if (!recoveryAccessToken) {
      throw new AppError(400, 'RECOVERY_TOKEN_REQUIRED', 'Missing valid recovery token.');
    }

    const userClient = createSupabaseUserClient(recoveryAccessToken);
    const { data: updatedData, error: updateErr } = await userClient.auth.updateUser({
      password: parsed.newPassword,
    });

    if (updateErr || !updatedData.user) {
      throw new AppError(
        400,
        'PASSWORD_UPDATE_FAILED',
        updateErr?.message ?? 'Unable to update password. Recovery link may have expired.',
      );
    }

    resolvedEmail = updatedData.user.email?.toLowerCase() ?? resolvedEmail;
    if (resolvedEmail) {
      await defaultLoginRateLimiter.clearOnSuccess(resolvedEmail, ip);
    }

    await writeAuthAuditLog({
      userId: updatedData.user.id,
      email: resolvedEmail,
      ipAddress: ip,
      userAgent,
      eventType: 'password_reset_confirm',
      detail: 'Password updated via Supabase recovery flow',
    });

    res.json({
      email: resolvedEmail,
      message: 'Password updated successfully. Please log in with your new password.',
    });
  }),
);

authRouter.post(
  '/logout',
  asyncHandler(async (req, res) => {
    const authHeader = req.headers.authorization;
    const token = authHeader?.startsWith('Bearer ') ? authHeader.slice(7).trim() : '';
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';

    if (token && env.isSupabaseConfigured) {
      try {
        const supabaseAdmin = getSupabaseAdmin();
        const { data } = await supabaseAdmin.auth.getUser(token);
        if (data?.user) {
          await writeAuthAuditLog({
            userId: data.user.id,
            email: data.user.email,
            ipAddress: ip,
            userAgent,
            eventType: 'logout',
            detail: 'User signed out',
          });
        }
      } catch {
        // Ignore logout token inspection errors
      }
    }

    res.json({ ok: true });
  }),
);

authRouter.get(
  '/me',
  requireAuth,
  asyncHandler(async (req, res) => {
    res.json({ user: req.auth!.user });
  }),
);

authRouter.patch(
  '/preferences',
  requireAuth,
  asyncHandler(async (req, res) => {
    const parsed = preferencesSchema.parse(req.body);
    const supabase = getSupabaseAdmin();
    const { data: existingRow } = await supabase
      .from('profiles')
      .select('preferences')
      .eq('id', req.auth!.user.id)
      .maybeSingle();

    const storedPrefs = (existingRow?.preferences as Record<string, unknown> | null) ?? {};
    const currentPrefs = req.auth!.user.preferences ?? {
      theme: 'light' as const,
      emailNotifications: true,
    };
    const nextPrefs = {
      ...storedPrefs,
      ...currentPrefs,
      ...parsed,
    };

    const { error } = await supabase
      .from('profiles')
      .update({
        preferences: nextPrefs,
        updated_at: new Date().toISOString(),
      })
      .eq('id', req.auth!.user.id);

    if (error) {
      throw new AppError(500, 'PROFILE_UPDATE_FAILED', error.message);
    }

    res.json({
      user: {
        ...req.auth!.user,
        preferences: {
          theme: nextPrefs.theme === 'dark' ? 'dark' : 'light',
          emailNotifications:
            typeof nextPrefs.emailNotifications === 'boolean'
              ? nextPrefs.emailNotifications
              : true,
          ...(typeof (nextPrefs as Record<string, unknown>).aiLanguage === 'string'
            ? { aiLanguage: String((nextPrefs as Record<string, unknown>).aiLanguage) }
            : {}),
          ...(typeof (nextPrefs as Record<string, unknown>).aiVoiceCountry === 'string'
            ? {
                aiVoiceCountry: String(
                  (nextPrefs as Record<string, unknown>).aiVoiceCountry,
                ).toUpperCase(),
              }
            : {}),
          ...((nextPrefs as Record<string, unknown>).aiVoiceGender === 'male' ||
          (nextPrefs as Record<string, unknown>).aiVoiceGender === 'female'
            ? {
                aiVoiceGender: (nextPrefs as Record<string, unknown>).aiVoiceGender as
                  | 'female'
                  | 'male',
              }
            : {}),
        },
      },
    });
  }),
);

authRouter.patch(
  '/profile',
  requireAuth,
  asyncHandler(async (req, res) => {
    const parsed = profileUpdateSchema.parse(req.body);
    const currentUser = req.auth!.user;
    const supabase = getSupabaseAdmin();
    const { data: existingRow } = await supabase
      .from('profiles')
      .select('preferences')
      .eq('id', currentUser.id)
      .maybeSingle();

    const storedPrefs = (existingRow?.preferences as Record<string, unknown> | null) ?? {};
    const nextPrefs: Record<string, unknown> = {
      ...storedPrefs,
      theme: storedPrefs.theme ?? currentUser.preferences?.theme ?? 'light',
      emailNotifications:
        storedPrefs.emailNotifications ?? currentUser.preferences?.emailNotifications ?? true,
      ...(currentUser.preferences?.aiLanguage && !storedPrefs.aiLanguage
        ? { aiLanguage: currentUser.preferences.aiLanguage }
        : {}),
    };

    if (parsed.avatarUrl === null || parsed.avatarUrl === '') {
      delete nextPrefs.avatarUrl;
      delete nextPrefs.avatar_url;
      nextPrefs.avatarRemoved = true;
    } else if (typeof parsed.avatarUrl === 'string') {
      const normalizedAvatar = normalizeSafeAvatarUrl(parsed.avatarUrl);
      if (!normalizedAvatar) {
        throw new AppError(
          400,
          'INVALID_AVATAR_URL',
          'Profile photo must be a valid http/https URL or PNG/JPG/WebP image under 200 KB.',
        );
      }
      nextPrefs.avatarUrl = normalizedAvatar;
      delete nextPrefs.avatarRemoved;
    }

    const linkedinUrl = sanitizeOptionalProfileLink(parsed.linkedinUrl, 'LinkedIn URL');
    const githubUrl = sanitizeOptionalProfileLink(parsed.githubUrl, 'GitHub URL');
    const websiteUrl = sanitizeOptionalProfileLink(parsed.websiteUrl, 'Portfolio URL');

    const profilePayload: Record<string, string> = {};
    if (parsed.headline.trim()) profilePayload.headline = parsed.headline.trim();
    if (parsed.phone.trim()) profilePayload.phone = parsed.phone.trim();
    if (parsed.location.trim()) profilePayload.location = parsed.location.trim();
    if (parsed.bio.trim()) profilePayload.bio = parsed.bio.trim();
    if (linkedinUrl) profilePayload.linkedinUrl = linkedinUrl;
    if (githubUrl) profilePayload.githubUrl = githubUrl;
    if (websiteUrl) profilePayload.websiteUrl = websiteUrl;

    if (Object.keys(profilePayload).length > 0) {
      nextPrefs.profile = profilePayload;
    } else {
      delete nextPrefs.profile;
    }

    const cleanName = parsed.name.trim();
    const { error } = await supabase
      .from('profiles')
      .update({
        full_name: cleanName,
        preferences: nextPrefs,
        updated_at: new Date().toISOString(),
      })
      .eq('id', currentUser.id);

    if (error) {
      throw new AppError(500, 'PROFILE_UPDATE_FAILED', error.message);
    }

    await supabase.auth.admin
      .updateUserById(currentUser.id, {
        user_metadata: { full_name: cleanName },
      })
      .catch(() => {});

    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';
    await writeAuthAuditLog({
      userId: currentUser.id,
      email: currentUser.email,
      ipAddress: ip,
      userAgent,
      eventType: 'profile_updated',
      detail: 'User updated profile details',
    });

    const nextAvatar =
      nextPrefs.avatarRemoved === true
        ? undefined
        : normalizeSafeAvatarUrl(nextPrefs.avatarUrl) ??
          normalizeSafeAvatarUrl(nextPrefs.avatar_url);
    const nextProfile = extractProfileDetailsFromPreferences(nextPrefs);

    res.json({
      message: 'Profile saved successfully.',
      user: {
        id: currentUser.id,
        name: cleanName,
        email: currentUser.email,
        ...(nextAvatar ? { avatarUrl: nextAvatar } : {}),
        provider: currentUser.provider,
        role: currentUser.role,
        ...(nextProfile ? { profile: nextProfile } : {}),
        preferences: {
          theme: nextPrefs.theme === 'dark' ? 'dark' : 'light',
          emailNotifications:
            typeof nextPrefs.emailNotifications === 'boolean'
              ? nextPrefs.emailNotifications
              : true,
          ...(typeof nextPrefs.aiLanguage === 'string' && nextPrefs.aiLanguage.trim()
            ? { aiLanguage: nextPrefs.aiLanguage.trim() }
            : {}),
          ...(typeof nextPrefs.aiVoiceCountry === 'string' && nextPrefs.aiVoiceCountry.trim()
            ? { aiVoiceCountry: nextPrefs.aiVoiceCountry.trim().toUpperCase() }
            : {}),
          ...(nextPrefs.aiVoiceGender === 'male' || nextPrefs.aiVoiceGender === 'female'
            ? { aiVoiceGender: nextPrefs.aiVoiceGender }
            : {}),
        },
      },
    });
  }),
);

async function purgeUserStorageObjects(userId: string): Promise<void> {
  const supabase = getSupabaseAdmin();
  for (const bucket of ['user-uploads', 'compiled-pdfs'] as const) {
    try {
      const { data: items, error } = await supabase.storage.from(bucket).list(userId, { limit: 1000 });
      if (error || !Array.isArray(items) || items.length === 0) continue;
      const objectPaths = items
        .filter((item) => Boolean(item?.name && item.id !== null))
        .map((item) => `${userId}/${item.name}`);
      if (objectPaths.length > 0) {
        await supabase.storage.from(bucket).remove(objectPaths);
      }
    } catch {
      // Best-effort storage cleanup should not block account deletion
    }
  }
}

authRouter.delete(
  '/account',
  requireAuth,
  asyncHandler(async (req, res) => {
    const parsed = deleteAccountBodySchema.parse(req.body);
    const user = req.auth!.user;
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';
    const cleanReason = parsed.reason.trim();
    const cleanDetails = parsed.details?.trim() || '';

    await purgeUserStorageObjects(user.id);

    const supabase = getSupabaseAdmin();
    const { error: deleteErr } = await supabase.auth.admin.deleteUser(user.id);
    if (deleteErr) {
      throw new AppError(
        500,
        'ACCOUNT_DELETE_FAILED',
        deleteErr.message || 'Unable to delete account right now. Please try again.',
      );
    }

    try {
      const { error: feedbackErr } = await supabase.from('account_deletion_feedback').insert({
        user_id: user.id,
        email: user.email,
        auth_provider: user.provider,
        reason: cleanReason,
        details: cleanDetails,
      });
      if (feedbackErr && feedbackErr.code !== '42P01' && feedbackErr.code !== 'PGRST205') {
        console.warn('[froggie-backend] account_deletion_feedback insert failed:', feedbackErr.message);
      }
    } catch {
      // Non-fatal exit feedback insert
    }

    await defaultLoginRateLimiter.clearOnSuccess(user.email, ip).catch(() => {});

    const auditDetail = cleanDetails
      ? `Reason: ${cleanReason} | Details: ${cleanDetails}`
      : `Reason: ${cleanReason}`;

    await writeAuthAuditLog({
      userId: user.id,
      email: user.email,
      ipAddress: ip,
      userAgent,
      eventType: 'account_deleted',
      detail: auditDetail,
    });

    res.json({
      deleted: true,
      email: user.email,
      message: 'Your Froggie account and associated data have been permanently deleted.',
    });
  }),
);

authRouter.post(
  '/feedback',
  sensitiveAuthLimiter,
  optionalAuth,
  asyncHandler(async (req, res) => {
    const parsed = publicFeedbackBodySchema.parse(req.body);
    const ip = getClientIp(req);
    const userAgent = req.get('user-agent') ?? '';
    const senderEmail = parsed.email?.trim().toLowerCase() || req.auth?.user.email || null;
    const senderName = parsed.name?.trim() || req.auth?.user.name || 'Visitor';

    await writeAuthAuditLog({
      userId: req.auth?.user.id ?? null,
      email: senderEmail,
      ipAddress: ip,
      userAgent,
      eventType: 'user_feedback',
      detail: `[${parsed.rating}★ • ${parsed.category}] ${senderName}: ${parsed.message}`,
    });

    res.status(201).json({
      ok: true,
      message: 'Thank you for your feedback! Froggie received your note.',
    });
  }),
);
