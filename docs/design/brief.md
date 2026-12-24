---
title: Alpha v1.0.0 on one phone
summary: Walk through two similar tags, one offline restart and a workbook that distinguishes a dose from a skip.
status: draft
share: true
updated: 2026-12-22
---

# One pass at the crush

**Agreed on 21 December 2026.** Gerrit chose the core recording experience for Alpha. After saving 348.5 kg, stay on **0017**. Show vaccination as **Outstanding** and offer **Next animal**. The operator decides whether to open vaccination or leave it outstanding. A later visit must preserve the saved weight.

**For review.** The return to the same summary on reopening, second weight and skip example below are proposed details. The [clickable study](mockups/alpha-session.html) covers the Alpha recording flow. Open the file locally in a browser. It stores fictional entries in this browser, simulates restarting and previews workbook rows. Reset study clears only those entries. The Flutter app is the place to verify persistence and the real Excel file. The [existing preview](mockups/README.md) stays separate.

## Simple look

**Newer direction.** On 23 December 2026 Gerrit saved [the StockMan design](mockups/stockman-design/README.md) after five rounds. It replaces the look in this section. The agreed behaviour in the rest of this brief still counts, and the design page lists where the two differ.

**Asked for by Gerrit on 22 December 2026.** He wants the plain header he coded in the original app and less wording, placed so that a farmer can follow the screens without hint text. A first version removed too much. His words: "now it is not at all evident as to what is happening on the screens". **The second version in the [study](mockups/alpha-session.html) is for his review.** It changes how the agreed flow looks, not what it records. Where wording or a control elsewhere in this brief differs, the study shows the newer proposal. The app keeps the earlier look until he approves a build.

**The test for every screen.** Someone who sees one screen on its own can say what to do, where they are, how far they are and what happens next. Cut a word only if the screen still passes.

| Question | Where the answer sits | Example |
| --- | --- | --- |
| What am I doing? | Title | **Choose cattle**, **Record 0017**, **Check and finish** |
| Where, and how far? | One small line under the title | Ridge · Step 2 of 3, or Bonsmara cow · 1 of 2 jobs done |
| What is this part? | A short heading above each group | Activities, Vaccine bottle, Still to do · 2 |
| What happens next? | The main button | **Next: check 2 cattle**, **Save 348.5 kg for 0017** |

