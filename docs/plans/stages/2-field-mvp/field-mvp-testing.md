---
title: Stage 2 · How the field MVP is tested
summary: Prove safety with invented cattle first, then watch one real session on one farm.
status: draft
share: true
updated: 2026-12-22
---

# How the field MVP is tested

**Proposed.** Test in three steps. Each must pass before the next, because the third uses real cattle.

| Step | Who and where | Cattle | What it proves |
| --- | --- | --- | --- |
| 1 · Safety | Founders, at a desk with two phones | Invented | No record is lost, duplicated, wrong or visible to another farm. |
| 2 · Practice | Both people from the farm, with Gerrit watching | Invented | They can do the whole job together before it matters. |
| 3 · Real day | Both people at the crush, with Gerrit present | Real | The result matches the farm's own register. |

## Step 1 · Safety with invented cattle

Run the [seven trial stories](../../../product/prd.md) and the first three rows of the scorecard. Also test the following.

- **Access.** Log in, change a permission, remove a person and check that they lose access.
- **Interruption.** No signal, slow storage, a lost server reply and a rejected upload.
- **Vaccine expiry.** The date is recorded with product and batch and appears in the workbook.
- **Two people, one herd.** Use two phones with two sign-ins on one farm.
  - Record on both without signal, in different camps. Restart both. Reconnect one, then the other. Both phones and the server show every result once, with the right name.
  - Hand over a half-finished session in signal. The other phone shows the same work left and the first can no longer record in it. Try the same without signal and check that it is refused with a clear reason.
  - Put 0017 in two sessions without signal and confirm a dose on both. After reconnecting, both doses are kept and someone is asked to check.
  - Without signal, sell 0017 on one phone and move it on the other. Move 17 to two different camps. Record the same birth on both. After reconnecting in either order, nothing is dropped, each case asks a person and the herd count matches the answers.
  - Remove one person. Their phone loses the herd once it connects, and their earlier results keep their name.
- **Installation.** Verify the package identity, signing and separate backend. Install, then update while work is still waiting to upload.

- **All 17 jobs.** Record each once. Every number of cattle matches a list kept on paper.
- **Cattle that come and go.** One birth, purchase, sale and death. Sold and dead animals leave the next list and keep their history. Loading the spreadsheet again neither brings them back nor removes the calf or the purchase.
- **Slaughter date.** A sale to an abattoir warns while a treatment's date is still running.

## Step 2 · Practice with the farmer

Use the [worked session](../../../product/field-decisions.md). Let the farmer go from list to workbook without prompting. Note every place they stop. Set the timing targets with them now. Then let the second person take over halfway and check the result on their own phone.

Watch who writes and when. If both need to record at the same moment, stop here and decide on one activity per person before the real day.

**Ignus knows the app.** He helped design it, so success in his hands says little about a new farmer. Judge how easy it is by the other person, who has not worked on it.

## Step 3 · One real day

Observe one complete session, from preparing the list to reconciling that evening. Keep the normal register going alongside it. Compare time at the crush, office minutes, omissions and corrections with the usual method. Ask the farmer to name the next job they would choose StockMan for. Record a refusal and its reason just as carefully.

## Field scorecard

Record each result against the build, phone and test date. All checks below are pending.

| Test | Proposed pass condition |
| --- | --- |
| A full headcount with errors | Expect 100 animals. Present 99 of them plus one unlisted visitor. Weigh all 99 and vaccinate 98. Identify the absent tag, visitor and one weighed animal still awaiting vaccination. Show 99 weights, 98 confirmed doses and no invented results. |
| Lose signal and restart | Force a stop after a confirmed save. Reopen offline, change a bottle, correct a weight, then retry a lost upload acknowledgement. All accepted events match exactly once, the old batch stays intact and a genuine repeat remains separate. |
| Lose a phone or change users | Restore acknowledged results on a replacement device. A different business sees nothing. Demonstrate what remains at risk before upload and how to use the fallback. |
| Feel fast | On the agreed test phone, aim for a returning launch under 2 seconds, page changes under 200 ms and local lookup and durable save each under 100 ms. Rehearse seven days offline under an agreed access policy. See [how to measure](../../../research/mobile-stack.md#what-makes-the-phone-feel-fast). |
| Finish without help | A farmer repeats the job unaided, with zero critical errors or retyping. Compare setup through evening corrections with the previous method. Aim for 30% less administrative time without slowing cattle handling. |

**To decide.** The last row asks for a farmer working unaided, while this stage is supervised and Beta is where farmers work without us. Suggested reading: here a founder is present and stays silent. In Beta no founder is there.

## Stop the trial if

A result lands on the wrong animal, a saved record is lost, a dose appears that nobody confirmed or another farm can see the records. Go back to the farm's register for that day.

Keep farm records, names and feedback in private notes. Back to [what the field MVP is](field-mvp.md).
