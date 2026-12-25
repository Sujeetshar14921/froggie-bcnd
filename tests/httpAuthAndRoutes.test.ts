import assert from 'node:assert/strict';
import type { AddressInfo } from 'node:net';
import test from 'node:test';

process.env.NODE_ENV = 'test';
process.env.SUPABASE_URL = '';
process.env.SUPABASE_ANON_KEY = '';
process.env.SUPABASE_SERVICE_ROLE_KEY = '';

const { createApp } = await import('../src/app.js');
const { defaultLoginRateLimiter } = await import('../src/services/authRateLimitService.js');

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

    // Public templates returns array when Supabase is unset in offline test mode
    const tplRes = await fetch(`${baseUrl}/templates`);
    assert.equal(tplRes.status, 200);
    assert.deepEqual(await tplRes.json(), []);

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
  });
});
