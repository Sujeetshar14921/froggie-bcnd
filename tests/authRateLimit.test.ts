import assert from 'node:assert/strict';
import test from 'node:test';
import {
  InMemoryAuthRateLimitStore,
  LoginRateLimitService,
} from '../src/services/authRateLimitService.js';

const THREE_HOURS_MS = 3 * 60 * 60 * 1000;

test('allows 7 failed attempts and locks out on 8th (>7) for 3 hours', async () => {
  let now = 1_700_000_000_000;
  const store = new InMemoryAuthRateLimitStore();
  const limiter = new LoginRateLimitService({
    store,
    maxAttempts: 7,
    lockoutMs: THREE_HOURS_MS,
    nowFn: () => now,
  });

  const email = 'user@example.com';
  const ip = '203.0.113.10';

  for (let attempt = 1; attempt <= 7; attempt += 1) {
    const pre = await limiter.guardAttempt(email, ip);
    assert.equal(pre.isBlocked, false, `Attempt ${attempt} should not be pre-blocked`);
    const afterFail = await limiter.recordFailure(email, ip);
    assert.equal(afterFail.failedAttempts, attempt);
    assert.equal(afterFail.isBlocked, false, `Failure ${attempt} should not lock yet`);
    assert.equal(afterFail.remainingAttempts, 7 - attempt);
  }

  // 8th attempt (>7) must block immediately for 3 hours
  const eighthGuard = await limiter.guardAttempt(email, ip);
  assert.equal(eighthGuard.isBlocked, true);
  assert.equal(eighthGuard.remainingAttempts, 0);
  assert.equal(eighthGuard.retryAfterSeconds, 10800);
  assert.equal(eighthGuard.remainingMs, THREE_HOURS_MS);

  // Even 2 hours 59 minutes later, still blocked
  now += THREE_HOURS_MS - 1000;
  const stillBlocked = await limiter.guardAttempt(email, ip);
  assert.equal(stillBlocked.isBlocked, true);
  assert.equal(stillBlocked.retryAfterSeconds, 1);

  // After full 3 hours, lockout expires automatically
  now += 1000;
  const unblocked = await limiter.guardAttempt(email, ip);
  assert.equal(unblocked.isBlocked, false);
  assert.equal(unblocked.failedAttempts, 0);
  assert.equal(unblocked.remainingAttempts, 7);
});

test('blocks credential stuffing across different emails from same IP', async () => {
  const now = 1_700_000_000_000;
  const store = new InMemoryAuthRateLimitStore();
  const limiter = new LoginRateLimitService({
    store,
    maxAttempts: 7,
    lockoutMs: THREE_HOURS_MS,
    nowFn: () => now,
  });

  const attackerIp = '198.51.100.42';
  for (let i = 1; i <= 7; i += 1) {
    await limiter.recordFailure(`victim${i}@example.com`, attackerIp);
  }

  const nextEmailCheck = await limiter.guardAttempt('victim8@example.com', attackerIp);
  assert.equal(nextEmailCheck.isBlocked, true);
  assert.equal(nextEmailCheck.retryAfterSeconds, 10800);
});

test('blocks distributed IP brute-force against same target email', async () => {
  const now = 1_700_000_000_000;
  const store = new InMemoryAuthRateLimitStore();
  const limiter = new LoginRateLimitService({
    store,
    maxAttempts: 7,
    lockoutMs: THREE_HOURS_MS,
    nowFn: () => now,
  });

  const targetEmail = 'target@example.com';
  for (let i = 1; i <= 7; i += 1) {
    await limiter.recordFailure(targetEmail, `192.0.2.${i}`);
  }

  const nextIpCheck = await limiter.guardAttempt(targetEmail, '192.0.2.250');
  assert.equal(nextIpCheck.isBlocked, true);
});

test('clearOnSuccess resets failed attempt counter', async () => {
  const now = 1_700_000_000_000;
  const store = new InMemoryAuthRateLimitStore();
  const limiter = new LoginRateLimitService({
    store,
    maxAttempts: 7,
    lockoutMs: THREE_HOURS_MS,
    nowFn: () => now,
  });

  await limiter.recordFailure('dev@example.com', '203.0.113.5');
  await limiter.recordFailure('dev@example.com', '203.0.113.5');
  await limiter.clearOnSuccess('dev@example.com', '203.0.113.5');

  const status = await limiter.getStatus('dev@example.com', '203.0.113.5');
  assert.equal(status.failedAttempts, 0);
  assert.equal(status.remainingAttempts, 7);
  assert.equal(status.isBlocked, false);
});
