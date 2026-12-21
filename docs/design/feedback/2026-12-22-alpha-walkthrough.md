---
title: Alpha walkthrough · where the design needs more detail
summary: Every screen of the Alpha study, checked on the main path and with mistakes, failures and 100 cattle.
status: draft
share: false
updated: 2026-12-22
---

# Where the Alpha design needs more detail

Gerrit asked on 22 December 2026 to page through the design and find what needs attention. He agreed the same day to design the first group next and leave the rest until after Alpha. This lists gaps. The suggestions are proposals and approve nothing. Checked in the [study](../mockups/alpha-session.html) with checks already open, at 360 by 640 pixels in Chromium, and against the Flutter source on development. Nothing was tested on a phone.

## Settle before the Alpha rehearsal

| # | Screen | What happens now | Suggestion |
| --- | --- | --- | --- |
| 1 | Animal | A saved result cannot be changed. 9999 kg saved for 0017 stays. A vaccination skipped as Needs review can never be given. Flutter already offers Correct with a reason. | Add Correct to each saved job. Show the old value, ask for a reason and keep both. |
| 2 | Animal | When the phone cannot save, the study leaves the animal, opens a general error page and loses the typed weight. The [brief](../brief.md#what-the-operator-sees) says the entry must stay usable. | Stay on the animal, keep the value and show Not saved · Try again beside Save. |
| 3 | List, Home, Review | Skipped animals count as finished. Three absent cattle and one weighed read 4 of 4 cattle finished with a full green bar. | Say 1 done · 3 skipped. Give skipped cattle their own group and bar colour. |
| 4 | Export | Only a preview exists. The file name, where it is saved, success, cancel and failure are not drawn, and check A8 depends on them. Flutter already names the file and opens a save window. | Draw the export step and its three outcomes. |
| 5 | Setup | Product and batch are a list of two samples. In real use they are typed, and one typing mistake reaches every animal in the session. | Draw the typed entry with a large readback to compare with the bottle. |
| 6 | Animal | A saved job shows a tick, but not the agreed words Saved on this device. No time is shown. | Add the words and the time to the saved card. |
| 7 | All | The phone's own Back button is not designed. With a typed, unsaved weight it could leave the animal without asking. | Treat Back like Next animal: ask when something is unsaved. |

## Settle before a real herd

| # | Screen | What happens now | Suggestion |
| --- | --- | --- | --- |
| 8 | Vaccinate | A new bottle with another batch cannot be recorded in the session. Flutter tells the user to start a separate session. | Add Change bottle. Earlier doses keep their batch. |
| 9 | List, Review, Check your list | With 100 cattle, Review session sits about 18 screens down and Start about 8 screens down. | Keep the main button in view. Summarise the check by count, with the tags on request. |
| 10 | Choose cattle | No search. Finding one tag among 100 means scrolling about 14 screens. | Add the same Find tag field used in the session. |
| 11 | List | An animal that is not on the list cannot be noted. The message says choose All cattle even when it is already chosen. | Say Not on this list and offer to note the tag for later, without recording a result. |
| 12 | Skip | An absent animal must be skipped once for every job. Only two reasons are offered. | Add Animal absent · skip all jobs, and Other with a short note. |
| 13 | Finished session | Results open only as a workbook preview. An animal cannot be opened. | Let the farmer open an animal, view only. |
| 14 | Setup | Cancel drops a selection of 40 cattle without asking. | Ask once when cattle are selected. |

## Polish

- **Touch size.** Open for a dose is 42 pixels high, Skip is 38 wide, and move and remove are 38 wide and side by side. Aim for at least 48 in both directions, for gloves and wet hands.
- **Large text.** With everything enlarged 1.3 times, Save ends at about 468 pixels, below where the keypad is assumed to start at 360.
- **Words.** Outstanding, need work, needing work and accounted for all describe the same thing. Jobs and activities are mixed. Pause, Pause and go Home and Home all leave a session. Pick one word for each.
- **Tag colour.** Blue · Bonsmara cow can read as a blue cow. Say Blue tag.
- **Custom activities.** They cannot be edited or removed later. A red error shows before anything is typed. Options separated by commas are easy to get wrong on a phone.
- **Large saved cards.** They prevent an accidental second save but fill the page after two jobs. Check whether they feel right on the phone.

## Already parked

A warning for an unusual weight is [deliberately outside Alpha](../brief.md#what-remains-before-the-phone-test), so 9999 kg saves without a question. That makes Correct more important. Shared recording, photos and equipment also stay out.
