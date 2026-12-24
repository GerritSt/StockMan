---
title: Stage 2 · How the field MVP is tested
summary: Invented cattle first, then one week on the first farm, repairs, and other testers.
status: draft
share: true
updated: 2026-12-23
---

# How the field MVP is tested

**The order was set by Gerrit on 23 December 2026:** a week on the first farm, adjustments, then other testers. **Proposed.** The details. Each step must pass before the next.

**The first version for Ignus** has only a part of all this. Its fifteen checks are in [the test on 2 January](test-on-2-january.md).

| Step | Who and where | Cattle | What it proves |
| --- | --- | --- | --- |
| 1 · Safety | Founders, first on one phone, then at a desk with two | Invented | No record is lost, duplicated, wrong or visible to another farm. |
| 2 · Practice | Both people from the farm, with Gerrit watching | Invented | They can do the whole job together before it matters. |
| 3 · One week | The family on their farm. Gerrit is there on the first crush day only. | Real | A week of work matches the farm's own register. |
| 4 · Other testers | Two or three more farms, without us | Real | It works for people who did not help design it. |

## Step 1 · Safety with invented cattle

### One person, one phone

**These come first, on a real phone.** They are the eight Alpha checks. The computer tests found no failure, but nobody ran them on a phone. Run them as soon as sessions work in the new design, before a second phone joins. A local install is enough. Use Sample Farm, 0017 and 17, and the [known answers](../../../design/brief.md#known-answers-for-one-rehearsal).

| From Alpha | What must happen on the phone |
| --- | --- |
| A1 · Right list | The session holds the chosen invented cattle. No live record is touched. |
| A2 · Tags apart | 0017 and 17 stay two animals on the screen and in the workbook. |
| A3 · Weight once | Save shows 348.5 kg and 0017 above the real keypad. Two fast taps save one weight. |
| A4 · No dose by itself | A saved weight, a fast second tap or opening an animal never records a dose. |
| A5 · Restart without signal | Close the app from the recent apps, switch on airplane mode and reopen. The session continues with the weight there once. |
| A6 · What is left | 0017 shows its vaccination outstanding. The skip on 17 keeps its reason and never counts as a dose. |
| A7 · One dose | The right product and batch 007 show before confirming. After reopening there is exactly one dose. |
| A8 · Workbook | Excel files from before and after finishing match the known answers. The first file stays unchanged. |

**Only a phone can show these:**

- The real keypad does not cover Save, also with large text.
- The buttons work with gloves and with wet or dusty hands.
- The phone's own save window appears, and the file opens afterwards.
- A fast double tap on Finish never finishes the session.
- A fresh install works. An update keeps an open session. On 23 December 2026 one update installed over an older Demo on a phone that held no sessions, so this part is still open. An update that fails leaves the old app and its records as they were.
- The phone stops the app in the background, or its battery dies, and every saved record is still there.

Write down the phone, its Android version, the build and the date. Stop on a lost or wrong record.

### Two phones and all the jobs

Run the [seven trial stories](../../../product/prd.md) and the first four rows of the scorecard. Also test the following.

- **Access.** Log in, change a permission, remove a person and check that they lose access.
- **Interruption.** No signal, slow storage, a lost server reply and a rejected upload.
- **Vaccine expiry.** The date is recorded with product and batch and appears in the workbook.
- **Two people, one herd.** Use two phones with two sign-ins on one farm.
  - Record on both without signal, with different groups. Restart both. Reconnect one, then the other. Both phones and the server show every result once, with the right name.
  - Hand over a half-finished session in signal. The other phone shows the same work left and the first can no longer record in it. Try the same without signal and check that it is refused with a clear reason.
  - Put 0017 in two sessions without signal and confirm a dose on both. After reconnecting, both doses are kept and someone is asked to check.
  - Without signal, sell 0017 on one phone and give it another group on the other. Move Group 1 to two different camps. Put 17 in two different groups. Record the same birth on both. After reconnecting in either order, nothing is dropped, each case asks a person and the herd count matches the answers.
  - Remove one person. Their phone loses the herd once it connects, and their earlier results keep their name.
- **Installation.** Verify the package identity, signing and separate backend. Install, then update while work is still waiting to upload.
- **All 17 jobs.** Record each once. Every number of cattle matches a list kept on paper.
- **Cattle that come and go.** One birth, purchase, sale and death. Sold and dead animals leave the next list and keep their history. Loading the spreadsheet again neither brings them back nor removes the calf or the purchase.
- **Groups and camps.** Move Group 1 to another camp. Every animal in it shows the new camp, the other groups do not change and earlier weighings keep the old camp. Leave three behind by giving them another group first. Put two groups in one camp and check that the camp's total is their sum. Rename a group and check that its cattle, camp and history stay.
- **Quick start.** Bring in the first farm's kind of list with 100 invented cattle, some double tags, an empty tag, 0017 and 17, and one row that cannot be read. The app shows each problem before saving, the number matches, 0017 keeps its zeros and loading again adds no doubles. Undo the load once. Aim for 100 cattle from Excel in 10 minutes and 100 typed tags in 20, both without help. The [files to try](../../../research/onboarding-farm-data.md#what-a-real-excel-file-looks-like) include a messy one with Afrikaans headings.
- **First sorting.** Load 100 invented cattle without groups and sort them. Time it. Until the last one is sorted, the groups and **No group yet** add up to 100.
- **Statistics, when they are added.** With a small list whose answers are worked out by hand, every number matches, also after a correction, a sale and a missing weight. Tapping a number shows exactly those cattle.
- **Slaughter date.** A sale to an abattoir warns while a treatment's date is still running.

## Step 2 · Practice with the farmer

Use the [worked session](../../../product/field-decisions.md). Let the farmer go from list to workbook without prompting. Note every place they stop. Set the timing targets with them now. Then let the second person take over halfway and check the result on their own phone.

Watch who writes and when. If both need to record at the same moment, stop here and decide on one activity per person before the farm's week.

**Ignus knows the app.** He helped design it, so success in his hands says little about a new farmer. Judge how easy it is by the other person, who has not worked on it.

## Step 3 · One week on the farm

Choose a week with at least one day when the cattle come through the crush. Without one, the week says little, so move it.

| When | What happens |
| --- | --- |
| Before | Load the cattle list, [put the cattle into groups](field-mvp.md#putting-the-herd-into-groups-the-first-time), set the camp each group is in, and compare the count per group with the register. Agree who writes in the register. |
| Crush day | Record one full session. Gerrit watches and stays silent unless a record is at risk. |
| The other days | They use it for whatever happens. Each evening one of them sends a note, also when nothing went wrong. |
| Halfway | One update is sent while records wait to upload. |
| Last day | Compare every animal and result with the register, together. Ask what they still wrote on paper, and why. |

**A week will not contain all 17 jobs.** Nobody can plan a birth or a death. Practise the missing ones in the sample farm and do not count them as proven on real cattle.

| Check | Proposed pass condition |
| --- | --- |
| Nothing lost or wrong | No lost record, wrong animal or dose that nobody confirmed. |
| Matches the register | Same number of cattle, and every difference is explained. |
| Both used it | Each person recorded, and they handed over a session at least once. |
| Without signal | At least one session was recorded without signal and arrived later. |
| Nothing typed twice | The register was updated from StockMan's export. |
| They keep it | They choose to go on without being asked to do us a favour. |

**Then adjust.** Sort every note into three groups: repair before anyone else gets it, repair before Beta, or later. Send the repairs as an update to the same phones. The first farm keeps using the app.

## Step 4 · Other testers

Choose farms that differ from the first, for example in size or in who does the writing. Each does two sessions on different days, the second without help.

| Check | Proposed pass condition |
| --- | --- |
| Start alone | Each farm installs, signs up and brings in its cattle. At least one has no file and types its tags. Every request for help is noted. |
| Return | Every farm finishes a second session without a founder. |
| Accuracy | Both sessions match each farm's register. |
| Privacy | No farm can find, count or export another farm's cattle. |
| Updates | An update with waiting records loses nothing. |
| Leaving | One tester exports everything and deletes the account. |

## Field scorecard

Record each result against the build, phone and test date. All checks below are pending.

| Test | Proposed pass condition |
| --- | --- |
| A full headcount with errors | Expect 100 animals. Present 99 of them plus one unlisted visitor. Weigh all 99 and vaccinate 98. Identify the absent tag, visitor and one weighed animal still awaiting vaccination. Show 99 weights, 98 confirmed doses and no invented results. |
| Lose signal and restart | Force a stop after a confirmed save. Reopen offline, change a bottle, correct a weight, then retry a lost upload acknowledgement. All accepted events match exactly once, the old batch stays intact and a genuine repeat remains separate. |
| Lose a phone or change users | Restore acknowledged results on a replacement device. A different business sees nothing. Demonstrate what remains at risk before upload and how to use the fallback. |
| Feel fast | On the agreed test phone, aim for a returning launch under 2 seconds, page changes under 200 ms and local lookup and durable save each under 100 ms. Rehearse seven days offline under an agreed access policy. See [how to measure](../../../research/mobile-stack.md#what-makes-the-phone-feel-fast). |
| Finish without help, steps 3 and 4 | A farmer repeats the job unaided, with zero critical errors or retyping. Compare setup through evening corrections with the previous method. Aim for 30% less administrative time without slowing cattle handling. |

## Stop the trial if

A result lands on the wrong animal, a saved record is lost, a dose appears that nobody confirmed or another farm can see the records. Go back to the farm's register for that day.

Keep farm records, names and feedback in private notes. Back to [what the field MVP is](field-mvp.md).
