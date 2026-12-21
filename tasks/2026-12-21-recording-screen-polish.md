---
title: Refine the wording and layout of the Alpha recording study
status: in_progress
who: Alpha design
phase: Design
estimate: 2
created: 2026-12-21
from: Gerrit chose to keep refining the Alpha design on 21 December 2026
---

Proposal for review in the [local study](../docs/design/mockups/alpha-session.html). The design brief records only what Gerrit has decided. No Flutter work, release check or approval changes.

- Weighing keeps the tag, value and Save in the top 330 of 640 pixels, so an open keypad does not cover Save. It was at 435.
- **Decided by Gerrit, 21 December 2026.** Picking an animal shows its job list first. Opening the weight form directly was tried and removed. The Flutter recorder currently opens the first unfinished job, so this is a gap for later approval.
- **Asked for by Gerrit, 21 December 2026.** Show when an animal has been weighed or vaccinated. Proposed marks, one per job in the cattle list, review and job list: a green tick with Weighed or Vaccinated, an amber dash for a skip and an empty circle while outstanding. The words carry the meaning without colour.
- The list puts outstanding cattle first and finished cattle below. Search still puts the exact tag first.
- In setup, Choose cattle and Review selection stay in reach while the page scrolls.
- One name for closing a session, **Finish session**, in place of Lock results. Confirm and skip name the tag the way Save does.

Checked in Chromium at 320, 360 and 412 pixels wide: decimal comma, zero, a second tap at the Save position, restart, the reasoned skip and the four expected rows. The keypad height is an assumption of 280 pixels, not a phone measurement. The study has no correction step, while the Flutter recorder does.
