# Disposable design exercises

These examples are outside the app, production migrations and Cloudflare hub. Use only invented data. They model decisions under review and do not connect to Supabase.

## Farm access

Run `bash design-lab/postgres/run.sh` from the repo root with Docker on Linux. It starts an isolated PostgreSQL 16 container with no published ports, runs [the test script](postgres/verify.sql) as a transaction and discards the container. No host database URL is read. The job fails if any expected denial unexpectedly succeeds.

The [model](postgres/model.sql) tests [these assignments](../docs/architecture/access.md). The actor setting is an intentionally replaceable test double. A signed-in production client must never supply the authenticated subject. Read and write policies run as a restricted role. The fixture does not cover storage, invitations, transferring animals, concurrent role changes or offline expiry. Do not copy it into a deployable migration.
