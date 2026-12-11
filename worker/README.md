# Python worker

This package is the boundary for future background publishing. It currently contains no platform adapters and makes no network calls. Do not mark a job published without an official provider response and persisted provider post ID.

The production worker will need a Supabase-backed atomic claim operation (for example, a Postgres RPC that sets a lease and increments attempts), lease renewal, bounded exponential retry, and a reconciliation path for ambiguous provider timeouts. The worker must use server-only credentials from its runtime secret store. Never add provider tokens to source control or logs.

Run the placeholder entry point from this directory with `python -m web3hausa_worker.main` after installing the package in editable mode (`pip install -e .`); it exits with a message until a worker backend is configured.
