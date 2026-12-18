---
title: Offline field trial
summary: Failure cases and acceptance checks for a proposed synchronisation experiment.
status: draft
share: false
updated: 2026-12-17
---

# Offline field trial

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
