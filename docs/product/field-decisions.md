---
title: From a day in the kraal to a herd decision
summary: Review how a short phone workflow can support detailed management and a credible target-weight estimate.
status: draft
share: true
updated: 2026-12-19
---

# From a day in the kraal to a herd decision

**Review question for Gerrit and Ignus**  
Could a worker finish the job without opening a report, and could the farmer explain every number in that report without typing the records again?

Start with a commercial beef herd. Weighing gives us a concrete example to debate. Compare it with moving cattle and recording treatments before choosing the pilot. All numbers here are invented.

## Can we remove the evening typing?

On one farm, a cattle list goes from Excel to paper for weighing or vaccinations and back into Excel manually in the evening. Use the [farm workflow research](../research/kraal-workflows.md) to test a complete return trip. The following is a proposed rehearsal using invented data. Spreadsheet import, offline capture and export are still to be built.

1. **Before leaving.** On the phone or web, choose a copy of the list and preview the tag column as text. Keep the original file untouched. Confirm the farm, job, date and column mapping. Show exact, ambiguous and unknown matches separately. Confirm the expected animals before leaving signal range.
2. **During work.** Select Weigh once and enter kilograms per confirmed animal. Vaccinate can run as another job in the [same session or a separate pass](../features/activities.md). Record shared product and batch details once if applicable, then explicitly confirm each animal done. A blank row means unknown. A skipped row needs a reason. Never turn an expected list into an automatic claim that every animal received a vaccination.
3. **Before release.** Check omissions, unexpected animals, conflicting entries and pending uploads. With a verified tag list, 99 expected animals and one visitor still leave one missing. With only a headcount show variance. With no list show recorded animals only.
4. **At the computer.** Preview a separate results sheet in source order with text tags, job date, recorded values, exceptions and a stable reference for each event. Test updating a copy of the real layout without retyping results. A repeat export must be recognisable, and a late correction must remain traceable. Avoid writing over the original workbook or its formulas. No automatic Excel integration is assumed.

### Try these rows

| Tag on sheet | Weighing job | Separate vaccination job | Expected outcome |
| --- | --- | --- | --- |
| 0017 | 348.5 kg | Confirmed | Keep the leading zeros in Excel. |
| 17 | 311 kg, corrected to 313 kg | Skipped with a reason | Keep distinct from 0017. Export the corrected reading once. |
| A-4 | Blank | Blank | Show as unresolved until checked. |
| B-9 appears twice | Hold | Hold | Ask which animal the row refers to. Preserve both source rows for review. |

Measure preparation, field and office minutes separately, plus retyped values and incorrect matches. Success requires no silent wrong-animal matches, no retyping of accepted results and less total work. Ask to see a blank example of the printed columns and where a result goes in Excel. The farmer may add a dated column, append rows or update another sheet.

## A session at North Farm

**At the gate.** Choose North Farm, Ridge camp and Weigh once. Confirm the list of 100 calves from last season, which may differ from today's camp occupants. The phone shows the expected animals, the last successful update and whether the list is available offline. If the list has never loaded, explain what is missing. A failed download must never look like an empty camp.

**At the scale.** Find tag **0017**, confirm the animal and enter **348.5 kg**. Keep the farm, camp, date, unit and operator visible or available without asking again. Show the previous weight and date for a quick sanity check. One Save records the measurement on the device and prepares for the next animal. Offer Correct on the last entry. Leave notes, photos, breed and history out of the required path.

A scale could later supply the same value. If two tags match, a tag belongs elsewhere or a reading is unstable, pause and explain the choice. Never quietly create a new animal or attach the reading to the previous animal. Keep manual entry available.

**Before leaving.** Start with the missing animals and the records still on this phone.

| On this phone | Count | Tap to see or do |
| --- | ---: | --- |
| Expected | 100 | Original list for this session |
| Weighed | 92 | Distinct cattle with a valid reading, including five waiting to upload |
| Accounted for separately | 3 | Animals deliberately skipped, with reasons |
| Still missing | 5 | Names or tags to find before closing |
| Waiting to upload | 5 | Which of the 92 still need confirmation |

The first check is **92 + 3 + 5 = 100**. Pending uploads are already in the 92. A second measurement adds to history without increasing the cattle count. An unexpected animal gets a separate list. If another phone is offline, label the tally as partial and show the last update. Let people finish their own work, then reconcile the shared result before marking it complete.

## What should a farmer see?

| Starting point | First answer on a phone | Detail on demand | Next action |
| --- | --- | --- | --- |
| Today | Work left, exceptions and unsent changes | Sessions and affected tags, with reasons | Resume the job or retry |
| Herd | Where is 0017 and what happened last? | Tag changes, movements, weights, breeding, treatments and files | Record, correct or move |
| Record | Which job and which cattle? | Optional notes, source and effective time | Save once, continue |
| Insights | Which cattle need attention and why? | Named animals, trend, inputs, exclusions and last update | Open the list or plan a reweigh |

These are proposed entry points. Keep the preview available for comparison. Every action must be possible on a phone, including corrections, reviewing a calculation and managing access. The web layout can add side-by-side camps, keyboard entry, larger tables and exports. Keep the same terms, permissions and totals on both.

## A forecast worth explaining

**Observed.** Tag 0017 weighed 320.5 kg on 1 August and 348.5 kg on 29 August. These two weights establish a 28 kg gain in 28 days.

**Calculated.** Average daily gain over this interval was 1.0 kg per day. A farmer chooses a 380 kg target. The animal has 31.5 kg to go.

**Estimated.** If that rate continues, the first whole day at or above target is **30 September**, 32 days after 29 August. The screen should say “Around 30 September at the recent rate” and show the dates, formula, target and last update on tap. A slower 0.75 kg/day scenario gives 42 days, or 10 October. These are scenarios. Neither date promises a sale or predicts a price.

**When to withhold a date.** With one reliable reading, two readings on the same day, stale data, a disputed reading or no positive gain, say why an estimate is unavailable and offer a useful action. An animal already at target is marked “Reached” with the measurement date. A corrected reading must change the estimate and keep the original available for review.

For a group of 100, first show coverage. If only 70 have enough data and 24 of those are projected to reach target in a selected window, display **24 of 70 eligible · 30 need more data**. Let the farmer inspect all three lists. Never silently count the 30 as below target.

## Decisions and delivery order

1. **First useful release.** Find, capture, correct and reconcile one job. Identify missing animals only against a confirmed list. Always show the scope and age of the available records. Compare time per head, skipped animals and office re-entry with the last paper or Excel session.
2. **Management.** Add camp moves, group actions and movement history. Reconcile the head count after each action. Add treatments and breeding workflows in the order actual farmers need them.
3. **Analysis.** Start with measured growth and coverage. Trial the target-date estimate only after reviewing real weighing intervals, seasonality and errors. Compare estimates with later measurements before offering herd projections.
4. **Equipment.** Try one reader and one scale against the manual workflow. Measure wrong matches, time saved and recovery from a dropped connection.

For the mock-up review, try three interruptions. Enter 348.5 for the wrong tag, lose signal halfway through the camp, then explain why an animal has no target date. Note where the operator stopped or needed help. See the [field sheet](../design/feedback/field-review.md) and [pilot criteria](prd.md).

Choose which job happens often enough to lead, who can correct a mistake, whether two disconnected workers need a shared live tally and which decision a forecast would actually change.
