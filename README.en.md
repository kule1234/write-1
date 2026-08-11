# MOJU Studio — AI-Powered Web Novel & Short-Drama Production Platform

MOJU (墨剧) is an end-to-end AI production pipeline that turns original web fiction and short dramas into finished videos. It covers the full creative chain: novel draft → script breakdown → AI prompts → video generation → distribution. This repository is the foundation release (Sprint 0–1): a runnable monorepo that turns the product's design prototype into a working frontend and backend.

## What's inside

- **Monorepo (npm workspaces)** with two apps:
  - `apps/api` — a NestJS 10 + TypeORM backend exposing clean, modular REST endpoints, JWT auth, and Swagger docs at `/docs`.
  - `apps/web` — a Vite + React 19 + TypeScript SPA built from the official design tokens, with a real-data Dashboard and writing workspace.

- **Auth & multi-tenancy**: JWT register/login with a custom `JwtAuthGuard`; every project is isolated by owner.

- **Projects & Chapters**: full CRUD plus automatic word-count and chapter-count sync. A seed script injects a demo account and sample content so the app is alive on first run.

- **Zero-friction local dev**: the dev database uses sql.js (pure JS/WASM) — no Docker, no native compilation. Flip `DB_TYPE` in `.env` to switch to Postgres + pgvector (vector recall for RAG) and Redis for production, defined in `docker-compose.yml`.

## Quick start

```bash
npm install
cp .env.example .env
npm run dev:api   # http://localhost:3001/docs
npm run dev:web   # http://localhost:5173
```

The web app auto-logs in with the seeded demo account (`seven` / `moju123456`) and pulls live data from the backend.

## Roadmap

Shipped: monorepo skeleton, auth, projects, chapters, seed, design shell. Next: a writable three-pane editor with SSE streaming; world-building (character cards, relationship graphs, consistency agents); and the video pipeline (script/storyboard generation, RunningHub adapter, video orchestration).
