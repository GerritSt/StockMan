# 0008 - One recorder at a time per activity session

**Accepted by Gerrit on 21 December 2026.** This supersedes concurrent recording in [0006](0006-shared-activity-sessions.md) for the MVP. Online joining in [0007](0007-online-joining.md) applies only if shared recording returns. Numbered groups, multiple jobs, four input formats and offline continuation remain in scope.

## Decision

One person at a time records the entire session. The same person can weigh 0017 and confirm vaccination separately. A second person cannot record in that session at the same time, even on a different job. Other authorised members can have their own sessions and review permitted results.

## Why and consequences

The [local app](../features/activity-mvp.md) already keeps a separate journal per user. One recorder can work through a list without coordinating phones or waiting for another recorder to finish. A team cannot split live entry across stations. Keep [simultaneous recording](../plans/nice-to-haves.md) as an option if field work shows a need.

Keep recovery, access checks, correction history and reliable upload. The [proposed design](../architecture/activities.md#one-active-recorder) uses the same phone to resume offline. How to transfer unfinished work safely remains open. This decision changes scope only.
