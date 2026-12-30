# Froggie AI Smart Studio — Backend

**Froggie Backend** (`froggie-backend`) is an Express + TypeScript ESM API server powering the Froggie AI Smart Studio workspace. It combines authenticated Supabase/PostgreSQL persistence, sandboxed real LaTeX compilation via Tectonic, multi-format resume parsing and weighted ATS scoring, an interactive Copilot & Voice engine built on Groq LPU (`whisper-large-v3-turbo` + multi-model tool calling), Hybrid RAG (`pgvector` + PostgreSQL Full-Text Search with RRF scoring), and automated progressive security defenses.

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Tech Stack & Libraries](#tech-stack--libraries)
3. [Node.js Built-Ins & Zero-Bloat Implementations](#nodejs-built-ins--zero-bloat-implementations)
4. [Directory Structure](#directory-structure)
5. [Core Features & How They Work](#core-features--how-they-work)
6. [AI, Voice & Hybrid RAG System](#ai-voice--hybrid-rag-system)
7. [REST & SSE API Reference](#rest--sse-api-reference)
8. [Database Schema & Migrations (Supabase / PostgreSQL)](#database-schema--migrations-supabase--postgresql)
9. [Security, Rate Limiting & Validation](#security-rate-limiting--validation)
10. [Testing Suite (`node:test`)](#testing-suite-nodetest)
11. [Docker, Tectonic Cache & Deployment](#docker-tectonic-cache--deployment)
12. [Environment Variables & NPM Scripts](#environment-variables--npm-scripts)
13. [Resume Highlights & Engineering Bullet Points](#resume-highlights--engineering-bullet-points)

---

## Architecture Overview

```text
Client (React SPA / Admin)
        │
        ▼  HTTPS / CORS / Helmet / JSON (8 MB) / Bearer JWT
┌──────────────────────────────────────────────────────────────────────┐
│                        Express 4 App (src/app.ts)                     │
├──────────────────┬──────────────────┬───────────────────┬────────────┤
│ Auth & Security  │ Document & ATS   │ Trackers & Growth │ AI & Voice │
│ /api/auth        │ /api/resumes     │ /api/jobs         │ /ai/*      │
│ Turnstile + RPC  │ /api/latex       │ /api/analytics    │ /api/ai/*  │
│ Lockout & Audit  │ /api/ats         │ Streaks & Rounds  │ SSE + STT  │
│ SMTP MIME Mailer │ /templates,/admin│ Growth Snapshots  │ Hybrid RAG │
└────────┬─────────┴────────┬─────────┴─────────┬─────────┴─────┬──────┘
         │                  │                   │               │
         ▼                  ▼                   ▼               ▼
   Supabase Auth      Tectonic 0.17.0      PostgreSQL      Groq LPU API
  + PostgreSQL RLS   (--untrusted TeX)   (pgvector + FTS) (Chat + Whisper)
```

- **Module Format:** Strict TypeScript (`ES2022` target, `NodeNext` module resolution, `strict: true`, `noUnusedLocals`, `noUnusedParameters`, `noFallthroughCasesInSwitch`).
- **Startup Guard:** Validates all environment variables upfront with `zod` (`src/config/env.ts`) and exits fast if required schemas are invalid.
- **Error Handling Pipeline:** Centralized `AppError` hierarchy, `asyncHandler` wrapper across async routes, Zod validation flattening (`400`), Multer upload size/type mapping (`413` / `400`), `notFoundHandler` (`404`), and structured internal error handler (`500`).

---

## Tech Stack & Libraries

### Production Dependencies (`package.json`)

| Package | Version | Role in Backend |
| :--- | :--- | :--- |
| `express` | `^4.21.2` | HTTP router architecture, middleware composition, JSON body parsing (`8mb`), and Server-Sent Events (`text/event-stream`) |
| `@supabase/supabase-js` | `^2.49.1` | Admin service-role DB access, RLS-aware auth flows, OAuth code exchange, PostgreSQL RPC invocation, and Storage uploads |
| `groq-sdk` | `^0.14.0` | Groq LPU chat completions, tool-calling streams, model discovery, and `whisper-large-v3-turbo` audio transcription |
| `zod` | `^3.24.2` | Strict schema validation for startup env config, HTTP request bodies, URL/avatar sanitization, and preferences |
| `helmet` | `^8.0.0` | HTTP security headers with `crossOriginResourcePolicy: 'cross-origin'` for PDF/asset delivery |
| `cors` | `^2.8.5` | Environment-aware allowlist validating `APP_ALLOWED_ORIGINS` and `ADMIN_ALLOWED_ORIGINS` |
| `multer` | `^1.4.5-lts.2` | In-memory multipart handling for resume uploads (`5 MB`), `.zip` LaTeX imports, thumbnails, and Whisper audio (`10–20 MB`) |
| `pdf-parse` | `^1.1.1` | Text extraction and page-count detection from uploaded `.pdf` resumes (paired with `%PDF-` magic-byte verification) |
| `mammoth` | `^1.9.0` | Raw text extraction from uploaded `.docx` resumes (paired with PK ZIP magic-byte verification) |
| `dotenv` | `^16.4.7` | Environment loading (`froggie-backend/.env`) |

### Dev & Runtime Tooling

| Tool / Binary | Version / Config | Role |
| :--- | :--- | :--- |
| `typescript` | `^5.7.2` | Static type checking (`tsc --noEmit`) and production compilation to `dist/` |
| `tsx` | `^4.19.3` | Live development server (`tsx watch`) and TypeScript test execution (`tsx --test`) |
| `tectonic` | `0.17.0` (`Dockerfile` / `.bin/tectonic.exe`) | Sandbox-hardened Rust TeX/XeTeX engine compiling multi-file Overleaf-style `.tex`/`.cls` projects into PDFs |
| `@types/*` | `node ^22`, `express ^5`, `cors`, `multer`, `pdf-parse` | Complete TypeScript definitions across Express and Node 22 APIs |

---

## Node.js Built-Ins & Zero-Bloat Implementations

Instead of pulling heavy third-party packages with large supply-chain footprints, several core subsystems are engineered directly on Node.js 22 built-in modules:

1. **Zero-Dependency Overleaf `.zip` Project Parser (`node:zlib` — `src/utils/zipProjectParser.ts`):**
   - Scans the ZIP End of Central Directory (`PK\x05\x06`), validates central directory bounds, and inflates entries via `node:zlib`.
   - Enforces strict limits (`<= 120` files, `<= 4 MB` uncompressed total, `<= 450 KB` per image, `<= 1.5 MB` combined images), rejects path traversal (`..`, drive letters, null bytes), strips macOS/git noise (`__MACOSX`, `.git`, `node_modules`, `.aux/.log/.pdf`), unwraps single wrapper folders, detects entry `.tex` + `documentKind` (`resume`, `cover-letter`, `certificate`, etc.), and auto-binds `avatar.png`/`avatar.jpg` profile portraits while preserving non-avatar images as manual project assets.
2. **Zero-Dependency TLS / STARTTLS SMTP Client (`node:net` + `node:tls` — `src/services/authMailService.ts`):**
   - Connects directly to Gmail/SMTP over implicit TLS (`port 465`) or explicit `STARTTLS` upgrade (`port 587`), authenticates via Base64 `AUTH LOGIN`, and sends multipart (`text/plain` + `text/html`) MIME verification links and 6-digit password-reset OTP messages with proper RFC dot-stuffing.
3. **Subprocess LaTeX Isolation (`node:child_process` + `node:fs/promises` — `src/services/latexCompiler.ts`):**
   - Spawns `tectonic` (or `xelatex` / `pdflatex` / `lualatex` via `LATEX_BIN`) inside isolated per-request temporary OS directories with a `30s` timeout, `8 MB` buffer limit, and guaranteed cleanup in `finally`.
4. **Native Cryptographic Helpers (`node:crypto`):**
   - Generates unique IDs for resumes, jobs, interview rounds, Copilot sessions/messages, and deterministic hashes for ATS cache keys and RAG chunk deduplication.

---

## Directory Structure

```text
froggie-backend/
├── Dockerfile                        # Node 22 Slim + Tectonic 0.17.0 + pre-warmed TeX bundle cache
├── .env.example                      # Documented environment schema
├── package.json / tsconfig.json      # ESM TypeScript config
├── supabase/migrations/              # 9 incremental PostgreSQL / pgvector migrations (001..009)
├── src/
│   ├── app.ts                        # Express app factory, Helmet, CORS, health, route mounting
│   ├── server.ts                     # Boot entrypoint
│   ├── config/env.ts                 # Zod-validated runtime & feature-flag configuration
│   ├── data/defaultTemplates.ts      # 30 curated multi-file LaTeX templates (20 resume + 10 cover letter)
│   ├── lib/
│   │   ├── groq.ts                   # Groq client, model fallback discovery, streaming tool loop, Whisper STT
│   │   └── supabase.ts               # Anon, user-token, and service-role Supabase factories
│   ├── middleware/
│   │   ├── auth.ts                   # JWT validation, profile hydration, OAuth avatar extraction, RBAC guard
│   │   ├── errorHandler.ts           # AppError, asyncHandler, Zod & Multer uniform JSON error mappers
│   │   └── rateLimiter.ts            # Sliding-window memory limiters (auth IP & upload user/IP)
│   ├── routes/                       # Domain HTTP routers (auth, resumes, ats, analytics, jobs, latex, templates, admin, ai, copilot)
│   ├── services/                     # Business engines (atsEngine, latexCompiler, latexDocBuilder, jobRepo, resumeRepo, authRateLimitService, authMailService)
│   ├── utils/zipProjectParser.ts     # Custom ZIP binary central-directory & Inflate parser
│   ├── scripts/seedTemplates.ts      # Template SQL generator & Supabase upsert seeder
│   └── ai/                           # Pluggable AI abstraction layer
│       ├── index.ts                  # Unified aiService facade + custom provider registry
│       ├── types.ts                  # Shared Copilot, RAG, Whisper & AI contracts
│       ├── providers/                # GroqAiProvider adapter + extensible registry
│       ├── rag/                      # Document chunker, 768-d Gemini/OpenAI embedder, pgvector + FTS + lexical hybrid store
│       ├── copilot/                  # Copilot orchestrator, fast intent router, system prompts, session persistence & 22 tools
│       └── services/                 # Domain AI services (LaTeX single-error fixer, ATS optimizer/tailor/CL, multilingual interviewer)
└── tests/                            # 8 test files (33 passing tests via node:test + tsx)
```

---

## Core Features & How They Work

### 1. Real Sandboxed LaTeX Compilation & Build Diagnostics (`latexCompiler.ts`)
- **Multi-File & Overleaf Support:** Accepts either raw LaTeX source or up to `120` modular project files (`.tex`, `.cls`, `.sty`, `.bib`, and base64-encoded PNG/JPG/WebP assets). Every path passes `sanitizeProjectRelativePath` to block directory traversal and absolute paths.
- **Compiler Hardening:** Invokes Tectonic with `--untrusted` (blocking arbitrary shell escapes and external filesystem writes) and `--keep-logs`, retrying automatically with offline cache (`-C`) if transient container DNS/network errors occur while `TECTONIC_CACHE_DIR` is populated. Traditional engines (`xelatex`, `pdflatex`, `lualatex`) enforce `-no-shell-escape -interaction=nonstopmode -halt-on-error -file-line-error`.
- **Two-Stage Error Pinpointing:**
  1. Pre-compile scanner strips comments/verbatim blocks (`\verb`, `\iffalse`, `\begin{verbatim}`) and catches unmatched braces or missing `\end{document}` instantly.
  2. Multi-format log parser extracts `error: ./sections/exp.tex:12:` (Tectonic) and `./file.tex:12:` / `l.<num>` (TeX) failures to pinpoint exact modular files and lines.
- **Surgical Single-Error AI Repair (`latexAiService.ts`):** When fixing one diagnostic issue with Groq, `fixLatexWithAi` numbers lines in context and passes the model output through `enforceSingleHunkNearTarget`, guaranteeing **only the single broken hunk** near `targetLine` is modified while leaving unrelated lines/warnings untouched.

### 2. Multi-Format ATS Engine & AI Resume Tailoring (`atsEngine.ts`, `atsAiService.ts`)
- **Binary-Verified File Parsing (`POST /api/ats/parse-upload`):** Validates magic bytes (`%PDF-` for PDFs via `pdf-parse`, `PK\x03\x04` for DOCX via `mammoth`) and rejects null-byte binaries or scanned image-only PDFs (`<25` selectable chars), with optional private archival in the Supabase `user-uploads` bucket.
- **Weighted 5-Axis Scoring Rubric:**
  - **Skills & Keywords (35%):** Evaluates `must-have` (2x weight) vs. `nice-to-have` (1x weight) JD skills using synonym normalization (`KNOWN_KEYWORDS`), penalizing unproven skills listed in Skills without supporting bullet context (`unprovenPenalty`).
  - **Experience & Impact (25%):** Measures quantified bullet ratio (`%`, metrics, scale) and strong action verb ratio vs. weak phrasing (`worked on`, `helped with`, etc.).
  - **Projects & Proof (20%)**, **Education & Degree (10%)**, and **Formatting & Readability (10%)** (word count + estimated recruiter skim seconds).
- **Hash-Keyed Caching & AI Enrichment:** Computes deterministic hashes over resume text + accepted suggestions + JD (`ats_reports` table) to serve cached audits in milliseconds, while `enrichAtsAnalysisWithAi` gracefully degrades to deterministic rubric feedback if Groq is unconfigured or times out.
- **One-Click AI Rewrite, Tailoring & Cover Letters (`atsAiService.ts`):** Supports surgical ATS fixes (`mistake`, `suggestion`, `keyword`, `optimize-all`), non-destructive JD-tailored resume copy creation (rebuilding clean modular LaTeX via `latexDocBuilder.ts`), and tailored cover letters + recruiter referral messages.

### 3. Template Gallery & Binary Preview Caching (`templates.routes.ts`, `admin.routes.ts`, `defaultTemplates.ts`)
- **30 Seeded Multi-File Projects:** 20 diverse resume templates (`classic`, `minimal`, `academic-cv`, `crimson-engineering`, `navy-executive`, `ocean-photo-modern`, etc.) + 10 structured cover-letter templates (`cl-classic` through `cl-slate-photo`), including circular TikZ `\FroggieAvatar` portrait macros (`assets/avatar.png` / `assets/avatar.jpg`).
- **Live Server-Rendered PDF Previews:** `GET /templates/:id/preview.pdf` compiles the template's `.tex`/project bundle on first access using Tectonic and caches the binary PDF `Buffer` in memory keyed by template `updated_at` (`Cache-Control: public, max-age=3600`).
- **Role-Protected Admin CMS (`/admin`):** Allows admin-role users to create, update, publish/unpublish, and delete templates with Multer thumbnail uploads to Supabase Storage (`template-thumbnails`).

### 4. Job Application Pipeline, Round Scheduler & Growth Analytics (`jobs.routes.ts`, `analytics.routes.ts`, `jobRepo.ts`)
- **Full Pipeline & Per-Round Lifecycle:** Tracks applications across `applied`, `screening`, `assessment`, `interviewing`, `hr`, `offer`, `rejected`, and `withdrawn`, with nested interview rounds (`scheduled`, `cleared`, `pending_result`, `failed`, `cancelled`), auto-inferred job stages from round names (`inferStatusFromRoundName`), upcoming schedule radar sorting, and strict HTTP/HTTPS URL sanitization (`sanitizeHttpUrl`).
- **Daily Practice Streaks & Readiness Analytics (`GET /api/analytics/growth`):** Aggregates UTC daily activity (`daily_practice_logs`), computes active streak / longest streak / 365-day activity heatmap history, initial vs. current resume score progression, and mock interview score & integrity averages (`interview_sessions`).

### 5. Multilingual AI Mock Interviewer (`interviewAiService.ts`)
- Generates tailored question sets and evaluates candidate answers across **12 language modes** (`en-IN`, `en-US`, `hinglish`, `hi-IN`, `es-ES`, `fr-FR`, `de-DE`, `ta-IN`, `te-IN`, `bn-IN`, `mr-IN`, `ja-JP`) plus **10 accent regions** and selectable Male/Female voice persona guidance.
- Supports coaching/teach mode (`wantsTeachOrSkip`), conversational follow-ups, score/integrity persistence to `interview_sessions`, and automatic RAG indexing of completed interview transcripts and weak topics.

---

## AI, Voice & Hybrid RAG System

### Pluggable Multi-Model Provider Layer (`src/ai/`)
- Built around an extensible `AiCompletionProvider` interface (`aiService.registerProvider(...)`), currently backed by `GroqAiProvider`.
- **Automatic Deprecated Model Migration & Live Fallback (`src/lib/groq.ts`):** Automatically maps legacy model IDs (e.g., `llama-3.3-70b-versatile`) to active models (`qwen/qwen3.8-27b`, `openai/gpt-oss-20b`, `openai/gpt-oss-120b`), strips reasoning `<think>...</think>` tags and Markdown fences cleanly, retries next candidates on `404`/decommissioned/malformed JSON errors, dynamically queries `client.models.list()` when static candidates fail, and logs latency/token usage to `ai_usage_logs`.

### Whisper Voice Speech-to-Text (`POST /api/ai/transcribe`)
- Uses `GROQ_WHISPER_MODEL` (default `whisper-large-v3-turbo`, falling back to `whisper-large-v3`) on multipart WAV/WebM audio uploads (up to 20 MB).
- Supports automatic English/Hinglish/regional language detection (`language` omitted for `auto`/`hinglish`), domain vocabulary prompt biasing (`resume`, `cover letter`, `LaTeX`, `ATS`, `Naukri`, `LinkedIn`, `Razorpay`, etc.), segment-level `no_speech_prob >= 0.78` pruning, and short-clip silence hallucination filtering (`cleanWhisperTranscript`).

### Hybrid RAG Engine (`src/ai/rag/` + Migration `009`)
- **Two Scopes, Zero Cross-User Leakage:**
  - `rag_knowledge_chunks`: Platform guides (Froggie routes, LaTeX Studio error patterns, ATS rubric, interview tips) automatically checksum-synced in the background via `content_hash`.
  - `rag_user_chunks`: Strictly scoped by `user_id` across `resume`, `cover-letter`, `custom-doc`, `ats-report`, `job`, and `interview-session`, updated asynchronously via `scheduleBackgroundIndex` on every save/delete.
- **768-d Dense Embeddings + PostgreSQL GIN FTS + RRF Fusion:**
  - `embeddingProvider.ts` supports **Gemini** (`text-embedding-004` with `outputDimensionality: 768`), **OpenAI** (`text-embedding-3-small` with `dimensions: 768`), or zero-API-key **FTS + local lexical fallback** (`scoreLocalChunks`).
  - `public.match_rag_chunks(...)` combines HNSW cosine vector search (`<=>`) and English `tsvector` GIN full-text ranking (`ts_rank_cd`) using **Reciprocal Rank Fusion (RRF)**:
    $$\text{score} = \frac{1}{60 + \text{sem\_rank}} + \frac{1.2}{60 + \text{fts\_rank}} + 0.25 \cdot \max(\text{cosine\_sim}, 0)$$

### Froggie AI Copilot & Tool Calling (`src/ai/copilot/`)
- **Two-Stage Execution (`copilotService.ts`):**
  1. **Fast Intent Router (`<15ms`, `copilotIntentRouter.ts`):** Handles high-frequency English & Hinglish commands deterministically without waiting on LLM roundtrips (theme switches, LaTeX compile, open/create/rename/delete Studio files & folders, interview launch, page navigation), asynchronously logging history afterward.
  2. **Iterative LLM Agent Loop (up to 5 steps) + SSE Streaming (`POST /api/ai/copilot/stream`):** Injects top-5 Hybrid RAG citations and live UI awareness context (`currentRoute`, `activeDocumentId`, `activeFilePath`, `activeCompileError`, `aiLanguage`, `aiVoiceCountry`, `aiVoiceGender`), streams real-time SSE events (`session`, `status`, `tool`, `citation`, `delta`, `done`, `error`), and recovers inline `<tool_call>` payloads if an open-weight model emits JSON inline.
- **22 Copilot Tools Across 3 Tool Modules:**
  - **Workspace Read (`workspaceReadTools.ts`, 6 tools):** `search_workspace_rag`, `list_documents`, `get_document_detail`, `get_job_tracker_overview`, `get_ats_reports_history`, `get_growth_and_interview_stats`.
  - **Document & UI Automation (`documentActionTools.ts`, 12 tools):** `navigate_app`, `set_app_theme`, `update_resume_section`, `manage_studio_files` (`open_file`, `open_folder`, `create_file`, `create_folder`, `rename_file`, `rename_folder`, `delete_file`, `delete_folder`, `update_file_content`, `rename_title`), `compile_resume`, `control_app_feature` (cross-page command bus dispatcher for all 7 app scopes), `run_ats_check`, `generate_tailored_resume_copy`, `generate_cover_letter_for_job`, `fix_latex_error`, `start_ai_interview`, `delete_document`.
  - **Job Pipeline (`jobActionTools.ts`, 4 tools):** `create_job_application`, `schedule_job_round`, `update_job_or_round_status`, `delete_job_application`.
- **Confirmation-Gated Destructive Actions:** `delete_document` and `delete_job_application` **always** ignore LLM-supplied `confirmed: true` during agent turns and emit a `CopilotPendingConfirmation` card; actual deletion only executes after explicit user approval through `POST /api/ai/copilot/confirm`.

---

## REST & SSE API Reference

All routes except `GET /health`, `/api/auth` public endpoints (`login-status`, `login`, `signup`, `resend-confirmation`, `confirm-email`, `google/url`, `oauth/callback`, `refresh`, `forgot-password`, `reset-password`, optional-auth `feedback`), and `GET /ai/health` / `GET /ai/capabilities` require a valid Supabase Bearer JWT (`requireAuth`).

| Module | Base Path | Endpoints |
| :--- | :--- | :--- |
| **Health** | `/` | `GET /health` |
| **Auth & Profile** | `/api/auth` | `GET /login-status`, `POST /login`, `POST /signup`, `POST /resend-confirmation`, `POST /confirm-email`, `GET /google/url`, `POST /oauth/callback`, `POST /refresh`, `POST /forgot-password`, `POST /reset-password`, `POST /logout`, `GET /me`, `PATCH /preferences`, `PATCH /profile`, `DELETE /account`, `POST /feedback` |
| **Resumes & Studio Projects** | `/api/resumes` | `GET /`, `GET /:id`, `POST /import-zip` (multipart `.zip`), `POST /`, `PATCH /:id`, `POST /:id/duplicate`, `POST /:id/save-version`, `DELETE /:id` |
| **LaTeX Compiler** | `/api/latex` | `POST /compile` (`uploadEndpointLimiter` — compiles source or multi-file project array into PDF + diagnostic) |
| **ATS Analyzer** | `/api/ats` | `POST /parse-upload` (`.pdf`, `.docx`, `.tex`, `.txt`), `POST /analyze` (scored & cached JD audit) |
| **Job Tracker** | `/api/jobs` | `GET /`, `POST /`, `PATCH /:id`, `POST /:id/rounds`, `PATCH /:id/rounds/:roundId`, `DELETE /:id` |
| **Growth Analytics** | `/api/analytics` | `GET /growth`, `POST /practice`, `POST /sessions` |
| **Templates** | `/templates`, `/api/templates` | `GET /` (published catalog), `GET /:id/preview.pdf` (cached Tectonic PDF binary) |
| **Admin CMS** | `/admin` | `GET /templates`, `POST /templates`, `PATCH /templates/:id`, `DELETE /templates/:id` (`requireRole('admin')`) |
| **AI Workflows** | `/ai`, `/api/ai` | `GET /health`, `GET /capabilities`, `POST /fix-latex`, `POST /optimize-ats`, `POST /tailor-resume`, `POST /generate-cover-letter`, `POST /interviewer/questions`, `POST /interviewer/evaluate` |
| **Copilot, Voice & RAG** | `/ai`, `/api/ai` | `POST /copilot`, `POST /copilot/stream` (SSE), `POST /copilot/confirm`, `GET /copilot/sessions`, `GET /copilot/sessions/:sessionId/messages`, `POST /transcribe`, `POST /rag/search`, `POST /rag/reindex` |

---

## Database Schema & Migrations (Supabase / PostgreSQL)

All 9 incremental migrations live cleanly under `supabase/migrations/`:

| Migration | Purpose & Tables / Functions |
| :--- | :--- |
| `001_initial_schema.sql` | Enables `pgcrypto` + `vector`; creates `profiles` (+ `handle_new_auth_user` trigger), `resume_projects`, `templates`, `ats_reports`, `ai_usage_logs`, `interview_sessions`, `daily_practice_logs`, `auth_rate_limits`, `auth_audit_logs`; configures storage policies & strict RLS (`is_admin_user()`) |
| `002_auth_rate_limit_rpc.sql` | Atomic PostgreSQL functions `froggie_check_auth_rate_limit` & `froggie_record_failed_auth` for distributed rate limiting + RLS insert policy on `profiles` |
| `003_seed_20_templates.sql` | Seeds 20 multi-file resume templates (classic, sidebar, photo-banner, academic) + explicit PostgreSQL role grants |
| `004_seed_10_cover_letter_templates.sql` | Seeds 10 matching LaTeX cover-letter templates |
| `005_use_resume_tex_entry_file.sql` | Standardizes project entry file naming to `resume.tex` |
| `006_allow_custom_document_kinds.sql` | Expands schema support beyond default resume/cover-letter types (`custom-doc`, `certificate`) |
| `007_job_applications.sql` | Creates `job_applications` table with JSONB `rounds`, `next_round_at` index, and owner RLS |
| `008_account_deletion_feedback.sql` | Creates `account_deletion_feedback` audit table capturing exit reasons and anonymized feedback before user purge |
| `009_ai_rag_and_copilot.sql` | Creates `rag_knowledge_chunks` & `rag_user_chunks` (`vector(768)` HNSW cosine + `tsvector` GIN indexes), `copilot_sessions`, `copilot_messages`, and hybrid RRF RPC `public.match_rag_chunks(...)` |

---

## Security, Rate Limiting & Validation

1. **Progressive Brute-Force & Credential-Stuffing Lockout (`authRateLimitService.ts`):**
   - Evaluates **three simultaneous buckets** per login attempt: exact `(email + IP)`, target `email` across IPs (distributed brute-force defense), and `IP` across emails (credential-stuffing defense).
   - Locks out after `>7` failed attempts (`AUTH_MAX_FAILED_ATTEMPTS=7`) for `3 hours` (`AUTH_LOCKOUT_HOURS=3`), returning HTTP `429` with `Retry-After` headers; resets cleanly upon successful login.
   - Uses atomic PostgreSQL RPC functions (`002_auth_rate_limit_rpc.sql`) with transparent table/in-memory fallback.
2. **Adaptive Bot Mitigation (Cloudflare Turnstile):** Once a bucket reaches `>=4` failed attempts and `TURNSTILE_SECRET_KEY` is set, `/api/auth/login` verifies Turnstile tokens against Cloudflare's `siteverify` API.
3. **Email Confirmation Enforcement & Auth Audit Trail:** Blocks password logins prior to inbox confirmation (even safeguarding against misconfigured Supabase "Confirm email = OFF"), logs auth lifecycle events to `auth_audit_logs`, and supports direct verified SMTP signup/OTP delivery.
4. **Endpoint Sliding-Window Rate Limiters (`rateLimiter.ts`):**
   - `authEndpointLimiter`: 25 req/min per IP (signup, login-status, resend-confirmation, refresh, feedback).
   - `uploadEndpointLimiter`: 20 req/min per user/IP (LaTeX compile, `.zip` import, ATS file upload).
   - `sensitiveAuthLimiter`: 10 req/15min per IP (password reset & resend confirmation).
5. **Input, Upload & SSRF/XSS Protection:** Strict Zod validation on every payload; `sanitizeOptionalProfileLink`, `sanitizeHttpUrl`, and `normalizeSafeAvatarUrl` block `javascript:`/`data:text/html`/`vbscript:` URIs; uploaded avatar data URLs are restricted to PNG/JPEG/WebP `<= 220 KB`.

---

## Testing Suite (`node:test`)

Run all tests cleanly via `npm test` (`tsx --test tests/*.test.ts`), covering **33 unit and integration tests across 8 suites**:

| Test File | Scope Covered |
| :--- | :--- |
| `tests/aiService.test.ts` | Pluggable AI provider delegation, registry extensibility, non-fatal ATS AI fallback, `/ai/health` & `/api/ai/health` routing, legacy Groq model alias migration, and surgical single-line `fixLatexWithAi` guarantees |
| `tests/atsEngine.test.ts` | Skill-boundary matching and rubric scoring without mock bias |
| `tests/authRateLimit.test.ts` | 7-failure threshold + 8th lockout (`3h`), cross-email IP stuffing defense, distributed-IP target-email defense, and `clearOnSuccess` reset |
| `tests/copilotRag.test.ts` | RAG chunking & lexical ranking, multi-turn Copilot tool loop, client action emission, `open_file`/`open_folder`/`rename_file` intent routing, confirmation-gated delete protection, `/ai/transcribe` & `/rag/*` `401` auth enforcement |
| `tests/httpAuthAndRoutes.test.ts` | Protected route auth rejection, `/health`, HTTP `429` login lockout, SMTP MIME builder, OAuth/Google avatar extraction, `deleteAccountBodySchema`, and profile link validation |
| `tests/jobs.test.ts` | Stage inference, link sanitization, upcoming round sorting, dashboard summary aggregation, and `/api/jobs` auth enforcement |
| `tests/latexCompiler.test.ts` | Path-traversal rejection (`sanitizeProjectRelativePath`), real Tectonic compilation of modular `.cls` + `.tex` + PNG assets, modular TeX error line pinpointing, and `401` guards on compile/preview endpoints |
| `tests/zipImport.test.ts` | Nested folder unwrapping, `resume.tex` / `cover-letter.tex` / custom document kind inference, path-traversal entry filtering, `avatar.jpg`/portrait detection, and manual asset image preservation |

---

## Docker, Tectonic Cache & Deployment

The root `Dockerfile` produces a self-contained container ready for Render, Fly.io, Railway, or Docker hosts:
1. Starts from `node:22-bookworm-slim` with `fontconfig`, `freetype`, `harfbuzz`, `icu`, and `libssl3`.
2. Downloads and installs **Tectonic `0.17.0`** (`x86_64-unknown-linux-musl`) into `/usr/local/bin/tectonic`.
3. Pre-compiles warmup documents (`10pt`, `11pt`, `12pt`) during image build so `/opt/tectonic-cache` holds all common TeX Live bundles (`geometry`, `titlesec`, `enumitem`, `hyperref`, `paracol`, `tcolorbox`, `fontawesome5`, `tikz`, etc.) for sub-second offline/sandboxed compiles at runtime.
4. Installs dependencies, compiles TypeScript (`npm run build`), prunes dev dependencies (`npm prune --omit=dev`), and boots `node dist/server.js` on port `4000`.

---

## Environment Variables & NPM Scripts

Copy `.env.example` to `.env` before starting locally:

- **Server & CORS:** `NODE_ENV`, `PORT` (`4000`), `TRUST_PROXY`, `APP_PUBLIC_URL`, `APP_ALLOWED_ORIGINS`, `ADMIN_ALLOWED_ORIGINS`, `MAX_UPLOAD_MB` (`5`)
- **Supabase:** `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`
- **Groq & Embeddings:** `GROQ_API_KEY`, `GROQ_DEFAULT_MODEL`, `GROQ_WHISPER_MODEL` (`whisper-large-v3-turbo`), `EMBEDDING_PROVIDER` (`auto` | `gemini` | `openai` | `none`), `EMBEDDING_MODEL`, `GEMINI_API_KEY`, `OPENAI_API_KEY`
- **Security & Email:** `TURNSTILE_SITE_KEY`, `TURNSTILE_SECRET_KEY`, `AUTH_MAX_FAILED_ATTEMPTS` (`7`), `AUTH_LOCKOUT_HOURS` (`3`), `GMAIL_SMTP_USER`, `GMAIL_SMTP_APP_PASSWORD` (or `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM`)
- **LaTeX Binary:** `LATEX_BIN` (optional custom path overriding bundled `.bin/tectonic.exe` or container `/usr/local/bin/tectonic`)

```bash
npm run dev            # Run tsx watch development server
npm run typecheck      # Strict TypeScript check (tsc --noEmit)
npm test               # Run all 33 tests across 8 files via node:test + tsx
npm run build          # Compile TypeScript ESM output to dist/
npm start              # Run compiled production server (node dist/server.js)
npm run seed:templates # Build and seed template SQL / Supabase records
```

---

## Resume Highlights & Engineering Bullet Points

You can directly adapt these verified backend engineering achievements for your resume:

- **Sandboxed Overleaf-Grade LaTeX Engine:** Engineered a Node.js + Express backend integrating **Tectonic 0.17.0** inside isolated temporary workspaces with `--untrusted` execution, pre-warmed Docker TeX caches, custom zero-dependency `node:zlib` `.zip` archive parsing, and multi-format TeX log diagnostics paired with single-hunk surgical AI line repairs.
- **Hybrid RAG & Multi-Step Agentic Copilot:** Architected a Hybrid RAG pipeline combining **Supabase `pgvector` (`768-d` HNSW cosine search)** and **PostgreSQL GIN `tsvector` Full-Text Search** via **Reciprocal Rank Fusion (RRF)** (`match_rag_chunks`), powering a streaming SSE AI Copilot (`groq-sdk`) with **22 tool actions**, `<15ms` deterministic voice/text intent routing, and server-enforced confirmation gates before destructive deletions.
- **Low-Latency Multilingual Voice Processing:** Integrated Groq Whisper (`whisper-large-v3-turbo`) with domain-biased prompting, automatic bilingual English/Hinglish speech recognition, and segment probability filtering (`no_speech_prob`) to enable hands-free workflow and file/folder voice control across the platform.
- **Deterministic ATS Auditing & Binary File Pipeline:** Built a weighted 5-axis ATS analyzer supporting magic-byte-verified PDF (`pdf-parse`) and DOCX (`mammoth`) resume extraction, must-have vs. nice-to-have synonym matching, hash-keyed PostgreSQL report caching, and non-destructive AI JD tailoring.
- **Hardened Authentication & Zero-Dependency SMTP:** Implemented progressive 3-bucket login brute-force and credential-stuffing lockout via atomic **PostgreSQL RPCs** (`AUTH_MAX_FAILED_ATTEMPTS=7`, 3h cooldown), adaptive Cloudflare Turnstile bot checks, Supabase Row-Level Security (RLS), Zod schema validation, and a custom TLS/STARTTLS SMTP MIME mailer (`node:net`/`node:tls`).
