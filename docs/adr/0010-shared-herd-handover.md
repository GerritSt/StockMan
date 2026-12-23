# 0010 - Two people share one herd and hand sessions over

**Accepted by Gerrit on 23 December 2026 for the field MVP.** This keeps [0008](0008-single-recorder.md), with one recorder at a time per session, and settles its open point on passing unfinished work to someone else.

## Decision

Two people on one farm sign in separately, see the same herd and results, and can each run sessions. One person records in a session. That person can hand a half-finished session to the other. Both phones need signal for a handover. Without signal the session stays on the phone that started it.

## Options and trade-offs

- **One records, then hands over.** Chosen. It is the simplest and safest with poor signal. Only one person can type at a time in a session.
- **One activity per person.** One weighs while the other vaccinates in the same session. The phones never record the same job for the same animal. Both must join in signal, neither sees everything that is left while offline, and it takes more building. Revisit this first if the practice day shows that one recorder is too slow.
- **Anyone records anything.** Not chosen. Two phones without signal could both record a dose for one animal.

## Consequences and limits

Sharing needs farm membership, upload and download of results, and a handover step. The current app has none of these. Two separate sessions can still contain the same animal while offline, so keep both results and ask a person to check. See the [field MVP](../plans/stages/2-field-mvp/field-mvp.md#two-people-one-herd) and [how it is tested](../plans/stages/2-field-mvp/field-mvp-testing.md).

The detailed screens, roles and time allowed without signal remain proposals. This decision changes scope only and does not approve building or a database change.
