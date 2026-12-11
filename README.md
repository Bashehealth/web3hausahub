# Web3Hausa Scheduler

Mobile-friendly scheduling workspace for managing content across Telegram, YouTube, Facebook Pages, and optional X accounts.

## Stack

- Next.js 15, React, TypeScript, Tailwind CSS
- Supabase Auth, Postgres with row-level security, and private Storage
- Python 3.11+ background worker package

## Local setup

1. Copy `.env.example` to `.env.local` and fill in Supabase public project values. Keep the service-role key only in a trusted server/worker environment.
2. Install JavaScript dependencies with your package manager.
3. Start the app with `npm run dev`.
4. Apply the migration in `supabase/migrations` to a local Supabase project before connecting real accounts.
5. The worker package is a safe placeholder. It exits until a real backend and verified provider adapters are implemented.

## Scripts

- `npm run dev` — local Next.js development server
- `npm run build` — production build
- `npm run lint` — ESLint
- `npm run typecheck` — TypeScript check
- `python -m web3hausa_worker.main` from `worker/` — placeholder worker entry point

See [docs/architecture.md](docs/architecture.md) for data model, security boundaries, and milestones.

## Current scope

The dashboard shows account and publishing empty states. Account OAuth, uploads, scheduling, publishing history, and provider API calls are not implemented yet. No publishing success is simulated.
