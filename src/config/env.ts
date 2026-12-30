import 'dotenv/config';
import { z } from 'zod';

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().min(1).max(65535).default(4000),
  TRUST_PROXY: z
    .string()
    .optional()
    .transform((v) => v === 'true' || v === '1'),
  APP_PUBLIC_URL: z.string().trim().default('http://localhost:5173'),
  APP_ALLOWED_ORIGINS: z
    .string()
    .default('http://localhost:5173,https://froggie.site,https://www.froggie.site'),
  ADMIN_ALLOWED_ORIGINS: z
    .string()
    .default('http://localhost:5174,https://admin.froggie.site'),
  SUPABASE_URL: z.string().trim().optional().default(''),
  SUPABASE_ANON_KEY: z.string().trim().optional().default(''),
  SUPABASE_SERVICE_ROLE_KEY: z.string().trim().optional().default(''),
  GROQ_API_KEY: z.string().trim().optional().default(''),
  GROQ_DEFAULT_MODEL: z
    .string()
    .trim()
    .min(1)
    .default('qwen/qwen3.8-27b'),
  GROQ_WHISPER_MODEL: z.string().trim().min(1).default('whisper-large-v3-turbo'),
  GEMINI_API_KEY: z.string().trim().optional().default(''),
  OPENAI_API_KEY: z.string().trim().optional().default(''),
  EMBEDDING_PROVIDER: z.enum(['auto', 'gemini', 'openai', 'none']).default('auto'),
  EMBEDDING_MODEL: z.string().trim().optional().default(''),
  TURNSTILE_SITE_KEY: z.string().trim().optional().default(''),
  TURNSTILE_SECRET_KEY: z.string().trim().optional().default(''),
  AUTH_MAX_FAILED_ATTEMPTS: z.coerce.number().int().min(3).max(20).default(7),
  AUTH_LOCKOUT_HOURS: z.coerce.number().min(0.25).max(48).default(3),
  LATEX_BIN: z.string().trim().optional().default(''),
  MAX_UPLOAD_MB: z.coerce.number().int().min(1).max(20).default(5),
  GMAIL_SMTP_USER: z.string().trim().optional().default(''),
  GMAIL_SMTP_APP_PASSWORD: z.string().trim().optional().default(''),
  SMTP_HOST: z.string().trim().optional().default(''),
  SMTP_PORT: z.coerce.number().int().min(1).max(65535).default(465),
  SMTP_USER: z.string().trim().optional().default(''),
  SMTP_PASS: z.string().trim().optional().default(''),
  SMTP_FROM: z.string().trim().optional().default(''),
});

const parsed = envSchema.safeParse(process.env);
if (!parsed.success) {
  console.error('Invalid backend environment variables:', parsed.error.flatten().fieldErrors);
  process.exit(1);
}

const raw = parsed.data;

function splitOrigins(csv: string): string[] {
  return csv
    .split(',')
    .map((o) => o.trim().replace(/\/+$/, ''))
    .filter(Boolean);
}

const appOrigins = splitOrigins(raw.APP_ALLOWED_ORIGINS);
const adminOrigins = splitOrigins(raw.ADMIN_ALLOWED_ORIGINS);

export const env = {
  ...raw,
  isProduction: raw.NODE_ENV === 'production',
  appOrigins,
  adminOrigins,
  allAllowedOrigins: Array.from(new Set([...appOrigins, ...adminOrigins])),
  appPublicUrl: raw.APP_PUBLIC_URL.replace(/\/+$/, ''),
  maxUploadBytes: raw.MAX_UPLOAD_MB * 1024 * 1024,
  authLockoutMs: Math.round(raw.AUTH_LOCKOUT_HOURS * 60 * 60 * 1000),
  isSupabaseConfigured: Boolean(
    raw.SUPABASE_URL &&
      !raw.SUPABASE_URL.includes('your-project') &&
      raw.SUPABASE_ANON_KEY &&
      !raw.SUPABASE_ANON_KEY.includes('your_public_anon') &&
      raw.SUPABASE_SERVICE_ROLE_KEY &&
      !raw.SUPABASE_SERVICE_ROLE_KEY.includes('your_service_role'),
  ),
  isGroqConfigured: Boolean(
    raw.GROQ_API_KEY && !raw.GROQ_API_KEY.includes('your_groq_api_key'),
  ),
  isGeminiEmbeddingConfigured: Boolean(
    raw.GEMINI_API_KEY && !raw.GEMINI_API_KEY.includes('your_gemini'),
  ),
  isOpenAiEmbeddingConfigured: Boolean(
    raw.OPENAI_API_KEY && !raw.OPENAI_API_KEY.includes('your_openai'),
  ),
  isEmbeddingApiConfigured: Boolean(
    raw.EMBEDDING_PROVIDER !== 'none' &&
      ((raw.GEMINI_API_KEY && !raw.GEMINI_API_KEY.includes('your_gemini')) ||
        (raw.OPENAI_API_KEY && !raw.OPENAI_API_KEY.includes('your_openai'))),
  ),
  isTurnstileEnabled: Boolean(raw.TURNSTILE_SECRET_KEY),
  smtp: {
    host: raw.SMTP_HOST || (raw.GMAIL_SMTP_USER ? 'smtp.gmail.com' : ''),
    port: raw.SMTP_HOST ? raw.SMTP_PORT : 465,
    user: raw.SMTP_USER || raw.GMAIL_SMTP_USER,
    pass: (raw.SMTP_PASS || raw.GMAIL_SMTP_APP_PASSWORD).replace(/\s+/g, ''),
    from: raw.SMTP_FROM || raw.SMTP_USER || raw.GMAIL_SMTP_USER,
  },
  isGmailSmtpConfigured: Boolean(
    (raw.SMTP_USER || raw.GMAIL_SMTP_USER) &&
      (raw.SMTP_PASS || raw.GMAIL_SMTP_APP_PASSWORD),
  ),
} as const;
