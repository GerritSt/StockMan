---
title: Alpha v1.0.0 on one phone
summary: Walk through two similar tags, one offline restart and a workbook that distinguishes a dose from a skip.
status: draft
share: true
updated: 2026-12-21
---

# One pass at the crush

**Agreed on 21 December 2026.** Gerrit chose the core recording experience for Alpha. After saving 348.5 kg, stay on **0017**. Show vaccination as **Outstanding** and offer **Next animal**. The operator decides whether to open vaccination or leave it outstanding. A later visit must preserve the saved weight.

**For review.** The wording, layout, return to the same summary on reopening, second weight and skip example below are proposed details. The [clickable study](mockups/alpha-session.html) covers the Alpha recording flow. Open the file locally in a browser. It stores fictional entries in this browser, simulates restarting and previews workbook rows. Reset study clears only those entries. The Flutter app is the place to verify persistence and the real Excel file. The [existing preview](mockups/README.md) stays separate.

## What the operator sees

Use StockMan's existing Herdbook colours, cream cards, bold tag numbers and large, thumb-reachable actions. Keep one animal in focus. Use text alongside colour. Keep the weight, unit and full tag readable when the keypad is visible. Use the existing Activities navigation and local journal. Gerrit chose contextual Home on 21 December 2026. Show the farm overview when there is no open session, and give saved work priority when there is. Keep sign-in unchanged.

| Moment | What should happen |
| --- | --- |
| Prepare | Open StockMan Demo as Johan. In Activities choose Weigh, then Vaccinate. Use fictional product **Sample** and text batch **007**. Load Sample Farm / Ridge. Select only **0017** and **17** from the four cattle. Verify the list before starting. |
| Identify | Search for **17**. The exact match comes first. Deliberately choose **0017**, the blue-tagged Bonsmara cow. **17** is a yellow-tagged Angus heifer. Display the group or animal ID when needed to distinguish matches. Selecting a row writes nothing. |
| Weigh | Accept 348,5 or 348.5. For a valid value show **Save 348.5 kg for 0017**. Blank, zero or invalid input removes the previous readback and prevents saving. Keep the keyboard and input usable on failure. |
| Save | Disable duplicate writes while saving. After the local write succeeds show **348.5 kg · Saved on this device** and **Vaccination · Outstanding**. Offer **Open vaccination** and **Next animal**. Neither action records a treatment. A second tap at the Save position must never confirm a dose. |
| Interrupt | Close the app after the weight and reopen offline as the same Demo user. Resume the saved session. Find **0017** again and check the saved kg and open vaccination. Do not start a fresh session. |
| Move on | Choose **Next animal** to return to the list. Select **17**, weigh it at **312 kg** and skip vaccination with reason **Needs review**. The skip must remain distinct from a dose. |
| Finish | Return to **0017**. Open vaccination, check **Sample · 007** and explicitly confirm once. Reopen. Review the counts and export an Excel copy before locking anything. |

**Why pause on the tag?** Opening the next confirmation automatically saves a tap but puts a different action in reach of a repeated tap. Returning straight to the list hides the remaining job. The chosen summary keeps both choices visible. Do not show “All activities accounted for” just because no form is open.

## Known answers for one rehearsal

Use a fresh two-animal list. Keep the confirmed roster order and configured job order, even after searching. View the Activities worksheet. These are the expected logical rows for the sample order.

| Tag as text | Activity | Before confirming 0017 | Final result |
| --- | --- | --- | --- |
| 0017 | Weigh | 348.5 kg | Done · numeric 348.5 kg |
| 0017 | Vaccinate | Outstanding, no batch | Done · Sample · text batch 007 |
| 17 | Weigh | 312 kg | Done · numeric 312 kg |
| 17 | Vaccinate | Skipped · Needs review | Skipped · Needs review, no batch |

The first comparison is after processing 17. Before that, immediately after the restart, only one weight is saved. Two animals still need attention. The final count is **two weights, one confirmed dose, one reasoned skip and zero animals outstanding**. Keep the earlier export intact. A skip completes the decision for that job without increasing the confirmed dose count.

## What remains before the phone test

The findings below come from reading the Flutter source and existing tests at [8806fe7](https://github.com/GerritSt/StockMan/tree/8806fe7). None counts as a pass on an Alpha candidate.

| Checks | Present in the app | Remaining evidence or change |
| --- | --- | --- |
| A1–A2 · setup and identity | [Demo seed](../../stockman/lib/src/demo/demo_data.dart), [roster selection](../../stockman/lib/src/features/activities/setup.dart) and [exact-first search](../../stockman/lib/src/herd/tag_lookup.dart) already support this case. | Verify the selected subset and both tags on the actual Demo phone. |
| A3–A4 · safe weight entry | [The form](../../stockman/lib/src/features/activities/session_view.dart) includes the tag but omits the kg on Save. After writing it calls `choose(next())`, opening the next available job. [The model](../../stockman/lib/src/features/activities/activity_book.dart) already parses decimal commas and points. | [Pending UI task](../../tasks/2026-12-21-weight-confirmation.md). Reuse the parser. Show the exact value and keep the operator on the same animal with both choices. Test rapid taps, busy and failed writes. |
| A5–A8 · restart through export | The [journal](../../stockman/lib/src/features/activities/journal.dart), [job records](../../stockman/lib/src/features/activities/activity_book.dart) and [workbook](../../stockman/lib/src/features/activities/workbook.dart) exist. The [older export test](../../stockman/test/activity_export_test.dart) uses a correction and reverses which animal gets the dose. | [Pending regression test](../../tasks/2026-12-21-restart-export-proof.md). Verify both snapshots of this exact case without replacing the older test. Report a reproducible failure before proposing a repair. |

**Design exit.** Review this study, A1–A8 and the two task scopes with Gerrit. Implementation needs his explicit approval. Preserve project prerequisites. Leave automated suspicious-weight thresholds, farm accounts, sync and broader herd features outside these tasks. The two proposals have separate file ownership and can proceed in parallel after approval.

**Development exit.** Integrate only authorised work with focused tests. Stop at READY FOR TESTING. Hand over one Demo commit, build identity, installation steps and known limitations. **Testing exit.** Run the [release rehearsal](../plans/release-stages.md) on that candidate and record each result in the [scorecard](../plans/release.json). Stop for Gerrit and Ignus to review. Do not expand the checklist to absorb new ideas.
