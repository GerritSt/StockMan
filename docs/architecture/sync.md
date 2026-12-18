---
title: Offline field trial
summary: Failure cases and acceptance checks for a proposed synchronisation experiment.
status: draft
share: false
updated: 2026-12-18
---

# Offline field trial

## Two offline writers · 18 December 2026

[Flutter integration run](https://github.com/GerritSt/StockMan/actions/runs/50312594457) · [test](../../design-lab/sync/test/pair_test.dart) · [Android procedure](../../design-lab/field/README.md)

Two synthetic users shared access to one animal on West. Each Flutter client had its own SQLite file. Both clients closed after 20 offline observations and reopened in a fresh Linux process. Each queue and every saved field matched before another 30 observations per client. Matching weight and time across users were intentional. The server had zero West observations.

| Network state | A | B | Server |
| --- | ---: | ---: | ---: |
| Both offline | 50 pending | 50 pending | 0 |
| A reconnects | 50 | 50 pending | 50 |
| A offline again and B reconnects | 50 | 100 | 100 |
| Both return | 100 | 100 | 100 |
| Each adds one offline and both reconnect together | 102 | 102 | 102 |

The final payloads matched by ID, farm, animal, actor, timestamp, local day and grams. Neither client had pending or rejected writes. The unrelated farm saw zero West events. Staged reconciliation took 686 ms on this runner. Simultaneous reconnection for the last two observations took 114 ms. These measurements include the test queries over loopback. Do not use them as field latency predictions.

The [application compatibility check](https://github.com/GerritSt/StockMan/actions/runs/50312758135) copied the shared connector into a temporary product project. All 12 existing tests passed and the debug bundle built. The product lockfile and preview remain unchanged.

[Two Android emulators](https://github.com/GerritSt/StockMan/actions/runs/50315706822) passed on [1b8b1c3](https://github.com/GerritSt/StockMan/commit/1b8b1c336cc28589c2fd006584833f47714cd70f). Two Android 13 virtual devices ran separate Flutter installations with distinct users. Both preserved 20 measurements and their pending IDs across independent force-stops in airplane mode. Each added 30 more while disconnected. PostgreSQL still had zero West rows. When A returned, the server held 50 and B retained only its own 50. After B returned, both devices and the server matched all 100 events. Both went offline again and each saved the same weight. Reconnecting B first and then A left 102 matching events and no pending entries.

The Android driver deliberately disconnects the SDK as well as disabling the radios. It tests application restarts and explicit reconnection. It does not establish unattended recovery from signal loss, a shared live tally without connectivity, physical power loss or cloud delivery. The emulators used a disposable local Supabase and PowerSync stack.

The [field build](https://github.com/GerritSt/StockMan/actions/runs/50313133417) passed analysis with three informational Material deprecation notices, two tests and an ARM64 debug APK build. The tests reject unsafe project origins and exercise input validation, decimal commas, pending status, reconnect and disabling capture when the animal disappears. They use a fake controller. CI receives no hosted credentials, so the successful build does not establish cloud sign-in.

## Lab results · 18 December 2026

The [disposable workflow](https://github.com/GerritSt/StockMan/actions/runs/50253482521) passed on [33c91d8](https://github.com/GerritSt/StockMan/commit/33c91d8bd7435d83d9d67c9abfa135854f9bcff3). The [implementation](../../design-lab/sync/README.md) uses local Supabase CLI 3.7.0, a self-hosted PowerSync service and the PowerSync 2.6.5 Flutter SDK on Linux. All data was synthetic.

- Three identities could read their assigned herds. Five invalid writes failed. The same ear tag existed on three farms.
- One offline Flutter process saved 20 weights and exited normally. A second verified the queue and values, then saved 30. Withholding local acknowledgements forced 50 retries. The other authorised database matched all 50 payloads and East saw none.
- An altered retry failed. A genuine repeat with a new ID survived. The ordinary SDK uploader delivered two valid weights around an invalid weight and stored the rejected payload for review.
- Revoking an online reader removed cached history and animals. A pending operator submission after revocation was rejected and remained queued. Recovery after reauthorisation remains open.

| Measure | Successful run |
| --- | ---: |
| Offline insert, 95th percentile of 30 | 1.96 ms |
| First submission to all 50 visible on the reader | 344 ms |
| Initial download of 10,000 animals and 100,000 weights | 21.644 s and 10,309,405 downstream bytes |
| Offline tag lookup, 95th percentile of 100 | 3.621 ms |
| Reconnect after 50 additional weights | 113 ms and 3,596 downstream bytes |
| Closed SQLite main file | 110,383,104 bytes |
| Separate million-weight PostgreSQL table, including indexes | 180,920,320 bytes |

The [abrupt-stop follow-up](https://github.com/GerritSt/StockMan/actions/runs/50295695888) terminated a Linux Flutter process inside the 21st transaction. After restart, the 20 committed weights and queue IDs matched, the unfinished write was absent and a retry left exactly 21 records. This run also repeated the suite, with a 14.894 s full load and a 111 ms reconnect. These timings vary by runner. Test physical power loss separately.

The initial scale query included 50 additional events ten times. The corrected fixture selects the original IDs and asserts exactly one million rows. Only the smaller fixture went through replication. The larger table was unlogged and rolled back. These are single-run measurements on loopback. Use real devices and a field network to assess product targets.

The [compatibility run](https://github.com/GerritSt/StockMan/actions/runs/50253187884) added the SDK to a temporary product copy using Flutter 3.50.3. Dependency resolution changed 31 packages, analysis reported 137 informational findings, all 12 existing tests passed and the debug bundle built. The normal application still uses its original dependencies. Review the upgrade separately and test native packaging and hardware before adoption.

## Proposed event contract

Generate an event ID on the device before the first save. Carry farm, animal, actor, kind, observed time with offset, local business date, units, value and optional correction reference. Keep device capture time separate from server receipt time. A retry reuses its ID. Two real observations have distinct IDs even at the same weight.

Save locally and enqueue in one transaction. Show pending, acknowledged, rejected or needs review. The server checks membership, animal scope and event identity before applying. Return the original receipt on identical replay. Reject a reused ID with different content. Retry transient failures with backoff. Pause for auth or validation failures and show the remedy. Never collapse events by animal ID.

Pull authorised changes after reconnect and on a live notification. Advance a durable cursor only after a local commit. Scope the cache by account and farm. On access loss stop sending, isolate unsent work and require a decision on recovery. Agree an offline access expiry before a pilot.

## Synthetic checks for P1–P6

| Interruption | Expected evidence |
| --- | --- |
| First use without a connection | Explain the need for initial sign-in. Never show an empty farm as a successful read. |
| Enter 20 weights, force-close offline, restart and add 30 | Exactly 50 intended events survive locally. Reconnect and reconcile all 50 on a second authorised device. |
| Lose the reply after a committed insert | Replaying the same event leaves one row. A second identical measurement with another ID adds a second row. |
| Two users update the same cow | Independent observations survive. Concurrent edits of a tag or camp require version checking and review. |
| Parent save succeeds but weight or file fails | Retry only the missing child. Keep the existing animal and show what remains incomplete. |
| Membership revoked while offline | Server rejects the write. No cross-account leakage or silent deletion. Test sign-out and switching accounts. |

Use a synthetic fixture and count **distinct acknowledged event IDs**, not just requests. Record unresolved conflicts, device types and elapsed time. The [synthetic exercises](../../design-lab/README.md) cover a subset of these scenarios. A real two-phone run, clock drift, background delivery and access expiry remain unverified.

## State transitions under review

| From | Trigger | To / action |
| --- | --- | --- |
| Editing | Local transaction commits | Pending. Persist event and outbox entry together before advancing. |
| Pending | No reply, transient failure or app exit | Pending. Reuse the event ID and immutable payload with bounded backoff. |
| Pending | Server recognises the same event and returns its receipt | Acknowledged. Store receipt and remove outbox entry in one transaction. |
| Pending | Authentication expires | Pause until the same identity and scope are verified. |
| Pending | Actor loses access or a reused ID has changed content | Rejected or needs review. Retain the original safely and never retry under a different login. |
| Acknowledged | Operator reports a mistake | Propose a new correction referencing the original, including reason and actor. |

For the weight exercise use integer grams and a tenant-scoped UUID per observation. The log retains the farmer's local day independently from the UTC instant. Never infer order from the phone clock or treat a push notification as the record. The lab re-reads the full scoped set. Before using a delta feed, test out-of-order commits and gaps in any proposed cursor.

**Scope still open.** Local key handling, data retention after revocation, correction authority and maximum time offline need product decisions. A disconnected phone cannot observe a revocation immediately. Do not advertise that guarantee.
