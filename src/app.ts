import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import { env } from './config/env.js';
import { errorHandler, notFoundHandler } from './middleware/errorHandler.js';
import { adminRouter } from './routes/admin.routes.js';
import { aiRouter } from './routes/ai.routes.js';
import { analyticsRouter } from './routes/analytics.routes.js';
import { atsRouter } from './routes/ats.routes.js';
import { authRouter } from './routes/auth.routes.js';
import { jobsRouter } from './routes/jobs.routes.js';
import { latexRouter } from './routes/latex.routes.js';
import { resumesRouter } from './routes/resumes.routes.js';
import { templatesRouter } from './routes/templates.routes.js';

export function createApp() {
  const app = express();

  app.set('trust proxy', env.TRUST_PROXY ? 1 : false);
  app.use(
    helmet({
      crossOriginResourcePolicy: { policy: 'cross-origin' },
    }),
  );

  app.use(
    cors({
      origin(origin, callback) {
        if (!origin) {
          callback(null, true);
          return;
        }
        const normalized = origin.replace(/\/+$/, '');
        if (
          env.allAllowedOrigins.includes(normalized) ||
          /^https:\/\/froggie[a-z0-9-]*\.vercel\.app$/i.test(normalized) ||
          !env.isProduction
        ) {
          callback(null, true);
          return;
        }
        callback(new Error(`Origin ${origin} not allowed by CORS`));
      },
      credentials: true,
    }),
  );

  app.use(express.json({ limit: '8mb' }));

  app.get('/health', (_req, res) => {
    res.json({
      status: 'ok',
      service: 'froggie-backend',
      supabaseConfigured: env.isSupabaseConfigured,
      groqConfigured: env.isGroqConfigured,
      turnstileEnabled: env.isTurnstileEnabled,
      timestamp: new Date().toISOString(),
    });
  });

  app.use('/api/auth', authRouter);
  app.use('/api/resumes', resumesRouter);
  app.use('/api/ats', atsRouter);
  app.use('/api/analytics', analyticsRouter);
  app.use('/api/jobs', jobsRouter);
  app.use('/api/latex', latexRouter);
  app.use('/templates', templatesRouter);
  app.use('/api/templates', templatesRouter);
  app.use('/admin', adminRouter);
  app.use('/ai', aiRouter);
  app.use('/api/ai', aiRouter);

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
