---
title: What did we miss at the kraal?
summary: South African beef workflows, a first phone experiment and a way to choose the pilot from real work.
status: draft
share: true
updated: 2026-12-19
---

# What did we miss at the kraal?

**Make recording effortless and understanding the herd powerful.**

Take the last weighing sheet to the kraal. Could the person recording weights tell the person at the gate which calves still need to come through, before everyone disperses? Start with this test because the answer can change what happens in the next five minutes.

## What happens on one farm

**Reported on 19 December 2026.** A commercial beef operation keeps its cattle register in Excel on a computer. The team prints cattle lists for jobs such as weighing and vaccination, uses those sheets at the kraal and updates Excel manually that evening. This is a founder's account of one operation. We have not watched a session, seen the workbook or measured how long it takes. The other farms in the literature may work differently.

**Product hypothesis.** The useful first deliverable is a completed list that can go back into the farmer's spreadsheet without retyping each animal. A faster way to enter a weight still leaves half the job undone if someone has to type it again that night. Keep paper available during a trial. See the [proposed spreadsheet trial](../product/field-decisions.md).

| Step | Current work | What to test and measure |
| --- | --- | --- |
| Before | Prepare and print a list | Load the same selection on the phone. Compare preparation minutes, number of rows and unresolved identifiers. |
| At the kraal | Use the printed list during weighing or vaccination | Find and confirm a tag, capture the result once, correct the last entry and see what is outstanding. Compare time per head and errors, including interruptions. |
| That evening | Manually update the workbook | Reconcile missing, unexpected and duplicate records. Use a separate results sheet in the existing Excel process. Count retyped values, discrepancies and office minutes. |

**What is unknown.** Does a printed row contain a unique tag, and how are missing tags handled? Is the return destination a dated column, a new event row, or a different workbook? Who makes corrections? How often does weighing happen compared with vaccination? No time saving or willingness to pay has yet been established.

## What South African evidence changes

