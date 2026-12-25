import type { Request } from 'express';
import { env } from '../config/env.js';
import { getSupabaseAdmin } from '../lib/supabase.js';

export interface LoginRateLimitBucket {
  failedAttempts: number;
  firstFailedAt: number;
  lockedUntil: number;
}

export interface LoginRateLimitStatus {
  isBlocked: boolean;
  failedAttempts: number;
  remainingAttempts: number;
  lockedUntil: string | null;
  remainingMs: number;
  retryAfterSeconds: number;
  requiresTurnstile: boolean;
  turnstileSiteKey?: string;
}

export interface RateLimitStoreAdapter {
  checkBucket(bucketKey: string, nowMs: number, maxAttempts: number, lockoutMs: number): Promise<LoginRateLimitBucket>;
  recordFailure(
    bucketKey: string,
    email: string | null,
    ip: string | null,
    nowMs: number,
    maxAttempts: number,
    lockoutMs: number,
  ): Promise<LoginRateLimitBucket>;
  clearBucket(bucketKey: string): Promise<void>;
}

const TURNSTILE_THRESHOLD = 4;

export function getClientIp(req: Request): string {
  const raw = req.ip || req.socket.remoteAddress || 'unknown';
  return raw.replace(/^::ffff:/, '').trim() || 'unknown';
}

export function formatLockoutDuration(remainingMs: number): string {
  const totalSec = Math.max(1, Math.ceil(remainingMs / 1000));
  const hrs = Math.floor(totalSec / 3600);
  const mins = Math.floor((totalSec % 3600) / 60);
  const secs = totalSec % 60;
  const pad = (n: number) => String(n).padStart(2, '0');
  return hrs > 0 ? `${hrs}h ${pad(mins)}m ${pad(secs)}s` : `${mins}m ${pad(secs)}s`;
}

function sanitizeBucket(
  bucket: LoginRateLimitBucket | null | undefined,
  nowMs: number,
  lockoutMs: number,
): LoginRateLimitBucket {
  if (!bucket) return { failedAttempts: 0, firstFailedAt: 0, lockedUntil: 0 };
  if (bucket.lockedUntil > 0 && nowMs >= bucket.lockedUntil) {
    return { failedAttempts: 0, firstFailedAt: 0, lockedUntil: 0 };
  }
  if (
    bucket.lockedUntil === 0 &&
    bucket.firstFailedAt > 0 &&
    nowMs - bucket.firstFailedAt >= lockoutMs
  ) {
    return { failedAttempts: 0, firstFailedAt: 0, lockedUntil: 0 };
  }
  return bucket;
}

function pickStricterBucket(
  buckets: LoginRateLimitBucket[],
  nowMs: number,
): LoginRateLimitBucket {
  let winner: LoginRateLimitBucket = { failedAttempts: 0, firstFailedAt: 0, lockedUntil: 0 };
  for (const b of buckets) {
    const bBlocked = b.lockedUntil > nowMs;
    const wBlocked = winner.lockedUntil > nowMs;
    if (bBlocked && !wBlocked) {
      winner = b;
      continue;
    }
    if (bBlocked && wBlocked) {
      if (b.lockedUntil > winner.lockedUntil) winner = b;
      continue;
    }
    if (!wBlocked && b.failedAttempts > winner.failedAttempts) {
      winner = b;
    }
  }
  return winner;
}

function toStatus(
  bucket: LoginRateLimitBucket,
  nowMs: number,
  maxAttempts: number,
): LoginRateLimitStatus {
  const remainingMs = bucket.lockedUntil > nowMs ? bucket.lockedUntil - nowMs : 0;
  const isBlocked = remainingMs > 0;
  const retryAfterSeconds = isBlocked ? Math.max(1, Math.ceil(remainingMs / 1000)) : 0;
  const requiresTurnstile = env.isTurnstileEnabled && bucket.failedAttempts >= TURNSTILE_THRESHOLD;
  return {
    isBlocked,
    failedAttempts: bucket.failedAttempts,
    remainingAttempts: isBlocked ? 0 : Math.max(0, maxAttempts - bucket.failedAttempts),
    lockedUntil: isBlocked ? new Date(bucket.lockedUntil).toISOString() : null,
    remainingMs,
    retryAfterSeconds,
    requiresTurnstile,
    ...(env.isTurnstileEnabled && env.TURNSTILE_SITE_KEY
      ? { turnstileSiteKey: env.TURNSTILE_SITE_KEY }
      : {}),
  };
}

