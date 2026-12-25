import type { NextFunction, Request, Response } from 'express';
import { getClientIp } from '../services/authRateLimitService.js';

interface WindowEntry {
  timestamps: number[];
}

export function createSlidingWindowLimiter(options: {
  name: string;
  windowMs: number;
  maxRequests: number;
  keyBy?: 'ip' | 'user-or-ip';
  message?: string;
}) {
  const buckets = new Map<string, WindowEntry>();

  return (req: Request, res: Response, next: NextFunction): void => {
    const now = Date.now();
    const key =
      options.keyBy === 'user-or-ip' && req.auth?.user.id
        ? `user:${req.auth.user.id}`
        : `ip:${getClientIp(req)}`;

    const existing = buckets.get(key) ?? { timestamps: [] };
    const cutoff = now - options.windowMs;
    const recent = existing.timestamps.filter((t) => t > cutoff);

    if (recent.length >= options.maxRequests) {
      const oldestInWindow = recent[0] ?? now;
      const retryAfterSec = Math.max(1, Math.ceil((oldestInWindow + options.windowMs - now) / 1000));
      res.setHeader('Retry-After', String(retryAfterSec));
      res.setHeader('X-RateLimit-Limit', String(options.maxRequests));
      res.setHeader('X-RateLimit-Remaining', '0');
      res.status(429).json({
        error: 'RATE_LIMIT_EXCEEDED',
        message:
          options.message ??
          `Too many ${options.name} requests. Please wait ${retryAfterSec}s before trying again.`,
        retryAfterSeconds: retryAfterSec,
      });
      return;
    }

    recent.push(now);
    buckets.set(key, { timestamps: recent });
    if (buckets.size > 5000) {
      for (const [k, v] of buckets.entries()) {
        if (v.timestamps.length === 0 || v.timestamps[v.timestamps.length - 1] <= cutoff) {
          buckets.delete(k);
        }
      }
    }

    res.setHeader('X-RateLimit-Limit', String(options.maxRequests));
    res.setHeader('X-RateLimit-Remaining', String(Math.max(0, options.maxRequests - recent.length)));
    next();
  };
}

export const authEndpointLimiter = createSlidingWindowLimiter({
  name: 'authentication',
  windowMs: 60 * 1000,
  maxRequests: 25,
  keyBy: 'ip',
  message: 'Too many authentication requests from your network. Wait a minute and try again.',
});

export const uploadEndpointLimiter = createSlidingWindowLimiter({
  name: 'upload',
  windowMs: 60 * 1000,
  maxRequests: 20,
  keyBy: 'user-or-ip',
});
