import assert from 'node:assert/strict';
import type { AddressInfo } from 'node:net';
import test from 'node:test';

process.env.NODE_ENV = 'test';
process.env.SUPABASE_URL = '';
process.env.SUPABASE_ANON_KEY = '';
process.env.SUPABASE_SERVICE_ROLE_KEY = '';

const { createApp } = await import('../src/app.js');
const {
  buildConfirmationEmailMessage,
  buildPasswordResetOtpEmailMessage,
} = await import('../src/services/authMailService.js');
const { defaultLoginRateLimiter } = await import('../src/services/authRateLimitService.js');
const { extractAvatarUrlFromAuthInput, normalizeSafeAvatarUrl } = await import(
  '../src/middleware/auth.js'
);
const { deleteAccountBodySchema, profileUpdateSchema, sanitizeOptionalProfileLink } =
  await import('../src/routes/auth.routes.js');

async function withTestServer(fn: (baseUrl: string) => Promise<void>) {
  const app = createApp();
  const server = await new Promise<ReturnType<typeof app.listen>>((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const addr = server.address() as AddressInfo;
  const baseUrl = `http://127.0.0.1:${addr.port}`;
  try {
    await fn(baseUrl);
  } finally {
    await new Promise<void>((resolve, reject) => {
      server.close((err) => (err ? reject(err) : resolve()));
    });
  }
}

test('HTTP routes enforce auth, return health, and enforce 429 login lockout', async () => {
  await withTestServer(async (baseUrl) => {
    const healthRes = await fetch(`${baseUrl}/health`);
    assert.equal(healthRes.status, 200);
    const healthJson = (await healthRes.json()) as { status: string };
    assert.equal(healthJson.status, 'ok');

    // Protected route rejects unauthenticated requests with 401
    const resumesRes = await fetch(`${baseUrl}/api/resumes`);
    assert.equal(resumesRes.status, 401);

    const deleteAccountRes = await fetch(`${baseUrl}/api/auth/account`, {
      method: 'DELETE',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ reason: 'Got a job / no longer job hunting' }),
    });
    assert.equal(deleteAccountRes.status, 401);
    const deleteAccountJson = (await deleteAccountRes.json()) as { error: string };
    assert.equal(deleteAccountJson.error, 'UNAUTHORIZED');

    const updateProfileRes = await fetch(`${baseUrl}/api/auth/profile`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name: 'Sujeet Sharma', headline: 'Software Engineer' }),
    });
    assert.equal(updateProfileRes.status, 401);
    const updateProfileJson = (await updateProfileRes.json()) as { error: string };
    assert.equal(updateProfileJson.error, 'UNAUTHORIZED');

    // Public feedback endpoint validates payload and accepts valid feedback
    const badFeedbackRes = await fetch(`${baseUrl}/api/auth/feedback`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ rating: 5, message: 'hi' }),
    });
    assert.equal(badFeedbackRes.status, 400);

    const okFeedbackRes = await fetch(`${baseUrl}/api/auth/feedback`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        rating: 5,
        category: 'feature',
        name: 'Sujeet',
        message: 'Love the LaTeX IDE and Froggie homepage!',
      }),
    });
    assert.equal(okFeedbackRes.status, 201);
    const okFeedbackJson = (await okFeedbackRes.json()) as { ok: boolean };
    assert.equal(okFeedbackJson.ok, true);

    // Protected feature endpoints must reject unauthenticated callers with 401
    const protectedGetPaths = [
      '/api/resumes',
      '/templates',
      '/api/templates',
      '/templates/classic/preview.pdf',
      '/api/jobs',
      '/api/analytics/growth',
      '/api/auth/me',
    ];
    for (const path of protectedGetPaths) {
      const res = await fetch(`${baseUrl}${path}`);
      assert.equal(res.status, 401, `Expected 401 for unauthenticated GET ${path}`);
    }

    const unauthCompileRes = await fetch(`${baseUrl}/api/latex/compile`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        entryFile: 'resume.tex',
        files: [{ path: 'resume.tex', content: '\\documentclass{article}\\begin{document}Hi\\end{document}' }],
      }),
    });
    assert.equal(unauthCompileRes.status, 401);

    const unauthAiRes = await fetch(`${baseUrl}/api/ai/fix-latex`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ filePath: 'resume.tex', latexSource: 'a', issueTitle: 'Err' }),
    });
    assert.equal(unauthAiRes.status, 401);

    const unauthAtsRes = await fetch(`${baseUrl}/api/ats/analyze`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({}),
    });
    assert.equal(unauthAtsRes.status, 401);

    // Simulate 7 failures on default limiter and confirm POST /api/auth/login returns 429 + Retry-After
    const email = 'http-test@example.com';
    const ip = '127.0.0.1';
    for (let i = 0; i < 7; i += 1) {
      await defaultLoginRateLimiter.recordFailure(email, ip);
    }

    const statusRes = await fetch(`${baseUrl}/api/auth/login-status?email=${encodeURIComponent(email)}`);
    assert.equal(statusRes.status, 200);
    const statusJson = (await statusRes.json()) as { failedAttempts: number; remainingAttempts: number };
    assert.equal(statusJson.failedAttempts, 7);
    assert.equal(statusJson.remainingAttempts, 0);

    const loginRes = await fetch(`${baseUrl}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password: 'wrong-password' }),
    });
    assert.equal(loginRes.status, 429);
    assert.ok(Number(loginRes.headers.get('retry-after')) > 10000);
    const loginJson = (await loginRes.json()) as { error: string; rateLimit: { isBlocked: boolean } };
    assert.equal(loginJson.error, 'AUTH_RATE_LIMITED');
    assert.equal(loginJson.rateLimit.isBlocked, true);

    await defaultLoginRateLimiter.clearOnSuccess(email, ip);

    // Google OAuth URL reports 503 SUPABASE_NOT_CONFIGURED cleanly when Supabase env is unset
    const googleUrlRes = await fetch(`${baseUrl}/api/auth/google/url?redirect=%2Fdashboard`);
    assert.equal(googleUrlRes.status, 503);
    const googleUrlJson = (await googleUrlRes.json()) as { error: string };
    assert.equal(googleUrlJson.error, 'SUPABASE_NOT_CONFIGURED');

    // OAuth callback rejects empty payloads with 400 VALIDATION_ERROR
    const oauthRes = await fetch(`${baseUrl}/api/auth/oauth/callback`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({}),
    });
    assert.equal(oauthRes.status, 400);
    const oauthJson = (await oauthRes.json()) as { error: string };
    assert.equal(oauthJson.error, 'VALIDATION_ERROR');

    // Reset password validates missing recovery token or email+code
    const resetRes = await fetch(`${baseUrl}/api/auth/reset-password`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ newPassword: 'ValidPassword123' }),
    });
    assert.equal(resetRes.status, 400);
    const resetJson = (await resetRes.json()) as { error: string };
    assert.equal(resetJson.error, 'VALIDATION_ERROR');
  });
});

test('authMailService builds genuine confirmation link and password reset OTP MIME messages', () => {
  const confirmMsg = buildConfirmationEmailMessage('auth@froggie.site', {
    toEmail: 'user@gmail.com',
    fullName: 'Aarav',
    confirmationUrl: 'https://example.supabase.co/auth/v1/verify?token=abc&type=signup',
  });
  assert.match(confirmMsg.rawMime, /Date:/);
  assert.match(confirmMsg.rawMime, /Message-ID:/);
  assert.match(confirmMsg.rawMime, /https:\/\/example\.supabase\.co\/auth\/v1\/verify\?token=abc&amp;type=signup/);

  const otpMsg = buildPasswordResetOtpEmailMessage('auth@froggie.site', {
    toEmail: 'user@gmail.com',
    fullName: 'Aarav',
    otpCode: '482910',
    resetUrl: 'https://example.supabase.co/auth/v1/verify?token=xyz&type=recovery',
  });
  assert.match(otpMsg.subject, /482910/);
  assert.match(otpMsg.rawMime, /Date:/);
  assert.match(otpMsg.rawMime, /Message-ID:/);
  assert.match(otpMsg.rawMime, /482910/);
});

test('extractAvatarUrlFromAuthInput extracts verified http/https avatar from user_metadata or Google identities', () => {
  assert.equal(
    extractAvatarUrlFromAuthInput({
      user_metadata: { avatar_url: 'https://lh3.googleusercontent.com/a/avatar-123=s96-c' },
    }),
    'https://lh3.googleusercontent.com/a/avatar-123=s96-c',
  );

  assert.equal(
    extractAvatarUrlFromAuthInput({
      identities: [
        { provider: 'email', identity_data: {} },
        { provider: 'google', identity_data: { picture: 'https://lh3.googleusercontent.com/a/pic-456' } },
      ],
    }),
    'https://lh3.googleusercontent.com/a/pic-456',
  );

  assert.equal(
    extractAvatarUrlFromAuthInput({
      user_metadata: { avatar_url: 'javascript:alert(1)' },
    }),
    undefined,
  );
});

test('deleteAccountBodySchema requires a valid exit reason before deleting account', () => {
  assert.equal(deleteAccountBodySchema.safeParse({}).success, false);
  assert.equal(deleteAccountBodySchema.safeParse({ reason: '  hi ' }).success, false);
  const valid = deleteAccountBodySchema.safeParse({
    reason: 'Got a job / no longer job hunting',
    details: 'Landed a role last week, thanks!',
  });
  assert.equal(valid.success, true);
  if (valid.success) {
    assert.equal(valid.data.reason, 'Got a job / no longer job hunting');
    assert.equal(valid.data.details, 'Landed a role last week, thanks!');
  }
});

test('profileUpdateSchema, normalizeSafeAvatarUrl, and sanitizeOptionalProfileLink validate profile payloads safely', () => {
  assert.equal(profileUpdateSchema.safeParse({ name: 'A' }).success, false);
  const parsed = profileUpdateSchema.safeParse({
    name: 'Aarav Verma',
    headline: 'Backend Engineer',
    location: 'Bengaluru, India',
    phone: '+91 9876543210',
  });
  assert.equal(parsed.success, true);

  assert.equal(
    normalizeSafeAvatarUrl('data:image/png;base64,iVBORw0KGgo='),
    'data:image/png;base64,iVBORw0KGgo=',
  );
  assert.equal(normalizeSafeAvatarUrl('data:image/svg+xml;base64,PHN2Zz4='), undefined);
  assert.equal(normalizeSafeAvatarUrl('javascript:alert(1)'), undefined);

  assert.equal(
    sanitizeOptionalProfileLink('linkedin.com/in/aarav', 'LinkedIn URL'),
    'https://linkedin.com/in/aarav',
  );
  assert.throws(() => sanitizeOptionalProfileLink('javascript:alert(1)', 'Website URL'));
});
