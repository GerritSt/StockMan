---
title: Mobile technology, hosting and offline work
summary: Why StockMan is trying Flutter, Supabase and PowerSync, alternatives and the tests that could change that choice.
status: draft
share: false
updated: 2026-12-19
---

# Mobile technology, hosting and offline work

Research reviewed 18 December 2026, consolidated 19 December. This summary records the options considered at the time. Recheck vendor terms before committing to a service.

**Job.** Prepare a list on a computer, use it at a kraal without reception, recover from an interrupted save and reconcile results back at the office. A valid repeat observation and a retried upload need different outcomes. A worker must also know whether another device has contributed.

## What belongs where

| Decision | Reason to try it | Test that could change it |
| --- | --- | --- |
| Flutter first on mobile and web | Reuse workflow rules and UI. Preserve full phone functionality. Use extra width for workbook mapping, filters and comparison. | Test large tables, keyboard navigation, accessibility and load time on real hardware. Consider a separate web UI if a measured problem persists. |
| Supabase with PostgreSQL | Relational history suits animals, dated observations, permissions and corrections. [Database policies](https://supabase.com/docs/guides/database/postgres/row-level-security) and [file access](https://supabase.com/docs/guides/storage/security/access-control) each need verification. | Test farm isolation and revocation with distinct accounts. Compare operations, latency and cost against [managed PostgreSQL in other regions](https://cloud.google.com/sql/docs/postgres/locations). |
| [PowerSync on Flutter](https://docs.powersync.com/client-sdks/reference/flutter) | Local SQLite, a durable queue and selected downloads address different parts of disconnected work. StockMan still owns [upload validation](https://docs.powersync.com/handling-writes/write-path/concepts), authorisation, correction rules and conflict handling. | Close the app mid-job, retry the same event, reconnect two phones in both orders and verify one receipt per event. Compare counts and history after reconciliation. |
| Initially online web management | A [static web host](https://developers.cloudflare.com/workers/static-assets/billing-and-limitations/) can serve the UI while authenticated services handle data. | Confirm whether office users also need offline operation before adding a second local store. |

## Alternatives investigated

- [Firestore](https://firebase.google.com/docs/firestore/manage-data/enable-offline) combines managed storage with mobile persistence. Test full roster availability, concurrent corrections and the complexity of relational reports.
- [Brick](https://pub.dev/packages/brick_offline_first_with_supabase) and [Electric](https://electric.ax/docs/sync/guides/writes) offer different amounts of client caching and replication. Compare missed changes, deletes, upload retries and the effort required to reconcile late events.
- [Ditto](https://pub.dev/packages/ditto_live) deserves a separate trial if two disconnected operators must see a live combined count. Server-mediated sync alone cannot supply that when neither can reach the server.
- An in-house SQLite queue would also need migrations, retry handling, durable cursors, scoped downloads, revocations and recovery. Compare implementation and operating effort against hosted fees.

## Evidence and cost

[Two Android emulators](https://github.com/GerritSt/StockMan/actions/runs/50315706822) matched 102 observations against disposable services. [Restart and replay results](../architecture/sync.md) document the conditions and gaps. This is laboratory evidence. The product still reads online. Physical device testing remains deferred.

Separate first downloads from daily changes. Estimate monthly downstream bytes as full downloads × bytes per full download plus incremental sessions × bytes per session. Track reinstalls, account switches and recovery separately. Compare measured transfer against the provider's own billable counters. Track simultaneous connections, database storage and file traffic independently. The first limiting resource determines capacity. Check [Supabase](https://supabase.com/pricing), [PowerSync](https://powersync.com/pricing) and [usage definitions](https://docs.powersync.com/resources/usage-and-billing/usage-and-billing-faq) before sizing a pilot. No production plan or monthly commitment has been selected.
