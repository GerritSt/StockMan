---
title: Stage 2 · The simple features still missing
summary: Which small features can still come before the test on 2 January, which need a design first, and what each one does.
status: draft
share: true
updated: 2026-12-25
---

# The simple features still missing

**Gerrit asked for this on 25 December 2026:** "we can also bring in simple things such weaning, branding, fixing details, account page etc. Identify these simple things that still needs designing and tasks... We can continue with improvements until 2 Jan". So weaning and branding move from after launch into the field MVP. Gerrit agreed the same day: "Yes I agree with the plan". The eight without a design [are built](../../../build-log/small-fixes.md). Round A is settled and [built](../../../build-log/fix-an-animal.md). [Round B](../../../design/mockups/2026-12-25-calves/README.md) is reviewed: the crush became [columns with all three jobs](../../../build-log/crush-jobs.md), and [weaning](../../../build-log/wean-calves.md) one list in two parts. Round C is [the account](../../../build-log/account-page.md) and [the file with all records](../../../build-log/records-out.md). **All of it is built since 25 December.**

## What "until 2 January" means

**The last feature goes in on Friday 1 January, in the evening.** On 2 January Gerrit walks through one fixed copy on two phones. A feature that comes in that morning would be in a copy that nobody tested.

| Day | What |
| --- | --- |
| 25 to 27 December | The small gaps without a design are closed. Drawings for A, then B, then C. |
| Until Wednesday 30 December | Gerrit picks. What is not picked by then follows after 4 January. |
| Friday 1 January, evening | Building stops. A new fixed copy is made and tested by a chat that built none of it. |
| Saturday 2 January | The walk with two phones. It got [ten steps more](test-on-2-january.md#the-simple-features). |
| Sunday 3 January | Repairs only |

The copy `mvp.6` stays as it is. Ignus gets that one if something new fails.

## 1 · Needs no design

A screen or a pattern that Gerrit agreed already covers these.

| | What | Today | Task |
| --- | --- | --- | --- |
| 1 | **Find an animal by its old tag** | 0014 became 140, and searching 0014 finds nothing | [Small gaps in the herd](../../../../tasks/2026-12-25-small-gaps-in-the-herd.md) |
| 2 | **Rename or remove a camp** | A group can, a camp can't | The same |
| 3 | **Undo no longer covers Add cattle,** and the list goes to the top after adding | Both are in the way for some seconds | The same |
| 4 | **Someone who came with Google and types a password** is told to use Google | "The email or password is wrong" | The same |
| 5 | **Check again at Inspect comes back under Needs attention** | It is saved, and nobody is reminded | [Watch over an animal](../../../../tasks/2026-12-25-watch-over-an-animal.md) |
| 6 | **A heifer that has calved becomes a cow** | She stays a heifer | The same |
| 7 | **A warning when an animal was sold and the other phone had treated it** | Only its history shows the slaughter date | The same |
| 8 | **The dose in Excel, Word and print** | They only say that it was given | [The dose in the files](../../../../tasks/2026-12-25-dose-in-the-files.md) |

## 2 · Needs a small design

Six pieces, drawn in three rounds. Each round gives three working versions with the same features and a different design, as the [design rules](../../../design/rules.md) ask.

| Round | Pieces |
| --- | --- |
| **A · The animal's card** | Fix an animal's details, and take back an earlier entry |
| **B · Calves** | Wean, and brand, castrate and dehorn |
| **C · Your account** | The account page, and take your records out |

**This is also the order.** If time runs short, C waits, and then the second piece of each round.

### Fix an animal's details

**Why first.** A wrong breed can't be corrected. A wrong tag colour can't either, because a new tag needs a new number. Kind, birth date and mother can't be added later, and a list from Excel often leaves them out.

- **The farmer** opens the card of 0017, taps its details, changes one or more, and sees old and new beside each other before saving.
- **Recorded:** what it was, what it is now, who and when. The history keeps both.
- **What can change:** kind, male or female, breed, birth date, mother, father and tag colour. The number changes with New tag, as today.
- **Where:** on the animal's card, where Breed stands now.
- **The app watches:** a mother is a cow or heifer, never the animal itself, and not younger than it.
- **For Gerrit:** may a foreman do this too? Suggested: yes, and a worker not.
- **For Ignus:** does the family know the exact birth day, or only the month or the year? Suggested: allow all three. That is a small change in what is saved.

[Task](../../../../tasks/2026-12-25-fix-animal-details.md)

### Take back an earlier entry

**Why.** Undo stands there for a few seconds. A wrong treatment that is noticed in the evening can't be repaired.

- **The farmer** taps a line in the animal's history, sees what was recorded and by whom, chooses **This is wrong**, gives a reason, and records it again if needed.
- **Recorded:** that it was taken back, why and by whom. Both stay in the history.
- **Where:** in the history on the card. Weights and doses from a session keep their own Change in the session.
- **The app watches:** it refuses when something that builds on it came later. Taking back a treatment says which slaughter date goes with it.
- **For Gerrit:** who may do it? Suggested: a farmer and a foreman everything, a worker only their own work of that day.

[Task](../../../../tasks/2026-12-25-take-back-an-entry.md)

### Wean

- **The farmer** chooses **Wean** on the Work page, then a group. The app lists its calves with their mothers. All are ticked, and the ones that stay are unticked. Then the group they go to, a weight for each if they are weighed, and one button such as **Wean 14 calves**.
- **Recorded:** calf, date, weight if there is one, and the new group. It shows on the calf and on its mother.
- **What changes:** the calf becomes a heifer, a bull or a steer, so everything still called a calf is not weaned yet.
- **The app watches:** a calf without male or female asks once. Its weight counts as a normal weighing, and an odd one is typed twice.
- **For Ignus:** are the calves weighed on that day, and do they go to a group of their own? Until he answers, both can be left out.
- **For Gerrit:** does a male calf become a bull, and a steer only when castrating was recorded? Suggested: yes.

[Task](../../../../tasks/2026-12-25-wean-calves.md)

### Brand, castrate and dehorn

**Why together.** They are often done on one day at the crush, and all three are one tap for each animal. Gerrit named branding. Castrating and dehorning cost little more, and are our suggestion.

- **The farmer** starts a session as always and ticks **Brand**, **Castrate** or **Dehorn** beside the other jobs. For branding the app asks the farm's mark once and remembers it. Then one tap for each animal.
- **Recorded:** animal, date, and for branding the mark and whether it is a brand or a tattoo.
- **Where:** in a session, like Ear tags. The files get the same columns.
- **The app watches:** castrating is only asked for bulls and male calves, and a bull becomes a steer. An animal that has a mark says so.
- **The rules.** A mark is [not more than three letters or symbols](https://dard.nwpg.gov.za/wp-content/uploads/2022/05/Beef-cattle-identification-and-branding.pdf). Cattle are marked [by six months](https://www.farmersweekly.co.za/farming-tips/how-to-livestock/animal-identification-when-to-brand-livestock/), and bought cattle within 14 days. Read on 25 December 2026 in a guide of North West province and in Farmer's Weekly. The app reminds nobody of this yet and claims nothing.
- **For Ignus:** does the farm brand or tattoo, with one mark or more?
- **For Gerrit:** all three jobs, or only branding? Suggested: all three.

[Task](../../../../tasks/2026-12-25-brand-castrate-dehorn.md)

### The account page

- **The person** taps their name on the profile and finds their name, email, how they sign in, **Change password** and **Sign out**. Below it are the version of the app and the credit for the farm photo.
- **Recorded:** nothing on the farm. A password goes only to the online service, and needs signal.
- **Where:** behind the name on the profile page, where a tap changes only the name today.
- **Delete my account** and the privacy policy are drawn in the same round, and stay out of the app until they really work.
- **For Gerrit:** two questions stand in [the task for the stores](../../../../tasks/2026-12-24-account-for-the-stores.md#questions-for-gerrit): whether work stays without the name on a shared farm, and whether people can look around before they make an account. Neither holds up this page.

[Task](../../../../tasks/2026-12-25-account-page.md)

### Take your records out

- **The farmer** taps **Take my records out** on the profile and gets one Excel file, to save or send.
- **In the file:** one sheet with all cattle and their details, one with weights, one with medicine and slaughter dates, and one with everything else that happened.
- **Where:** below **Where are my records?** on the profile.
- **The app watches:** every number equals what the app shows, and 0017 stays 0017.
- **Who:** only a farmer, Gerrit chose on 25 December. A foreman and a worker do not see it.
- **Asked for on 25 December:** control over the columns and sheets of the file. A list with **In the file** and **Left out**, as when weaning, picked in [round 25](../../../design/mockups/2026-12-25-control-of-the-file/README.md).

[Task](../../../../tasks/2026-12-25-take-records-out.md)

## 3 · Not simple enough before 2 January

| What | Why it waits |
| --- | --- |
| **Deleting an account** | It changes the live online service and takes a name out of records that are never rewritten. Only the stores ask for it, and that is later. [Task](../../../../tasks/2026-12-24-account-for-the-stores.md) |
| **A forgotten password** | Needs the business's own web address and an email service. |
| **The privacy policy** | The [draft](../../../store/privacy-policy.md) still needs the name of the business, an address and a check by Gerrit and Ignus. |
| **Looking around without an account** | It changes the first pages, which the phone test starts with. |
| **Old weights from Excel** | Asked for again on 25 December, after the list came in. **In Ignus's version since that evening,** [built and tested](../../../build-log/old-weights.md). |
| **Statistics** | Gerrit wants to hear first what farmers need. |
| **Photos of animals** | Asked for again on 25 December, with photos of the farm and of people. [Built](../../../build-log/photos.md) on 26 December for Ignus's version. |
| **More than one reminder for each animal** | Ignus has to say whether he needs it. |
| **Mating, bull tests, disease tests, feed and rain** | Each needs a farmer who asks for it. |

## Before any of this goes to Ignus

- **It is a change of an approved version.** On Gerrit's yes, the [release record](../../release.json) goes back to building, gets these tasks and one check for each, and the [code design](mvp-code-design.md) gets the new kinds of records.
- **Excel loading and the vet's visit are in,** since 25 December, in the copy `mvp.7`. They changed the same pages: the herd list, the animal's card and the Work page. These tasks start from there.
- **An older example farm must still open,** as with every new kind of record.

Back to [what the field MVP is](field-mvp.md) and [how it is built](mvp-build-plan.md).
