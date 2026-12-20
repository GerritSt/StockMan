# 0007 - Join online and keep recording offline

**Accepted by Gerrit on 20 December 2026 for the first shared sessions.** This settles the joining and input format questions in [0006](0006-shared-activity-sessions.md). Correction permissions remain open.

## Decision

Everyone joins a shared activity session while connected, including the organiser. Once a phone has joined and downloaded its work, the same person can continue or resume that session on that phone without signal. Anyone arriving with an unprepared phone needs to connect first.

Start with [four input formats](../features/activities.md#ways-to-enter-a-result) for recording a result. Use a tick list, a measurement with a unit, a choice or short text. Revisit the formats as activities are built. Keep the original meaning of saved results when a template changes.

## Why and consequences

Joining online lets the service check current farm access and give everyone the same confirmed list before work begins. The trade-off is that a late arrival without coverage cannot join immediately. [Joining offline](../plans/nice-to-haves.md) is deferred. The team can still work through signal loss and reconcile results later.

Test a failed join, an interrupted download and a restart after preparation in the [two-phone review](../architecture/mvp-review.md#two-phones-one-list). The [shared workflow](../architecture/activities.md#joining-and-finishing-a-shared-session) remains in design.
