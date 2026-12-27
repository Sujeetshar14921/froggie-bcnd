import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import { env } from '../config/env.js';
import { AppError } from '../middleware/errorHandler.js';

let adminClient: SupabaseClient | null = null;

export function getSupabaseAdmin(): SupabaseClient {
  if (!env.isSupabaseConfigured) {
    throw new AppError(
      503,
      'SUPABASE_NOT_CONFIGURED',
      'Supabase is not configured on the backend. Set SUPABASE_URL, SUPABASE_ANON_KEY, and SUPABASE_SERVICE_ROLE_KEY in froggie-backend/.env.',
    );
  }
  if (!adminClient) {
    adminClient = createClient(env.SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY, {
      auth: {
        autoRefreshToken: false,
        persistSession: false,
      },
    });
  }
  return adminClient;
}

export function createSupabaseAnonClient(): SupabaseClient {
  if (!env.isSupabaseConfigured) {
    throw new AppError(
      503,
      'SUPABASE_NOT_CONFIGURED',
      'Supabase is not configured on the backend. Set SUPABASE_URL, SUPABASE_ANON_KEY, and SUPABASE_SERVICE_ROLE_KEY in froggie-backend/.env.',
    );
  }
  return createClient(env.SUPABASE_URL, env.SUPABASE_ANON_KEY, {
    auth: {
      flowType: 'implicit',
      autoRefreshToken: false,
      persistSession: false,
    },
  });
}

export function createSupabaseUserClient(accessToken: string): SupabaseClient {
  if (!env.isSupabaseConfigured) {
    throw new AppError(503, 'SUPABASE_NOT_CONFIGURED', 'Supabase is not configured.');
  }
  return createClient(env.SUPABASE_URL, env.SUPABASE_ANON_KEY, {
    global: {
      headers: {
        Authorization: `Bearer ${accessToken}`,
      },
    },
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });
}