**Header.** The reference is `home_page.dart` with `app_theme.dart` and `text_theme.dart` on the old `dev` branch. It has the page's own cream colour (#EFE1CB), with no band, logo or line. The title sits left in the phone's plain font, 25 px bold in dark green (#354422). Home says **StockMan**. Every other page has a back arrow, a title that names the task and the small line under it. An animal's page also shows its tag colour. The right side holds at most one action, in words such as **Select all**, or three dots for More. The app's green bar with five icons at the bottom stays as it is. The study does not draw it.

**Rules for every screen.**

1. **Name the task, never only the place.** "Ridge" alone does not say whether to choose, check or record.
2. **Head every group of items** with one to three words. A list, bar or number never stands without a label.
3. **Leave out sentences that explain how to use the screen.** Change the order, name or button instead.
4. **One main button.** It names the exact record or the next step. While it cannot be used, it names what is missing, such as **Enter the weight** or **Choose a reason**.
5. **The whole row is the button.** An arrow shows that it opens. An open session also says **Continue**.
6. **Symbols go with words.** A green tick is done, an amber dash is skipped and an empty circle is still to do, always beside the value or activity name. A skipped animal is never counted as done. Give every icon a spoken label for screen readers.
7. **Keep the tag search in view** on the cattle list, because that is the first thing to do there.
8. **Rare actions go under More:** edit activities, export without finishing and discard.
9. **Warnings appear only when something is wrong,** in one or two short sentences.
10. **Keep touch targets at least 48 px high** and let empty space stay empty.

**Words that stay, because they prevent mistakes.** The exact value and tag on Save. Product, batch and expiry date in large type before Start and before each dose. The tick that they match the bottle. A dose's own step. Reasons for skips and corrections. Not saved. What discarding deletes. That results cannot change after finishing.

**What moved.**

| Before | Now |
| --- | --- |
| Only outstanding filter | The list already puts cattle still to do first, under their own heading. |
| Review page, then Finish page | The list shows every result. **Next: check and finish** appears once nothing is left and opens one page. |
| Session card with start time, number, bottle and last result | Camp, activities, progress and Continue. The start time appears only when two open sessions share a camp. |
| Bottle details on the Vaccinate row | The dose step shows the bottle in large type. |
| Reason dropdowns | Two buttons side by side, one tap fewer. |
| What will change card in Edit activities | A short note on the row it affects, such as "1 finished animal to do again". |
| A result page after each export | A tick and time on the Print, Excel or Word row. A failure shows above the rows. |

Across 15 matching screens the words went from about 790 to 300 in the first version and 420 in this one. This was counted in the study with sample data. Fewer words is not the goal. Whether a farmer understands each screen still needs a farmer: show one screen at a time and ask what it is for.

## Contextual Home

**Decisions · 21 December 2026.** Gerrit chose a farm overview when nothing is open and priority for saved sessions when work is in progress. If several are open, show a short list with camp, activity and progress, most recently used first. The farmer chooses which session to enter. Keep **Start new session** available. The details below are proposals to try in the [local study](mockups/alpha-session.html).

| On opening Home | What the farmer sees | Primary action |
| --- | --- | --- |
| No open work | Farm, cattle count, camps and access to the herd. Show finished sessions separately when available. | **Start new session** or choose a camp to preselect it. |
| One open session | Camp, activities, start time, short session reference, progress and last saved result. | **Resume session** goes straight to its saved list. |
| Several open | Up to three cards ordered by last use, with **View all** for the remainder. Show the farm identity even if camps share a name. | Tap Resume on the intended card. Never open the newest automatically. |
| All jobs resolved, session unlocked | **Review results** remains on Home until the operator explicitly finishes. | Preview the workbook, handle any issues and confirm locking separately. |
| Finished | Read-only results under **Finished sessions**. | Inspect or export again. Finished work never receives new entries. |
| Still loading or a read failed | Show a loading state or **Retry**. Never infer an empty herd or no sessions from a failed read. | Keep verified local work accessible when only the live herd lookup fails. |

Show both cattle and job counts. After the first save for 0017, the two-animal session reads **0 of 2 cattle finished · 1/4 jobs**. Both animals still have something to do. Counts describe progress, never the number of vaccinations. A reasoned skip resolves one job without increasing the dose count. Show skips separately in review.

### Choosing activities

**Decided with Gerrit · 21 December 2026.** A session combines the activities the farmer chooses. **Changed by Gerrit on 22 December 2026:** sorting is not necessary. The app uses one fixed order. The animal page adapts to that selection. Farmers can also create a custom activity with several fields on one form, then use it alone or alongside built-in activities. The controls, field types and example below are proposals in the [local study](mockups/alpha-session.html).

**Plan once.** Tap a card to choose it and tap again to remove it. Cards never move. The agreed fixed order is Weigh, Check ear tags, custom activities, then Vaccinate, so the open checks sit together and a dose comes last. **Create custom activity** adds a named form to this plan and makes it available for future plans. Give fields distinct labels, put them in work order and mark required answers. Try a choice, number with a unit, confirmation or note. Keep field setup out of the recording flow.

| Example | What opens for 0017 | What one save records |
| --- | --- | --- |
| 1. Weigh | Weight entry and tag readback | 348.5 kg |
| 2. Inspect hooves | Condition (required, OK or Recheck), Which hoof? (optional choice), Observation (optional note) | Recheck · Front left · Check again tomorrow |
| 3. Vaccinate | Product, batch and expiry date from setup, explicit confirmation for this animal | One dose of Sample, batch 007 |

**Record on one animal.** Gerrit chose the job list first on 21 December 2026. Picking an animal always shows its jobs before any entry form. Show only the chosen activities, in order, each with its own status. Open any outstanding activity. Check required fields before enabling Save. Save the whole form together and return to the same tag. Leave optional blanks empty. A reasoned skip applies to the whole activity. Never infer a dose from a form, its name or a previous animal. **Next animal** leaves open work outstanding.

**Count each activity once per animal.** Two cattle with these three activities have six jobs. After the first two saves on 0017 the list shows **2/6 jobs** and **0 of 2 cattle finished**. Vaccination remains outstanding. The workbook preview shows one row per animal and activity with the labelled answers together. A skip counts as handled and remains distinguishable from a completed observation or dose.

**Reuse** starts a fresh plan in the chosen camp. Copy the activities, clear cattle and results, and require the product, batch and expiry date again for vaccination. **Resume** keeps the original forms, order, cattle, batch and results. A later change to a form must leave past sessions readable as recorded.

### Starting a new session

1. **Plan your session.** Choose the farm context and camp. Choose activities. For the A1–A8 rehearsal select Ridge, Weigh and Vaccinate, and type product Sample, batch 007 and a future expiry date. Leave custom checks out of that rehearsal. Require product, batch and expiry date whenever vaccination is included. A camp change clears the cattle selection and all three. Keep current Flutter activity templates and custom jobs available.
2. **Choose cattle.** Show the loaded count, colour, full tag and stable ID. The operator chooses the animals. Offer Select all with the count visible. A failed load offers retry. A verified empty camp cannot start a session.
3. **Check your list.** Confirm camp, activities, product and batch, exact tags and count. If any selected animal is already in an open session in this camp, offer to return to the open list or start separately. Compare stable IDs, never just tag text. Only the final Start creates a session. Disable it during the write. A failed write keeps the draft for retry. Back allows edits. Cancel discards only the unsaved setup.

### Continuing a session

**Pause** returns Home with every confirmed save intact. **Resume** loads the same session ID, roster, job definitions, product and batch directly from this user's local journal. Never reload the current camp as a substitute, even when online. Return to the saved list with the last saved tag visible, search and an **Only outstanding** filter. Selecting the animal again is deliberate. Livestock may have moved while the operator was away. Never assume the next animal or pre-confirm a treatment. On 0017 show the saved weight, outstanding vaccination and Next animal.

**Most recently used** means successfully started, resumed or saved. Viewing Home, searching the herd or a failed write must not reorder sessions. The displayed start time stays fixed. Persist the order on this device per user and farm. Fall back to latest saved activity, then start time and stable ID if recency metadata is unavailable. A session switch must not copy results. Closing or changing users clears the previous user's visible context before loading another journal.

### Design boundary and implementation gap

The existing [first tab](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/Pages/main_page.dart) opens [My herd](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_workspace.dart). Keep that entry point and the existing Activities tab. The [Activities screen](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/Pages/Activities/activities_page.dart) currently opens the journal, starts sessions and resumes them. [ActivityBook](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/activity_book.dart) exposes reverse creation order. That differs from last use. Give both tabs one user-scoped owner for the book, routing and recency. Keep recency separate from cattle events. Reuse [setup](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/setup.dart) and the existing recorder. Avoid a second journal reader with independent state or a new backend dependency.

The HTML study models one fictional farm and two camps. It uses prepared local lists, a local form library and sample batches. Its restart button reloads browser storage. **Try two open sessions** seeds a clean study only. Resume Valley, pause, then restart. Valley should precede Ridge and both lists should retain their own entries. Reset the study to rehearse a fresh start. Before any Flutter work, decide whether to include the [Home implementation proposal](../../tasks/2026-12-21-home-session-entry.md) under the existing A1 and A5 checks. It is outside the current work list.

## What the operator sees

Use StockMan's existing Herdbook colours, cream cards, bold tag numbers and large, thumb-reachable actions. Keep one animal in focus. Use text alongside colour. Keep the weight, unit and full tag readable when the keypad is visible. Use the existing Activities navigation and local journal. Gerrit chose contextual Home on 21 December 2026. Show the farm overview when there is no open session, and give saved work priority when there is. Keep sign-in unchanged.

| Moment | What should happen |
| --- | --- |
| Prepare | Open StockMan Demo as Johan. In the proposed Home flow choose Start new session. In the existing Flutter Demo use Activities. Choose Weigh, then Vaccinate. Use fictional product **Sample** and text batch **007**. Load Sample Farm / Ridge. Select only **0017** and **17** from the four cattle. Verify the list before starting. |
| Identify | Search for **17**. The exact match comes first. Deliberately choose **0017**, the blue-tagged Bonsmara cow. **17** is a yellow-tagged Angus heifer. Display the group or animal ID when needed to distinguish matches. Selecting a row writes nothing. |
| Weigh | Open Weigh on 0017. Accept 348,5 or 348.5. For a valid value show **Save 348.5 kg for 0017**. Blank, zero or invalid input removes the previous readback and prevents saving. Keep the keyboard and input usable on failure. |
| Save | Disable duplicate writes while saving. After the local write succeeds show **348.5 kg · Saved on this device** and **Vaccination · Outstanding**. Offer **Open vaccination** and **Next animal**. Neither action records a treatment. A second tap at the Save position must never confirm a dose. |
| Interrupt | Close the app after the weight and reopen offline as the same Demo user. Resume the saved session. Find **0017** again and check the saved kg and open vaccination. Do not start a fresh session. |
| Move on | Choose **Next animal** to return to the list. Select **17**, weigh it at **312 kg** and skip vaccination with reason **Needs review**. The skip must remain distinct from a dose. |
| Finish | Return to **0017**. Open vaccination, check **Sample · 007** and explicitly confirm once. Reopen. Review the counts and export an Excel copy before locking anything. |

**Why pause on the tag?** Opening the next confirmation automatically saves a tap but puts a different action in reach of a repeated tap. Returning straight to the list hides the remaining job. The chosen summary keeps both choices visible. Do not show “All activities accounted for” just because no form is open.

### Recording screens agreed

**Decided with Gerrit · 21 and 22 December 2026** after trying the revised study.

- **Job list first.** Picking an animal shows its jobs. Selecting never records anything.
- **Save above the keypad.** Keep the tag, value and Save in the upper half of the phone while weighing. The keypad height still needs a check on the test phone.
- **Mark every job.** Show a green tick with Weighed or Vaccinated, an amber dash with the reason for a skip and an empty circle while outstanding. Use the words as well as the colours, in the cattle list and session review. The animal's own list uses the same marks.
- **Outstanding cattle first.** List finished cattle below. A search still puts the exact tag first. The workbook keeps the confirmed roster order.
- **Three setup steps.** Keep the final check for a wrong batch or animal. Keep the button to continue in view.
- **One name for closing.** Use Finish session throughout. Say Confirm 1 dose for 0017 and Record skip for 17.

**Checks already open · agreed with Gerrit on 22 December 2026** to cut the taps. Picking an animal shows its job list with weighing, choices and custom forms ready to fill in, each with its own Save. A dose keeps its separate step. See [the tap counts and the agreed rules](../features/verification.md#balancing-speed-and-correctness).

- A typed value stays while another job is saved. It never follows the next animal. Leaving with an unsaved value asks first.
- A saved job keeps its place on the page and shows the result in large type. The next Save cannot slide under the same finger.
- Weighing is ready to type on a first visit when it is the first job.

### When something goes wrong or changes

**Agreed with Gerrit on 22 December 2026.** Try the screens in the [local study](mockups/alpha-session.html).

**His rule for a changed session.** Everything recorded stays available in a session after its settings change. Data that was replaced or removed may only go when the session is discarded or finished.

| Moment | Agreed behaviour |
| --- | --- |
| Correct a result | **Correct** on each saved job shows the saved value, takes the new one and asks why. The animal page then shows both, for example 348.5 kg, was 9999 kg. A dose confirmed by mistake becomes a skip with its reason. |
| Do a skipped job later | **Do now** on a skipped job records it. The skip stays in the history. |
| A save fails | Stay on the page with the entry intact. Say **Not saved** beside the button. Opening saved work never depends on a new save. |
| Skipped jobs | Keep them apart from finished cattle in the list, the progress bar and the counts. |
| Vaccine bottle | Copy the product, batch and expiry date from the bottle. Read them back in large type before Start and require one tick that they were compared. Any change clears the tick. |
| Print or export | **Gerrit asked for this on 22 December 2026.** Finishing leads, with printing, Excel and Word offered right after it. Print and Word share one page with a row per animal. Excel has a row per animal and activity. Open the phone's own print or save window and say clearly whether it worked, was cancelled or failed. Number each file. A small **Export without finishing** stays for a backup and for the two-snapshot rehearsal. |
| Saved | Show **Saved on this device** and the time on every saved job. |
| Phone Back | Go up one step. Ask first when something typed is not saved. |
| Edit activities | Add or remove activities in an open session and see what will change before saving. A new activity applies to every animal, including finished ones. Removing one keeps its results in the session. **Put back** restores it. The bottle details can change only while no dose has been recorded. |
| Finish | The main button once nothing is outstanding. Until then the main button leads back to the outstanding cattle. **Decided by Gerrit, 22 December 2026.** When a removed activity still has results, show them and ask for each activity whether to keep or discard them. He wants to protect a farmer who removes an activity and later finds it was important. |
| Discard session | Show how many results will be deleted, offer an export first and make keeping the session the main button. |

**Expiry date.** Gerrit agreed on 22 December 2026 to record it with the product and batch. South Africa's July 2026 foot-and-mouth rules count it as part of a vaccination history, as the [activity list](../research/livestock-activities.md) explains. Enter month and year, and the day only when the bottle prints one. Show the date before each dose and in every export. An older session without a date says **Not recorded**.

**Expired bottle.** Agreed with Gerrit on 22 December 2026: warn and still allow the dose. A date without a day lasts to the end of that month. After it, warn before Start and before each dose, and suggest checking with the vet. Do not block, because the record must show what was really given. Exports then say **Expired when used**.

**Not designed here.** Changing the cattle or camp of an open session, and a second bottle after the first dose.

**Gap in the app.** Flutter already keeps a correction with its reason and exports through the phone's save window. It fixes a session's activities at the start and has no way to edit or discard a session. It exports Excel only and has no expiry date. **Agreed on 22 December 2026:** test Alpha with Excel, and add printing and Word straight after it. The expiry date belongs to the [field MVP](../plans/stages/2-field-mvp/field-mvp.md), so checks A7 and A8 stay as they are.

The [build list](../plans/stages/1-alpha/build-list.md) says which of these screens the Flutter app has.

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
| A1–A2 · setup and identity | [Demo seed](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/demo/demo_data.dart), [roster selection](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/setup.dart) and [exact-first search](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/tag_lookup.dart) already support this case. | Verify the selected subset and both tags on the actual Demo phone. |
| A3–A4 · safe weight entry | [The form](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/session_view.dart) includes the tag but omits the kg on Save. It opens the first unfinished job as soon as an animal is picked, where the design shows the job list. After writing it calls `choose(next())`, opening the next available job. [The model](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/activity_book.dart) already parses decimal commas and points. | [Pending UI task](../../tasks/2026-12-21-weight-confirmation.md). Reuse the parser. Show the exact value and keep the operator on the same animal with both choices. Test rapid taps, busy and failed writes. |
| A5–A8 · restart through export | The [journal](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/journal.dart), [job records](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/activity_book.dart) and [workbook](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/workbook.dart) exist. The [older export test](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/activity_export_test.dart) uses a correction and reverses which animal gets the dose. | [Pending regression test](../../tasks/2026-12-21-restart-export-proof.md). Verify both snapshots of this exact case without replacing the older test. Report a reproducible failure before proposing a repair. |

**Design exit.** Settle A1–A8, the screens Alpha includes and the Home scope decision with Gerrit. Then write the [code design](../development/code-design-template.md) and cut the tasks from both. The two in-scope proposals predate the agreed screens and need rewriting. One “Build it” from Gerrit covers the design, code design and tasks. Preserve project prerequisites. Leave automated suspicious-weight thresholds, farm accounts, sync and broader herd features outside these tasks.

**Build exit.** Integrate only authorised work with focused tests. Stop at READY FOR TEST. Hand over one Demo commit, build identity, installation steps and known limitations. **Test exit.** Run the [release rehearsal](../plans/release-stages.md) on that candidate and record each result in the [scorecard](../plans/release.json). Stop for Gerrit and Ignus to review. Do not expand the checklist to absorb new ideas.
