---
title: Design the settings page, which takes the place of the profile
status: done
phase: Design
who: Claude, reviewed by Gerrit
estimate: 2.5
actual: 0.3
time: measured
review: 0.5
created: 2026-12-26
done: 2026-12-26
from: Gerrit asked on 26 December 2026, 09:24 in South Africa, to "change the your profile page to the settings page. And it should be seen in such a way that a farmer would understand it"
---

**Started** 26 December 2026, 07:25 UTC. Plan and three versions done at 07:36 UTC. After his review the finer blocks, 11:03 to 11:07 UTC. First the plan below, then three working versions with the same features, then his pick. Building gets a task of its own.

**For the farmer.** Someone who isn't used to settings pages finds what they want at once. **Failure to prevent:** a farmer who landed in the wrong language, or who wonders where his records are, gives up. **Not in this:** new settings, changes of the online service, an app file.

**He said it together with the farm photo:** "so that there's no visual clutter that is unnecessary when you simply are on the home page". That photo has its own task.

## What the profile page holds now

Read in `feature/ignus-version` at `c9fa9aa`. Nobody gets this far without an account, so everyone on it is signed in.

| Part | Lines | Who can change it |
| --- | --- | --- |
| Your account, folds open | Photo, Name, Email, Sign in with, Password, Version, Farm photo (who made the built-in one), Sign out | Everyone, their own. No password line for someone who came with Google |
| Farm | People, What I do, Name of the farm, Photo of the farm, Medicine, Go to the sample farm (or to my own farm), Join a farm | Name, photo and people: farmer and foreman. A worker sees these lines and can't change them |
| StockMan | Language (Taal), Send feedback, Where are my records?, Take my records out | Everyone, but only a farmer sees Take my records out |

The sample farm shows the same page, with Go to my own farm. It opens with the round sign at the top right of Farm and Work.

## The plan · yes on 26 December 2026, 09:28 in South Africa

**Settings (Instellings).** Five parts, in this order.

| Part | Lines, in English | In Afrikaans | Now |
| --- | --- | --- | --- |
| **You** (Jy) | Your details, folds open: photo, name, email, sign in with, password, sign out | Jou besonderhede | Your account. "Rekening" is also a bill |
| | Language (Taal) | Taal (Language) | Tenth line, below the fold |
| **The farm** (Die plaas) | Name of the farm | Naam van die plaas | The same |
| | Photo of the farm | Foto van die plaas | The same. The only place that says it in words, once the home page shows only the photo |
| | People on the farm | Mense op die plaas | People, and What I do as a line of its own |
| | Medicine we use | Medisyne wat ons gebruik | Medicine |
| **My records** (My rekords) | Where are my records? | Waar is my rekords? | Under StockMan |
| | Get my records in Excel | Kry my rekords in Excel | Take my records out, which can sound like deleting |
| **Another farm** (’n Ander plaas) | Go to the sample farm, or to my own farm | Gaan na die voorbeeldplaas, Gaan na my eie plaas | Under Farm |
| | Join a farm | Kom by ’n plaas, later in his words Sluit aan by ’n plaas | Under Farm |
| **StockMan** | Talk to us | Praat met ons | Send feedback |
| | About StockMan: version, and who made the built-in photo | Oor StockMan | Inside Your account |

- **What I do goes away as a line.** People on the farm says it: You are the farmer (Jy is die boer).
- **A worker** sees the name of the farm as a heading, and no line that they can't change. They still see the people and the medicine.
- **Folds open stays** as he picked it in round 24. Only the version and the credit of the photo leave it.
- **The sign at the top right.** Suggested: a gear, as for the settings of a phone. His letter or photo then stands inside Settings and in the list of people. The other choice is to keep the round photo.
- **When.** If he picks a version by 30 December it can be in the copy for 2 January, and so in the one for Ignus on 4 January. If not, the profile page stays as it is there. The test of 2 January then needs its steps 17, 44, 46, 47 and 56 in the new words.

He gave a thumbs-up to the plan with the gear as the suggestion.

**Three versions, drawn in [round 32](../docs/design/mockups/2026-12-26-settings/README.md)**

1. **One list:** every line on one page, in the five parts.
2. **Large blocks:** the page shows only five blocks, and each opens its own part.
3. **In sentences:** "You are Anna, the farmer of Sample Farm. The app speaks English." A tap on an underlined word changes it.

**Later, not in this plan.** Delete my account and the privacy policy need a place for [the stores](2026-12-24-account-for-the-stores.md). Your details and About StockMan have room for them.

**After round 32** he picked Large blocks for looks and for farmers, and asked for a finer look: [round 33](../docs/design/mockups/2026-12-26-settings-blocks/README.md). "Build it" at 13:08 in South Africa; [building](2026-12-26-settings-page.md) has its own task. His own time is an estimate, at most 30 minutes a round.