export class InMemoryAuthRateLimitStore implements RateLimitStoreAdapter {
  private readonly map = new Map<string, LoginRateLimitBucket>();

  async checkBucket(
    bucketKey: string,
    nowMs: number,
    _maxAttempts: number,
    lockoutMs: number,
  ): Promise<LoginRateLimitBucket> {
    const clean = sanitizeBucket(this.map.get(bucketKey), nowMs, lockoutMs);
    if (clean.failedAttempts === 0 && clean.lockedUntil === 0) {
      this.map.delete(bucketKey);
    } else {
      this.map.set(bucketKey, clean);
    }
    return clean;
  }

  async recordFailure(
    bucketKey: string,
    _email: string | null,
    _ip: string | null,
    nowMs: number,
    maxAttempts: number,
    lockoutMs: number,
  ): Promise<LoginRateLimitBucket> {
    const prev = sanitizeBucket(this.map.get(bucketKey), nowMs, lockoutMs);
    if (prev.lockedUntil > nowMs) {
      return prev;
    }
    const nextAttempts = prev.failedAttempts + 1;
    const lockedUntil = nextAttempts > maxAttempts ? nowMs + lockoutMs : 0;
    const next: LoginRateLimitBucket = {
      failedAttempts: nextAttempts,
      firstFailedAt: prev.firstFailedAt || nowMs,
      lockedUntil,
    };
    this.map.set(bucketKey, next);
    return next;
  }

  async clearBucket(bucketKey: string): Promise<void> {
    this.map.delete(bucketKey);
  }

  clearAll(): void {
    this.map.clear();
  }
}

class SupabaseAuthRateLimitStore implements RateLimitStoreAdapter {
  private rpcSupported = true;

  async checkBucket(
    bucketKey: string,
    nowMs: number,
    maxAttempts: number,
    lockoutMs: number,
  ): Promise<LoginRateLimitBucket> {
    const supabase = getSupabaseAdmin();

    if (this.rpcSupported) {
      const { data, error } = await supabase.rpc('froggie_check_auth_rate_limit', {
        p_bucket_key: bucketKey,
        p_max_attempts: maxAttempts,
        p_lockout_ms: lockoutMs,
      });

      if (!error && Array.isArray(data) && data[0]) {
        const row = data[0] as {
          failed_attempts: number;
          locked_until: string | null;
          remaining_ms: number;
        };
        return {
          failedAttempts: row.failed_attempts ?? 0,
          firstFailedAt: row.failed_attempts > 0 ? nowMs : 0,
          lockedUntil: row.locked_until ? new Date(row.locked_until).getTime() : 0,
        };
      }

      if (error && (error.code === '42883' || error.code === 'PGRST202')) {
        this.rpcSupported = false;
      }
    }

    const { data: row } = await supabase
      .from('auth_rate_limits')
      .select('failed_attempts, first_failed_at, locked_until')
      .eq('bucket_key', bucketKey)
      .maybeSingle();

    if (!row) return { failedAttempts: 0, firstFailedAt: 0, lockedUntil: 0 };

    const parsed: LoginRateLimitBucket = {
      failedAttempts: Number(row.failed_attempts ?? 0),
      firstFailedAt: row.first_failed_at ? new Date(String(row.first_failed_at)).getTime() : 0,
      lockedUntil: row.locked_until ? new Date(String(row.locked_until)).getTime() : 0,
    };

    const clean = sanitizeBucket(parsed, nowMs, lockoutMs);
    if (clean.failedAttempts === 0 && clean.lockedUntil === 0) {
      await supabase.from('auth_rate_limits').delete().eq('bucket_key', bucketKey);
    }
    return clean;
  }

