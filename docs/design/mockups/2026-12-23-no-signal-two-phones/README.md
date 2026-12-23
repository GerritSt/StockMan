---
title: Round 12 · No signal and two phones
summary: What the app shows without signal, how a session goes to someone else, and what happens when two phones recorded something different.
status: draft
share: false
updated: 2026-12-23
---

# No signal and two phones

**Built and reviewed on 23 December 2026. Gerrit picked the small sign to work with and for looks, and calls it close.** The fifth and last of the [capture screens](../stockman-design/README.md#capture-screens-in-order). Design only, no build approval.

Open [index.html](index.html) in a browser. It holds two phones on one farm, Anna's and Ben's. Above the phone you choose whose phone you hold and switch the signal of each on or off. All cattle and people are made up. The six steps beside the phone tick themselves when they match.

It follows what Gerrit agreed on 23 December: both people see the same herd, one person records in a session, and it can be handed to the other.

## The sign for no signal, two versions

Only this part has versions.

| Version | How it works | Strong | Weak |
| --- | --- | --- | --- |
| [1 · Small sign](1-small-sign.png) | Nothing while there is signal. Without it, a small cloud at the top with the number of records waiting. | Quiet. The screen stays about the cattle. | Easy to miss, and silence has to mean that all is well |
| [2 · Line on top](2-line-on-top.png) | A line on every main page: **All sent**, or **No signal, 2 saved on this phone** | Says in words that the work is safe | Takes a line on every page, also when nothing is wrong |

The last two columns are a judgement, not a test with farmers. Tapping either opens what is waiting, when this phone last heard from the farm and when the other phone last sent something.

## What happens

- **Every record is saved on the phone first.** Signal changes only when the other person sees it. Nothing has to be sent by hand.
- **A save that fails** says **Not saved** in red, keeps the entry and offers **Try again**. The button **Let the next save fail** beside the phone shows it.
- **Who and when** is part of every record, on the animal's history and in earlier work.
- **Someone else's open session** shows on the Work page with how far it is. It can be looked at, not recorded in.
- **The same cattle and job twice:** starting a session warns when the other person is already busy with it. Without signal the phone only knows the last news.
- **Old news:** before a sale, a death or a move without signal, the page says when this phone last heard from the farm.

[Stops and warnings](5-stops-and-warnings.png).

## Handing over a session

**Hand over** is under the three dots of a session. It shows what is done and what is left. The other person finds it on top of what needs attention and takes it over with everything recorded so far, each result with its own name. [Screens](4-handing-over.png).

- Both phones need signal. Otherwise the session stays where it is and the page says why.
- Until it is taken over, it can be taken back.
- Someone with an open session of their own cannot be handed another.

## When two records differ

**Both records stay, and a person answers.** The question stands on top of what needs attention on both phones, on the animal's card and on the group's page. Either person can answer, and Undo opens it again. [Screens](3-two-records.png).

| Both phones recorded | The question |
| --- | --- |
| One group moved to two camps | Where is Group 3? Until then the app shows both camps. |
| One animal put in two groups | Which group is it in? |
| Sold or dead on one, another group on the other | Is it sold? Until then it counts as part of the herd. |
| The same treatment, dip or vaccine on one day | Did it get two doses? |
| A calf of the same mother on one day | One calf, or two? |
| The same tag for two new animals | Both stay, one marked with **Check the tag** |

Changes that do not contradict each other, such as moving a group on one phone and taking an animal out of it on the other, are joined without a question.

## Groups and camps stay optional

Gerrit's note: strict groups “might tip up farmers who does not necesseraly follow strick grouping and camping rules”. He left it open whether something should change. Four small things did:

- Cattle without a group no longer appear under what needs attention. They wait quietly on the Groups page.
- A session can start with **All cattle**, or with the cattle that have no group.
- A new group does not need a camp.
- Bought cattle do not need a group.

## Not drawn

Inviting the second person and signing in, a third phone, two people recording in one session, a phone that is lost or replaced before it sent its records, a session taken over while the first phone never comes back, two different answers to one question without signal, two different new tags for one animal, and what the app does when the phone's storage is full.

**A risk that stays:** two phones without signal cannot warn each other, so an animal can get two doses before anyone knows. The app can only ask afterwards.

## Result

| Question | His pick |
| --- | --- |
| Which sign would you rather work with? | 1 · Small sign |
| Which one looks best? | 1 · Small sign |
| Which one is best for farmers? | No pick |
| How close is this to what you have in mind? | Close |

**Two people on one farm:** “Ok so lets see, what is the premise of sessionated work? And is it necesseray for two people to be able to join and work in the same session? My leaning is no, for now, as most farms only have a single chute where most of the jobs happen. Where is might be helpfull is in inspections etc. so there is actually a need for different people joining the same session. So what would be best is if sessions can be joined through internet or bluetooth or whatever else might work such as radio etc. Therefore session should be a living thing between session workers and records in the session should be updated as they are changed”

**His own taste:** “The small no service icon is perfect.”

**For farmers:** “Help is knowing when what a person changed when going offline and if there are any 'merge conflicts' when coming back online and what they are and options to solve them. It would also help if multiple workers can join a session and work together. Offline, online conflics should be easy to understand, so that non-technical farmers don't struggle with this, the current system is quite good for this.”

All six steps matched with the small sign, in 45 taps and 330 seconds.

**What came of it**, in [the MVP design](../2026-12-23-mvp-design/README.md):

- The small sign is the only one left.
- Once a phone has signal again, it says how many things the other person changed and whether something needs an answer. One tap shows both lists.
- One person records in a session for now, read from “My leaning is no, for now”. He is asked to confirm this. Several people in one live session is kept as a [later idea](../../../plans/product-experience.md#nice-to-haves), with inspections as the first case.

## What was checked

All six steps ran in desktop Chromium with both signs at 390 by 844, 375 by 667 and 320 by 600 pixels and matched, in 36 taps. Tried separately at 390 by 844: every question in the table, reconnecting in both orders for the camps, changes that do not contradict each other, undoing an answer and undoing work before it is sent, a failed save, handing over without signal and taking it back, starting a session that overlaps, and finishing one so the other phone sees the results. The two phones are copies inside one page. This shows how it should behave, not that sending works. It has not been tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
