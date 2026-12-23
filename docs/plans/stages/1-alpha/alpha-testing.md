---
title: Stage 1 · How Alpha is tested
summary: The five-step rehearsal on one Demo phone and what to do when a step fails.
status: draft
share: true
updated: 2026-12-23
---

# How Alpha is tested

**Not run on a phone.** Gerrit ended Alpha on 23 December 2026. Use the [field MVP's first test](../2-field-mvp/field-mvp-testing.md#one-person-one-phone) instead. This page is kept as a record.

Gerrit and Ignus run one rehearsal on one Demo phone. The rehearsal steps were agreed on 21 December 2026. No build has been tested yet.

| | |
| --- | --- |
| **Testers** | Gerrit and Ignus |
| **Build** | One identified Demo build, installed locally |
| **Data** | Sample Farm, with invented cattle 0017 and 17 |
| **Known answers** | The [expected workbook](../../../design/brief.md#known-answers-for-one-rehearsal) |
| **Result** | Pass or fail for each of A1 to A8, with what was seen |

## First rehearsal

Use the [Alpha screen flow and expected workbook](../../../design/brief.md). The [Home design](../../../design/brief.md#contextual-home) proposes a shorter route to the same setup and saved session. Use Activities in the current Flutter Demo. The study is separate from the app. The Demo build remains the subject of all eight checks.

1. Note the exact Demo artifact, phone, OS and tester. Open Activities and choose **Start new session**. Pick Sample Farm / Ridge, Weigh and Vaccinate, with product Sample and batch 007. Choose 0017 and 17. Compare the product and batch on the last step and tick the box. Check the two text tags side by side.
2. Select 0017. Enter 348.5 kg. Check the exact tag and value on Save. Try a rapid second tap. Stay on 0017 with the saved kg, vaccination outstanding and Next animal available. Verify one weight and no dose.
3. Leave vaccination outstanding. Close the app, disconnect and reopen. Find 0017 and the saved weight. Show the remaining job. Use Next animal. Enter 312 kg for 17. Open its vaccination and skip it with the reason Needs review.
4. Use **Export without finishing** under Review session for the first workbook. Return to 0017. Open vaccination and confirm one Sample dose with batch 007. Reopen and check the result. Finish the session, export to a separate workbook, compare tag text, order, weight, dose, batch and skip against the known answers. Leave the original intact.
5. Record A1–A8 in order from the live scorecard. Note friction and how long it took. Record failed steps and stop on lost or incorrect records. A reasonable improvement that does not fail a check goes in [future opportunities](../../product-experience.md#nice-to-haves).

## Before the phone comes out

Run the full automated suite on the exact build, as the [release procedure](../../release-stages.md#release-stages-and-stop-rules) requires. The phone rehearsal belongs to the test phase.

## If a step fails

Stop on a lost or wrong record. Write down the steps that caused it and the check it breaks. A repair that only restores that check is approved in advance. Anything wider needs Gerrit. Then start again on a new build and repeat all eight checks.

Back to [what Alpha is](alpha.md).
