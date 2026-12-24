---
title: Profiles and joining
summary: The farmer invites someone with a code, and farmer, foreman and worker each see the pages for their work.
updated: 2026-12-24
---

# Profiles and joining

## What it does

Two people can now work on one farm, each on their own phone.

1. Anna opens her profile, then **People**, and picks what the other person will do. She gets a code of eight digits.
2. Ben creates an account, chooses **Join a farm** and types the code. He gets the whole herd.
3. Ben sees only the pages for his work.

| | Pages, the first one opens | Can add cattle, move groups and invite |
| --- | --- | --- |
| Farmer | Farm, Work, Herd | Yes |
| Foreman | Work, Herd, Farm | Yes |
| Worker | Work, Herd | No |

Anna can change what Ben does, or take him off the farm. Ben's phone knows it at its next contact, mostly within 15 seconds. A farm always keeps one farmer.

**On a new phone** a shared farm comes back by itself after signing in. A farm that was never shared does not, because it is only on the old phone.

In each pair, the design is on the left and the app on the right.

![Picking what someone does, and the code](pictures/profiles-and-joining-beside-invite.png)

![Joining, and the people on the farm](pictures/profiles-and-joining-beside-join.png)

![What a worker sees](pictures/profiles-and-joining-beside-worker.png)

**Three messages were not in the design:** being taken off the farm, too many wrong codes, and an online sign-in that ran out.

![The three new messages](pictures/profiles-and-joining-new-pages.png)

## Where to look

In `stockman/lib/screens/`:

- `people/people_page.dart` is the list of people. `invite.dart` makes the code, and `person_sheet.dart` changes someone or takes them off.
- `people/join_farm.dart` is where the code is typed.
- `start/bring_farm.dart` puts a farm from the online service on a phone, after joining and on a new phone.
- `app.dart` decides which pages someone gets. It also closes the last farm before another one opens.

What each profile may do stands in one place only: `may` in `stockman/lib/farm/people.dart`.

## How it was tested

All @TOTAL@ tests on the computer passed. 35 tests were added. Among those:

- Anna invites Ben as a worker. He joins, works through a session, and Anna sees it under his name.
- Every page is opened as farmer, as foreman and as worker. A worker finds no button to add cattle, move a group or invite.
- The last farmer can't be changed or taken off, also when a foreman tries.
- No signal while inviting, joining or taking someone off. Nothing half is saved, and trying again works.
- Someone is taken off while their phone has no signal. The farm closes at the next contact and stays closed.
- The pages fit on a very small phone with large letters.

**Also tried with a real copy of Supabase on this computer:** inviting, joining, changing, taking off, joining again, a new phone, and ten wrong codes. That was tried once and does not run by itself each time.

27 faults were put in on purpose, one at a time. The tests first missed four. Three of those got a better test. The last one does no harm: a farm that is on the phone already would only be fetched once more.

The tests also found a fault in an earlier piece: someone who joined again stood in the list twice. That is repaired.

**Not tried:** real phones, the online project, or sending the code with WhatsApp.

## What I decided

- **Copy the code** instead of **Send the code**. Opening WhatsApp from the app needs an extra package. Now a whole message is copied, and you paste it where you want.
- **The farm is shown after the code was accepted, not before.** The online service can't say which farm belongs to a code without using it. The design asked "Join Sample Farm?" first.
- **One open code at a time,** as in the design. After closing the app the open code is no longer shown. It still works until the next day.
- **Being taken off closes the farm for good on that phone,** also without signal. Otherwise someone could go on recording work that never arrives. The records are not deleted. If something was not sent, the page says how many.
- **Changing or taking off someone needs signal,** because the online service has the last word.
- **A worker can still go to the sample farm and their own farm.** The design left those rows out. But then a worker with a farm of their own could not reach it any more.
- **My own row can't be tapped.** So nobody takes themselves off by accident.

## Still open

- **Up to date** beside each name was drawn, but the online service doesn't tell when someone was last seen.
- When someone who is busy is taken off, the app says what will be missing. Offering to take the session over first comes with [Take over a session](../../tasks/2026-12-24-take-over.md).
- Someone on two farms of their own, or two shared ones, can only go back to the last one of each kind.
- When one of several shared farms can't be fetched on a new phone, the others open. The missing one comes after signing out and in again.
