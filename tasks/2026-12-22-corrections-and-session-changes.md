---
title: Design corrections, failed saves, export and session changes for Alpha
status: done
done: 2026-12-22
who: Alpha design
phase: Design
estimate: 4
actual: 0.3
review: 0.6
created: 2026-12-22
from: Gerrit agreed to design the first group of gaps and asked for session editing on 22 December 2026
---

Covers the first group in the [walkthrough](../docs/design/feedback/2026-12-22-alpha-walkthrough.md) and editing an open session. The [behaviour](../docs/design/brief.md#when-something-goes-wrong-or-changes) was agreed on 22 December 2026. No Flutter work, release check or approval changes.

Checked in Chromium at 360 pixels wide. Corrections and bottle entry were also checked at 320. Covered a corrected weight, a skip done later, a dose recorded by mistake, failed saves while starting, recording, editing and discarding, resuming when storage fails, Back with unsaved entries, three export outcomes, changed results after an export, swapping an activity that has a result, putting it back, both endings and sessions saved by the earlier study. Then, at Gerrit's request, finishing became the main action with printing, Excel and Word after it, and sorting activities was removed. Those paths, a failed finish and the printed page were checked too. No real file or printout is made. Not tested on a phone.

On 22 December 2026 Gerrit agreed to these screens, to testing Alpha with Excel first and to recording the vaccine's expiry date. The study now asks for the date and shows it before each dose and in the exports. Checked a missing, impossible, expired and future date, the last day of a month and of a printed day, editing the bottle and older sessions without a date. Gerrit then agreed that an expired bottle gives a warning and does not block the dose.
