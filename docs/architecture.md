# Architecture

## Foundation

- **Web app:** Next.js 15 App Router, TypeScript, Tailwind CSS, and Supabase Auth for the user-facing dashboard and composer.
- **Data:** Supabase Postgres with row-level security. Private Supabase Storage holds uploaded media; signed URLs are short-lived.
- **Publishing:** A separately deployed Python worker claims due destination jobs and calls official APIs through platform adapters. No publishing adapter is enabled until credentials, scopes, and real API confirmation are in place.
- **Timezone:** Schedule input and display use `Africa/Lagos`; persisted instants use `timestamptz` (UTC).

## Data model

`workspaces` is the ownership boundary. `connected_accounts` records a provider and account identifier; provider token material is not readable by browser clients. `content_items` holds reusable content. Ordered `media_assets` reference private storage objects. Each `publishing_jobs` row is one destination's rendition of a content item: it stores format, caption, metadata, scheduled instant, status, and provider confirmation independently.

Jobs use a unique idempotency key, a lease, and attempt counters. A worker must atomically claim a due job, use the same idempotency key through provider calls where supported, and persist a provider post ID only after the API confirms publication. A timeout with an unknown provider outcome must be reconciled before a retry that could duplicate a post.

Formats are data values rather than columns. Platform support is capability-driven; unsupported format/account combinations must be rejected with an actionable reason and never silently converted. Telegram and Facebook formats can have separate capability records. YouTube and X are account providers, but supported publishing flows must be verified against current official APIs before enabling.

## Initial account limits

The application UI should cap each workspace at two Telegram channels, two YouTube channels, and two Facebook Pages, with up to two optional X accounts. Enforce these limits server-side as well as in the UI. OAuth state, callback verification, least-privilege scopes, token encryption, and account ownership checks are required before account connection is exposed.

## Security requirements

- Enable RLS for all workspace-owned tables and verify membership in every write policy.
- Never expose Supabase service-role keys or platform tokens to browser code or logs.
- Keep provider credentials in a server-side secret store or encrypted token vault accessible only to the worker/API boundary.
- Validate media MIME type, size, count, and provider-specific limits before scheduling; treat browser MIME values as untrusted.
- Use private buckets, signed URLs, upload authorization, and a retention policy.
- Audit job state changes and keep retry transitions explicit and idempotent.

## Milestones

1. Establish the app shell, schema, local setup, and security boundaries.
2. Add Supabase auth, workspace membership, and secure account connection flows.
3. Build content library and responsive composer with ordered uploads, previews, destination-specific formats/captions, and validation.
4. Add calendar, batch scheduling, and persistent queue views.
5. Add worker claim/lease/retry/reconciliation logic and operational visibility.
6. Implement and verify official API adapters one platform and format at a time; keep unsupported combinations visibly unavailable.

## Current implementation boundary

The initial dashboard is a UI shell with empty states. The worker package has no publishing adapter and makes no provider calls. The migration is a starting schema, not a production deployment. OAuth, uploads, queue processing, and API publishing are future increments.