  async recordFailure(
    bucketKey: string,
    email: string | null,
    ip: string | null,
    nowMs: number,
    maxAttempts: number,
    lockoutMs: number,
  ): Promise<LoginRateLimitBucket> {
    const supabase = getSupabaseAdmin();

    if (this.rpcSupported) {
      const { data, error } = await supabase.rpc('froggie_record_failed_auth', {
        p_bucket_key: bucketKey,
        p_email: email,
        p_ip: ip,
        p_max_attempts: maxAttempts,
        p_lockout_ms: lockoutMs,
      });

      if (!error && Array.isArray(data) && data[0]) {
        const row = data[0] as {
          failed_attempts: number;
          locked_until: string | null;
        };
        return {
          failedAttempts: row.failed_attempts ?? 0,
          firstFailedAt: nowMs,
          lockedUntil: row.locked_until ? new Date(row.locked_until).getTime() : 0,
        };
      }

      if (error && (error.code === '42883' || error.code === 'PGRST202')) {
        this.rpcSupported = false;
      }
    }

    const prev = await this.checkBucket(bucketKey, nowMs, maxAttempts, lockoutMs);
    if (prev.lockedUntil > nowMs) return prev;

    const nextAttempts = prev.failedAttempts + 1;
    const lockedUntil = nextAttempts > maxAttempts ? nowMs + lockoutMs : 0;
    const firstFailedAt = prev.firstFailedAt || nowMs;

    await supabase.from('auth_rate_limits').upsert(
      {
        bucket_key: bucketKey,
        email,
        ip_address: ip,
        failed_attempts: nextAttempts,
        first_failed_at: new Date(firstFailedAt).toISOString(),
        locked_until: lockedUntil > 0 ? new Date(lockedUntil).toISOString() : null,
        updated_at: new Date(nowMs).toISOString(),
      },
      { onConflict: 'bucket_key' },
    );

    return {
      failedAttempts: nextAttempts,
      firstFailedAt,
      lockedUntil,
    };
  }

  async clearBucket(bucketKey: string): Promise<void> {
    const supabase = getSupabaseAdmin();
    await supabase.from('auth_rate_limits').delete().eq('bucket_key', bucketKey);
  }
}

const memoryFallbackStore = new InMemoryAuthRateLimitStore();
const supabaseStore = new SupabaseAuthRateLimitStore();

export class LoginRateLimitService {
  private readonly store: RateLimitStoreAdapter;
  private readonly maxAttempts: number;
  private readonly lockoutMs: number;
  private readonly nowFn: () => number;

  constructor(options?: {
    store?: RateLimitStoreAdapter;
    maxAttempts?: number;
    lockoutMs?: number;
    nowFn?: () => number;
  }) {
    this.maxAttempts = options?.maxAttempts ?? env.AUTH_MAX_FAILED_ATTEMPTS;
    this.lockoutMs = options?.lockoutMs ?? env.authLockoutMs;
    this.nowFn = options?.nowFn ?? (() => Date.now());
    if (options?.store) {
      this.store = options.store;
    } else if (env.isSupabaseConfigured && env.NODE_ENV !== 'test') {
      this.store = supabaseStore;
    } else {
      this.store = memoryFallbackStore;
    }
  }

  private getBucketKeys(email: string, ip: string): {
    keys: string[];
    normalizedEmail: string | null;
    normalizedIp: string | null;
  } {
    const normalizedEmail = email.trim().toLowerCase() || null;
    const normalizedIp = ip.trim() || null;
    const keys: string[] = [];
    if (normalizedEmail) keys.push(`email:${normalizedEmail}`);
    if (normalizedIp && normalizedIp !== 'unknown') keys.push(`ip:${normalizedIp}`);
    if (normalizedEmail && normalizedIp && normalizedIp !== 'unknown') {
      keys.push(`pair:${normalizedEmail}:${normalizedIp}`);
    }
    if (keys.length === 0) keys.push('client:anonymous');
    return { keys, normalizedEmail, normalizedIp };
  }

