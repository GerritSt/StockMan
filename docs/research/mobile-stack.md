---
title: Mobile technology, hosting and offline work
summary: Why StockMan is trying Flutter, Supabase and PowerSync, alternatives and the tests that could change that choice.
status: draft
share: false
updated: 2026-12-21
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

## What makes the phone feel fast

**Review, 21 December 2026.** Can the current stack deliver a smooth [crush session](../plans/product-experience.md)? Keep Flutter and Dart for the phone, with local storage for the working list and results. Keep Supabase and PostgreSQL for authorised shared records. Evaluate indexed SQLite and a sync engine such as PowerSync against the same recovery tests before choosing. The app currently has a local file journal for Activities and online reads elsewhere. No phone benchmark in this review establishes a speed limit.

### Choose by workload

[Flutter profile and release builds](https://docs.flutter.dev/perf/ui-performance) compile mobile Dart ahead of time to native instructions. Frame pacing, startup, storage, memory and battery still depend on the engine, code, plugins and hardware. At 60 Hz a refresh takes about 16.7 ms, at 120 Hz about 8.3 ms. Look at UI and raster durations separately. A durable save may take several frames. Show immediate feedback, keep the UI responsive and only report success after persistence.

- **Flutter first.** Share the form, validation and offline logic. Keep tag search and saves independent of network latency. Show the right animal, units and next action with stable controls. Count taps and corrections as well as milliseconds.
- **Kotlin on Android and Swift on iOS.** Direct platform APIs give more control over startup, specialist device SDKs and background work. Two separate clients would duplicate UI and testing. If one device integration misses its target, compare a native implementation of that part on the same phone before considering a rewrite.
- **Rust or C++ for a measured CPU bottleneck.** Consider only after profiling shows sustained computation that cannot be fixed more simply. A faster calculation cannot remove a network round trip, slow flash storage or a confusing confirmation. Include data conversion and maintenance cost in any comparison.

### Measure before changing code

| Suspected delay | Evidence in this revision | First comparison |
| --- | --- | --- |
| Searching and scrolling | [Session view](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/session_view.dart) uses a lazy list but calls [findTags](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/tag_lookup.dart) and materialises filtered results in build. [Session counts](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/activity_book.dart) also traverse records. | Trace typing and a save with 100, 500 and 10,000 invented cattle. If costly, normalise once, index exact text tags to lists of IDs, reuse filtered results and update only affected counts. Preserve duplicate and partial matches and leading zeros. |
| Reopening and confirming | [PhoneJournal](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/journal.dart) reads and decodes the file. ActivityBook replays actions on open. Each append opens, locks and flushes before applying the result. | Time open, replay and flush separately as history grows. Compare a transaction with indexed local reads and a pending upload written atomically. Never skip the flush or claim a cloud receipt early to meet a target. Test full storage, forced close and replay. |
| Exporting | [Workbook creation](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/workbook.dart) builds and compresses the file synchronously from the export action. | Measure UI pauses and peak memory. If needed, send an immutable snapshot to a worker isolate and show progress. Check the rows and keep platform file selection on the main isolate. |
| Preparing a new camp | The [herd repository](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_repository.dart) uses an online adapter. | Measure network preparation separately. Confirm the list while connected, show its age, then compare offline search and save in airplane mode. Never treat an incomplete download as an empty camp. |

Use [Flutter build guidance](https://docs.flutter.dev/perf/best-practices) and [isolates](https://docs.flutter.dev/perf/isolates) for measured UI work. Asynchronous I/O alone does not move CPU-heavy parsing off the UI isolate. Short tasks may cost more to transfer than to run locally.

### Reproducible baseline for the testing phase

1. Use synthetic data on the slowest representative Android phone and a supported iPhone before its release. Record commit, OS, device, refresh rate, power state, history size and connection. Use profile mode and DevTools on hardware for diagnosis and repeat on a release build for real timings. Debug and emulator timings cannot establish readiness.
2. Time a returning cold start from launch to usable saved list, plus warm resume separately. Repeat at least 20 starts. For 100 or more interactions per scenario record median and 95th percentile, slow frames and the worst stall. Compare identical lists and operator order before and after each change.
3. Proposed 95th percentile targets. Returning start under 2 s, navigation to usable page under 200 ms, final key to visible matching list under 100 ms, confirm to durable local receipt under 100 ms. Aim for fewer than 1% missed frames during continuous scrolling on the test display. Track tap feedback, time per animal, memory after a long session and battery use separately.
4. Disconnect, restart and reconcile after a lost acknowledgement. Once sync exists, time local confirmation to visibility on another authorised device under defined good connectivity, aiming below 5 s. Report failed writes and wrong counts alongside timings. Correctness takes priority over a faster number.
5. Save evidence with the build and test task. Compare whole-job time, prompts and mistakes with the farm's previous process. Only revisit the stack if a repeatable failure remains after an isolated change and an equivalent alternative wins the same test.

Sources linked above checked 21 December 2026. Targets remain unmeasured proposals.
