---
title: Nice-to-haves
summary: Useful ideas to revisit once farmers can finish a cattle list without evening re-entry.
status: draft
share: true
updated: 2026-12-21
---

# Nice-to-haves

**Keep the first release focused.** A farmer should be able to pick cattle, record results while handling them, check omissions and leave with a usable workbook. None of the ideas below is a release commitment.

| Idea | What it might help a farmer do | Revisit when | First experiment |
| --- | --- | --- | --- |
| Different verification levels by user | Tailor checks for a particular user and activity. The [initial design](../features/verification.md) uses the same level for everyone on that farm. | A farm can show where the common rule costs time or misses errors | Test an owner-defined exception, removal and return to the farm rule after an offline restart. |
| Multiple people recording in one activity session | Divide one job by animal or weigh and vaccinate at separate stations. The [MVP](../adr/0008-single-recorder.md) has one recorder at a time. | One recorder slows the team down at the crush | [Join two phones online](../features/activities.md#one-session-on-two-phones), record offline and reconnect in either order. Check attribution, duplicate ticks and a missing phone. |
| Join a shared session offline | Let a late arrival join at a kraal without signal. The [initial design](../adr/0007-online-joining.md) covers continuing offline after joining online. | Farms regularly need someone to join after leaving coverage | Try joining a second phone with invented cattle. Verify farm access, the same confirmed list and no duplicate session after reconnecting. |
| External owner login | Let an owner check their own cattle directly | Managers repeatedly need to send updated reports | Prove access stays limited to that owner's cattle in a mixed herd. |
| Shared ownership | Record percentage interests in one animal | A pilot farm actually needs split ownership | Try one jointly owned bull and verify that herd totals count it once. |
| Scheduled activities | Plan the next session, assign work and see what is coming up | The recorder repeatedly rebuilds the same dated list | Prepare a suggested list from a farmer-chosen date. Require confirmation before starting. |
| Reminders and follow-ups | Return to an unresolved animal without keeping a separate diary | Farmers can show missed follow-ups after sessions | An optional due list with snooze, completion and cancellation. No automatic messages. |
| AI assistance | Ask a question about the herd or draft a short handover | Records have stable meanings, useful history and access boundaries | Answer “Which cattle did we skip?” with the source records. Compare with a deterministic filter. Keep any write behind explicit review. |
| Voice and camera entry | Reduce typing with gloves on | Measured time or wrong-tag errors justify another input path | Test noisy conditions and similar tags. Never save a guessed identity. |
| Forecasts and comparisons | Plan sale groups or identify animals needing another measurement | There are repeated dated weights with comparable management groups | Show assumptions and sample size. Check predictions against later readings before using them for decisions. |
| Reader and scale connections | Capture a tag and stable weight directly | A pilot farm identifies its actual hardware and bottleneck | Compare one reader and scale with manual entry. Test disconnects and duplicate signals. |
| Named favourites | Launch a typical set of activities in one tap | Reusing the previous session order proves insufficient | Save an ordered combination without inheriting prior outcomes, product or batch. |
| Rich Excel mapping | Accommodate different workbook layouts and formula columns | We have examples of more than one real layout | Preview changes to a copy and reconcile unmatched identifiers. Keep originals untouched. |

## What stays in the foundational work

Record integrity, safe user and farm separation, reliable local saves, recovery, correction history, usable exports and a verified path for backup and synchronisation are essential for trusting StockMan. Some are still unfinished. Keep them on the [roadmap](roadmap.md) rather than waiting for the optional features above.

Scheduling a vaccination is a plan. It must never count as an administered treatment. A suggestion from a model carries no authority to change stock, history, access or treatment records.

## How to promote an idea

Record an example of the problem, the current workaround and the outcome that would justify the change. Link supporting evidence in [research](../research/README.md). Move an idea to an agreed milestone only after a scope decision. Preserve its rationale here.