  async getStatus(email: string, ip: string): Promise<LoginRateLimitStatus> {
    const nowMs = this.nowFn();
    const { keys } = this.getBucketKeys(email, ip);
    const buckets = await Promise.all(
      keys.map((k) => this.store.checkBucket(k, nowMs, this.maxAttempts, this.lockoutMs)),
    );
    return toStatus(pickStricterBucket(buckets, nowMs), nowMs, this.maxAttempts);
  }

  async guardAttempt(email: string, ip: string): Promise<LoginRateLimitStatus> {
    const nowMs = this.nowFn();
    const { keys, normalizedEmail, normalizedIp } = this.getBucketKeys(email, ip);
    const buckets = await Promise.all(
      keys.map((k) => this.store.checkBucket(k, nowMs, this.maxAttempts, this.lockoutMs)),
    );
    const strictest = pickStricterBucket(buckets, nowMs);

    if (strictest.lockedUntil > nowMs) {
      return toStatus(strictest, nowMs, this.maxAttempts);
    }

    // Trigger immediate 3-hour lockout once >7 attempts are exceeded (>=7 prior failures + new attempt)
    if (strictest.failedAttempts >= this.maxAttempts) {
      const updatedBuckets = await Promise.all(
        keys.map((k) =>
          this.store.recordFailure(
            k,
            normalizedEmail,
            normalizedIp,
            nowMs,
            this.maxAttempts,
            this.lockoutMs,
          ),
        ),
      );
      return toStatus(pickStricterBucket(updatedBuckets, nowMs), nowMs, this.maxAttempts);
    }

    return toStatus(strictest, nowMs, this.maxAttempts);
  }

  async recordFailure(email: string, ip: string): Promise<LoginRateLimitStatus> {
    const nowMs = this.nowFn();
    const { keys, normalizedEmail, normalizedIp } = this.getBucketKeys(email, ip);
    const updatedBuckets = await Promise.all(
      keys.map((k) =>
        this.store.recordFailure(
          k,
          normalizedEmail,
          normalizedIp,
          nowMs,
          this.maxAttempts,
          this.lockoutMs,
        ),
      ),
    );
    return toStatus(pickStricterBucket(updatedBuckets, nowMs), nowMs, this.maxAttempts);
  }

  async clearOnSuccess(email: string, ip: string): Promise<void> {
    const { keys } = this.getBucketKeys(email, ip);
    // Clear email + email:ip pair cleanly on valid login; also reset IP bucket on genuine auth
    await Promise.all(keys.map((k) => this.store.clearBucket(k)));
  }
}

export const defaultLoginRateLimiter = new LoginRateLimitService();

export async function verifyTurnstileToken(token: string, remoteIp: string): Promise<boolean> {
  if (!env.isTurnstileEnabled) return true;
  if (!token.trim()) return false;
  try {
    const form = new URLSearchParams({
      secret: env.TURNSTILE_SECRET_KEY,
      response: token.trim(),
      remoteip: remoteIp,
    });
    const res = await fetch('https://challenges.cloudflare.com/turnstile/v0/siteverify', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: form.toString(),
    });
    if (!res.ok) return false;
    const body = (await res.json()) as { success?: boolean };
    return Boolean(body.success);
  } catch {
    return false;
  }
}

export async function writeAuthAuditLog(params: {
  userId?: string | null;
  email?: string | null;
  ipAddress: string;
  userAgent: string;
  eventType: string;
  detail: string;
}): Promise<void> {
  if (!env.isSupabaseConfigured || env.NODE_ENV === 'test') return;
  try {
    const supabase = getSupabaseAdmin();
    await supabase.from('auth_audit_logs').insert({
      user_id: params.userId ?? null,
      email: params.email?.trim().toLowerCase() || null,
      ip_address: params.ipAddress,
      user_agent: params.userAgent.slice(0, 300),
      event_type: params.eventType,
      detail: params.detail.slice(0, 500),
    });
  } catch {
    // Non-fatal audit insert
  }
}
