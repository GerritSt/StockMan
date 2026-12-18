# Offline weighing experiment

This is a disposable design exercise on the foundations branch. It never reads the product environment, deploys the app or uses a hosted database. Keep service credentials, generated database files, farm records and cost projections out of Git and CI logs.

## Reproduce

The [workflow](../../.github/workflows/sync-proof.yml) runs on a push that changes the experiment or its workflow on `factory/sync-proof`. Use a fresh GitHub-hosted Linux runner. The [launcher](run.sh) refuses other environments because the temporary Supabase CLI services use local development keys and fixed ports. It starts a new project in a private temporary directory, uses the local Docker network for replication, binds PowerSync to loopback and removes the temporary services on exit. The runner is discarded after the job.

- **Identity.** [Provisioning](provision.py) registers three synthetic GoTrue users. The operator can record on North, a second user can read North and another can work on East. All farms reuse tag 0017. South has no grants. This fixture tests farm assignments directly. Business membership administration is outside the fixture.
- **Writes.** [PostgreSQL](schema.sql) checks farm grants, animal scope, actor and positive integer grams. The invoker RPC compares immutable event contents, excluding server receipt time. Identical retries return a replay classification and changed contents return a conflict. This experiment trusts the fixture's local day and observed UTC string. A production contract must validate both and return a durable receipt.
- **Reads.** [Sync Streams](streams.yaml) select only assigned farms using authenticated user IDs. Run the same delivery tests against PostgREST and the local SQLite replicas. Client-side filtering cannot establish isolation.
- **Restart.** Two separate [Flutter test processes](test/sync_test.dart) share an operator SQLite file. The first disconnects, saves 20 and exits cleanly. The next starts without connecting, checks all fields and pending entries and saves 30 more. A separate Linux process commits 20 records, opens a transaction for the next and terminates itself before commit. The harness requires the in-transaction marker, then checks the 20 durable rows and 20 queue IDs in a fresh process. Retrying the interrupted save must yield exactly 21. Real phone lifecycle and power-loss testing remain open.
- **Lost acknowledgement.** Deliver all 50 queue entries to the RPC and deliberately withhold local completion. Let the SDK retry on reconnect. Compare the sorted IDs and all submitted fields on the reader and through PostgREST. A separate changed retry must fail and a genuine new measurement at the same weight must survive. A second queue puts an invalid weight between two valid ones. Preserve the invalid payload in a local review table before completing the batch and verify both valid records reach the reader. The fixture handles insert-only records. It leaves denial, unexpected errors and credential recovery for explicit intervention.
- **Revocation.** Remove an online reader's grant and check both remote and replicated records. Remove the disconnected operator's grant and attempt to send a pending change. Preserve the rejected queue entry. This leaves the production recovery experience, account switching and stale local access unresolved.

## Interpreting scale results

[The East fixture](seed.sql) adds 9,999 cattle to an existing animal and 100,000 weights. A fresh client downloads that farm. Time 100 local tag queries after disconnecting. Add 50 observations remotely, reconnect the same database and check its count. Compare against the operational targets on real field devices before relying on CI timings.

| Measure | How to interpret it |
| --- | --- |
| Downstream bytes | [Loopback counter](meter.py) measures server-to-client TCP payload including protocol overhead. It does not store request bodies or estimate cellular loss, TLS overhead or billed traffic. |
| East payload | PostgreSQL JSON lengths for selected application fields. Approximate uncompressed size only. [PowerSync meters](https://docs.powersync.com/resources/usage-and-billing/usage-and-billing-faq) count uncompressed transfers and hosted history separately. |
| Source bytes | Total PostgreSQL relation sizes including indexes. Database size also includes system tables and other data. |
| Local bucket database | Physical size on this temporary server. The hosted service can measure a different amount. |
| Client bytes | Main SQLite file after closing the client. Check temporary storage and peak memory on phones separately. |
| Million events | [Scale query](scale.sql) creates a separate indexed table in a rolled-back transaction. This tests server storage and an indexed query only. No million-event transfer occurs. |

## Scope before field use

Use a separate development project and check remaining quotas before hosted tests. Start with the tiny fixture, check [Supabase](https://supabase.com/pricing) and [PowerSync](https://powersync.com/pricing) usage deltas, then scale gradually. Never point this launcher at a hosted service. Test support for the product's Flutter version before choosing a package upgrade. Test real devices, background sync, repeated expiry, an interrupted first download, sign-out with pending work and a full offline week. Make revoked and invalid writes visible and recoverable without blocking valid work.

Related · [field trial](../../docs/architecture/sync.md) · [experiment task](../../tasks/2026-12-18-sync-proof.md)
