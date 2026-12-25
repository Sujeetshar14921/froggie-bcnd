import { createApp } from './app.js';
import { env } from './config/env.js';

const app = createApp();

app.listen(env.PORT, () => {
  console.log(
    `[froggie-backend] Listening on http://localhost:${env.PORT} (supabase=${env.isSupabaseConfigured}, groq=${env.isGroqConfigured})`,
  );
});
