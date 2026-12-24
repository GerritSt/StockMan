---
title: Share between phones
summary: Two phones on one farm send each other what was recorded, also after hours without signal.
updated: 2026-12-24
---

# Share between phones

## What it does

When a farmer invites someone, the farm goes online and both phones keep the same records. Without signal everyone simply works on. As soon as there is signal, each phone sends what it has and fetches the rest.

You can't see it in the app yet. The page to invite someone and the page to join are the task [Profiles and joining](../../tasks/2026-12-24-profiles-and-joining.md). The small cloud in the header is part of [Two phones disagree](../../tasks/2026-12-24-two-phones-one-herd.md).

| When | What the phone does |
| --- | --- |
| Nobody was ever invited | Nothing. The farm stays on the phone. |
| The farm opens, something is saved, or 15 seconds have passed | Sends and fetches |
| There is no signal | Tries again after 15 seconds, then 30, then every minute |
| Someone was removed from the farm | Stops. It sends nothing more, and what was not sent stays on that phone. |

## Where to look

In `stockman/lib/`:

- `sharing/farm_sharing.dart` decides when to send and fetch. Start here.
- `sharing/farm_service.dart` lists what the app can ask the online service.
- `sharing/supabase_service.dart` asks the real one, and turns its errors into a few plain ones, such as "no signal".
- `storage/shared_file.dart` keeps what came from others on the phone.

## How it was tested

24 new tests on the computer, all passed, together with all the older ones. Among them:

- Two phones work without signal and come back, Anna first or Ben first, with and without lost replies. Both then show the same farm, with every record once.
- 100 random stories in which signal and replies drop, the phone is full, and the app is closed in the middle of sending.
- More than 1,000 records arrive at once, and the screen never stands still for a quarter of a second.
- The code that a farmer gives to someone appears only after the whole farm is online.
- **Against a local copy of Supabase:** two people registered, one invited the other, and 1,103 records came over exactly as they were.

22 faults were put in on purpose, one at a time. The tests noticed 21. I added a test for the last one, about a farm that closes while it is fetching, and then that fault was noticed too.

**Not tried:** phones, the real project, or weak signal at a kraal.

## What I decided

- **The first invitation sends everything before it shows the code.** So whoever joins gets the whole farm, not half of it.
- **A record counts as sent only when it came back with its number.** A lost reply then does no harm.
- **Saving does not make the phone try more often while there is no signal.** That would only use battery. So it can take up to a minute after the signal comes back.
- **An expired sign-in never closes a farm.** Only a clear "not on this farm" from the service does.
- **If the service refuses something of ours, the work of others still comes in.**
- **A missing number or a record of another farm is never saved.**

## Still open

- The app does not yet stop sending while it is in the background, and does not yet know the address of the real service. Both are a line or two in files of the next tasks, and they are written in this task under Next.
- Someone who was removed and comes back with a new code can work again, but is missing from the list of people. That is a small repair in the farm record.
- One record above 2 million characters would be refused. That is thousands of cattle added in one go, so it matters only when lists are imported.