| Evidence | Design consequence to test |
| --- | --- |
| On [the Khumalos' farm](https://www.farmersweekly.co.za/animals/cattle/beef-production-achieving-a-top-herd-through-careful-veld-management/), grazing conditions influence camp moves. At weaning, the family discusses which animals to keep and sell. | Keep where cattle are now separate from the list chosen for a job. Let the owner take a shortlist into the discussion. A move tomorrow must preserve yesterday's work. |
| [A commercial recording example](https://www.farmersweekly.co.za/animals/cattle/performance-testing-for-the-commercial-farmer/) starts with the previous calving season's calves on a weaning list. [ARC scheme participants](https://www.arc.agric.za/arc-api/Pages/Rangelands%20and%20Nutrition/Beef%20Cattle%20Improvement%20Scheme/Participation--Requirements-.aspx) identify animals and record calves from birth. | Offer a season list when available. Let a farmer start with an existing sheet or no list at all. Scheme participation describes one workflow, with no assumption that every customer participates. |
| [RPO manual §4.3](https://rpo.co.za/wp-content/uploads/2025/10/RPO_Livestock-manual_2025_web.pdf#page=99) connects calving history, management conditions and weaning records to management decisions. [SA Stud Book](https://sastamboek.co.za/images/photos/Production-recording-logix-beef-2015.pdf#page=3) groups comparable animals by season and conditions. | Link calf, dam and event date when known. Keep the observed kilograms. When comparing, show age, sex, conditions and unknowns. Avoid ranking dams on raw kilograms or labelling our own calculation an official index. |
| [A Highveld operation](https://www.farmersweekly.co.za/animals/cattle/better-results-with-a-single-breed-herd-on-the-highveld/) retains replacement heifers and finishes cattle. Other farms may sell at weaning. | A grower with repeat weights may want a target date. A cow-calf seller may get more value from finding cows with incomplete calf outcomes. Ask which decision they made last season. |

[BenguFarm Mobile](https://bengufarm.co.za/index.php/mobile) already advertises field capture. [AgriWebb](https://help.agriwebb.com/en/articles/3547935-live-session-walkthrough-iam) already supports expected animals and exceptions. These product descriptions establish alternatives. Our bet to test is whether a farmer with a messy spreadsheet and a phone can finish a real job with less preparation and evening recapture.

## Three different starting points

| What is in hand? | What the phone can honestly say | What to avoid |
| --- | --- | --- |
| A confirmed list of individual animals | 99 of 100 expected animals recorded. Show the missing tag and one extra separately. | Letting the extra cancel the missing animal. |
| A target of 100 head | 100 distinct identified animals recorded against a target of 100. Identity coverage unknown. | Inferring which animal is absent, or equating an anonymous tally with distinct IDs. |
| No reliable list | Show records, repeats and unresolved tags. Offer a reviewable list for next time. | Creating an animal for every unrecognised mark, or reporting zero missing. |

A camp is a location. A work list is the set chosen for this job. A comparison group describes which animals can fairly be compared. Keep these independent even if all three happen to coincide today.

## First five minutes on a phone

1. **Resume or start.** Offer the unfinished job first. Choose Weigh and farm once. Confirm the list, its date and whether it is available on this device. A failed load keeps a retry visible. Never silently use every row on screen.
2. **At the crush.** Someone calls out “seventeen”. Try 17, 0017 and B-17. Show exact tags first and keep close matches visible. Confirm identity using colour, group or another detail. If uncertain, put the reading aside for review. A second person can call out the weight or one operator can do both.
3. **Save and continue.** Show last weight and date. Enter 348.5 kg, save, clear the animal and offer Correct last. A repeat reading needs confirmation. A device should only report local success after a durable write. A later reader or scale should fill the same fields.
4. **Before opening the gate.** Show missing tags, skips with reasons, unexpected animals and conflicting records. Label device-only results and unsent changes. A missing reading is a prompt to check, never proof of loss or theft.
5. **Back at the office.** The same record should open from the phone or a wide table. Export the farmer's columns with tags preserved as text. Ask them to use the result in their usual spreadsheet without typing again.

**Try to break it.** Start with 100 named animals. Weigh 92, skip three deliberately and leave five unseen. Five of the 92 readings are waiting to upload. Retry a save, reweigh one calf and observe a visitor. The expected list still totals 92 + 3 + 5. Show the visitor separately. Count pending events separately because one animal can have several. A skip and a weight for the same expected animal go to review once. A rejected event alone cannot complete the job.

## What to build in which order

| Trial | Smallest useful result | When to change course |
| --- | --- | --- |
| 1. Find and confirm | Start with the selected camp. Pull up the correct animal without typing its full tag. | If users routinely lack location, try an explicit whole-farm lookup showing camp beside each match. Never silently widen scope. |
| 2. Finish one job | Weigh a small group and resolve exceptions before release. Reuse the result in Excel. | If the recurring pain is moving groups, try “move these animals except these tags”, confirm both camp counts and preserve the history. If tags are rarely read, test group counts first. |
| 3. Cow and calf | Capture a birth with dam, date and provisional calf reference. Resolve tag later. At weaning show linked calves, deliberate exceptions and gaps. | If growing purchased cattle dominates, start with arrival groups and repeat weights instead. |
| 4. Make a decision | For breeders show which dams still need an outcome checked. For growers show animals near a chosen target with dates, assumptions and stale data visible. | Require repeat dated weights before growth projections. Hide unsupported dates, back-test against later readings and ask what action a date changes. |

For a breeder, try **“Which cows need following up?”** With 40 known exposed cows and 35 linked calf outcomes, show five records to investigate. Offer the 35 and the five by tag. The five could include data gaps. Do not label them infertile or calculate a weaning rate from incomplete outcomes.

## What exists in this draft

- [Tag search](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/tag_lookup.dart) works on the existing validated camp response. [Widget tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/herd_workspace_test.dart) exercise selection, duplicate tags, camp changes and read counts. The initial product read still needs connectivity. Verify pagination, large herds, small screens and field legibility before relying on full coverage.
- [Reconciliation](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/kraal_check.dart) is an isolated calculation with [synthetic cases](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/kraal_check_test.dart). It receives current validated observations by ID and a frozen optional list. It has no capture screen, authorisation layer, headcount-only counter, correction store or upload queue. It cannot determine whether another device has finished.
- Everything else above is proposed. The preview stays unchanged. See the [application architecture draft](../architecture/overview.md).

## Learn from a real job

Ask a cow-calf seller, a farmer retaining weaners and a person actually recording at the crush to demonstrate their last job privately. Include different people if the owner and recorder are different. Get permission before observing. Keep real sheets and names out of this repository.

1. “Take me through yesterday's work. Who wrote what, and when did it get typed again?” Ask to see the starting list before showing a design.
2. “What did you do about the last unreadable tag, animal in the wrong camp or correction? How did you know you were done?”
3. “Which decision did this sheet change? What did you still have to do after supper?” Ask about the last move and birth as well as weighing.
4. Compare the existing method and a short phone rehearsal with the same synthetic cases, swapping order between operators. Record preparation time, time per animal, interruptions, wrong links, missed exceptions, later typing and what language the operator uses. Include one repeat and one visitor.
5. Stop on any silent wrong-animal save. Advance only when the operator catches the planted exceptions unaided, total preparation plus recording plus cleanup is lower and someone names a next job to try. If nobody uses an individual list, test the count or movement workflow before expanding weighing.

Log one anonymous row per rehearsal with operation type, role, list source, job frequency, baseline and trial minutes by phase, exceptions found, corrections, next decision and willingness to repeat. Separate what was observed from what someone said they might do.
