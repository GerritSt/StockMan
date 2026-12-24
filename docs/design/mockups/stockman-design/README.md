---
title: The StockMan design
summary: The herd book design Gerrit saved on 23 December 2026, which stage it fits, how the whole app can take it over and what has no place in it yet.
status: draft
share: false
updated: 2026-12-24
---

# The StockMan design

**Saved by Gerrit on 23 December 2026** after five [design rounds](../README.md): “This is pretty good for my taste and feel.” He asked for the last tweaks first and then to save it. It is the direction for how StockMan looks and works. **It is not an approval to build,** and the Alpha build in Test does not change.

Open [index.html](index.html) in a browser to try it. All cattle are made up. Screens: [opening page and list](1-home-and-list.png), [weight and dose](2-weight-and-dose.png), [a reason and the finished session](3-reason-and-finished.png).

**The current screens, agreed by Gerrit on 24 December 2026,** are in the [fourth guided review](../2026-12-24-fourth-review/README.md). They are the final design for Ignus's version. Profiles and one herd on several phones are added in [round 18](../2026-12-24-profiles-and-joining/README.md), which waits for Gerrit's review. This page keeps the thinking behind them, and where the two differ the review wins.

## The idea

**One list, one popup.** The farmer works in a ruled list like a paper herd book. Tapping an animal opens a small card over the list with only what is needed for that animal. The list stays in sight, so there is no new page to take in for each animal.

1. **The list shows the state.** One row per animal, one column per job. An empty box is still to do, a tick is done, and Skipped says so in words.
2. **Tapping opens, it never records.** The card grows out of its row and goes back into it.
3. **The button names the record,** such as **Save 348.5 kg for 0017**.
4. **A dose asks once more.** A sheet shows the animal, vaccine, batch and expiry before **Yes, dose given**.
5. **A skip or change needs a reason,** picked or typed. The old value stays visible.
6. **Movement is short,** at most 0.28 seconds, and off when the phone asks for less movement.
7. **Few words.** Titles, headings and buttons, no hint sentences.

### Tweaks from round 5, now in it

| His note | Now |
| --- | --- |
| The pointer does not line up with 0.0, “maybe just remove the pointer” | No pointer. The box opens on 0.0. |
| “We want the attention on going back home and secondary attention on exporting the results” | **Back to home** is the main button. Excel, Word and Print sit below it. |
| “Animation needed when going between all and todo lists” | The switch slides, rows that stay glide to their place and the rest fade. |
| For farmers: “sorting ability in the list, simple taps on the column headings” | Tag, kg and Dose sort. A second tap turns the order around. Cattle not yet done always come first when sorting by kg. |

He also marked asking for a reason for change without saying what. One thing found there is repaired: picking a quick reason no longer closes the keyboard or loses the place in the note.

## Which stage

**The first farm version (field MVP).** Gerrit chose this on 23 December 2026. Alpha is tested in the look it has now. The choice sets the stage and does not approve building.

- **Alpha is built and waiting for its phone test** in the earlier look. Its [eight checks](../../../plans/stages/1-alpha/alpha.md) are about the record: the right tag, one weight, no accidental dose, a restart and a matching workbook. None of them depends on this look.
- **What he set aside:** putting it in Alpha before the phone test. That needed a new code design and approval, a rebuild of the opening page, list and animal page, and all eight checks again.
- **What it costs:** some Alpha remarks will be about screens that go away. The confusing steps still count.
- **Proposed: build it before the 17 jobs,** because each job then gets built once, in this look.

## What it adds to the app

Read from the Flutter code at [928d59a](https://github.com/GerritSt/StockMan/tree/928d59a).

| Part | In the app today | What the design changes |
| --- | --- | --- |
| Weight, dose, skip, correction with a reason | Works, and keeps the first entry | How it looks. The saved records can stay as they are. |
| Dose apart from weight | Works, with its own confirmation | A sheet at the bottom instead of a form on the page |
| Own words as a reason | Works | A note next to a quick reason |
| Animal page | A separate page | The popup |
| Opening page with the open session | Not built. The app opens on My herd. | New. It matches the [Home](../../brief.md#contextual-home) Gerrit chose on 21 December. |
| Sorting | No | New |
| Gain since the last weighing | The last weight on this phone shows in the cattle register | Shown on the card |
| Unusual weight read again | No | New. More than 12% from expected, agreed on 23 December. |
| Photo of an animal | No | New. Photos need storage on the phone and later in the farm's account. |

## How the whole app takes it over

**Four shapes cover the app.** Existing functions keep working while their screens change one at a time.

| Shape | Use it for |
| --- | --- |
| **List** | Anything with rows: cattle in a session, the herd, camps, sessions, changes |
| **Popup** | One animal or one item: look, record one thing, close |
| **Sheet from the bottom** | A last check before something that matters: a dose, a sale, a death, finishing |
| **Full page** | Long forms and maps: a new animal, farm, camp location, profile, sign-in |

### The screens that exist

| Screen now | In this design |
| --- | --- |
| My herd | The same ruled list with tag, animal and last weight. One list for the whole herd with filters, not split by group. Groups have their own page, where a farmer can name, move and make them. Tapping an animal opens its card. |
| Cattle information | The card shows the essentials. **Open** leads to the full page with details, weight and treatment history, documents and notes. |
| Add cattle | A full page in the same colours |
| Activities | Open and finished sessions as ruled rows |
| New session, three steps | **One page:** groups, jobs and the bottle check, then straight to the list. Gerrit picked this in [round 8](../2026-12-23-whole-session/README.md#result). Nobody ticks cattle before the start. |
| Session list, animal page, review | The herd book, the popup and the finish sheet |
| Cattle register | Joins My herd, so there is one place to find an animal |
| Change log | A ruled list. A row opens what changed, by whom and why. |
| Stats | Rows and numbers per group and per camp. Opens the list behind a number. |
| Farms, camps, profile, sign-in | Full pages in the same colours |
| The five buttons at the bottom | Become four: Farm, Work, Herd and Groups, see [the home page](#the-home-page). They make way inside an open session. |

Change log and Stats have sample content in the Demo app only. In the normal app they still say coming soon.

### The home page

**Picked by Gerrit on 23 December 2026:** the [farm page](../2026-12-23-home-and-groups/3-farm-page.png). It replaces the opening page above. The farmer lands on his own farm: a large photo, the herd in numbers, groups with their camps, and photos of the cattle. It should give “that proud feeling of a King watching over his land”.

- **Four pages at the bottom:** Farm, Work, Herd and Groups. Work holds sessions, all jobs and what needs attention. He left open whether other pages such as statistics join them.
- **Not perfected now.** A map of the farm with its camps and cattle is a nice-to-have for later.
- **Groups and camps are optional.** They must not trip up a farmer who does not work with strict groups.

### The 17 jobs of the first farm version

The [common jobs design](../../common-activities.md) decides what each job records. Its screens use the earlier look and need redrawing.

| Shape | Jobs |
| --- | --- |
| Popup inside a session | Weigh, vaccinate, ear tags, condition, pregnancy, inspect, deworm |
| Popup from the herd list | Treat, death, new tag, missing |
| List with a box to tick, then a sheet | Dip, count, sell, move |
| Full page | Birth, buy |

Deworm, treat, dip, sell and death end with the bottom sheet, like a dose.

**Building order inside the first farm version:** the session list and popup, the opening page, the herd list and animal card, then the jobs group by group.

## Capture screens, in order

**Capture first.** On 23 December 2026 Gerrit said statistics can join the plan, “but firstly we need to get data capturing correct, so let's continue with that kind of ux designing.” **Gerrit agreed to the order below the same day.** Each step is one try-out in the saved design, with several versions only where the layout is still open.

| Step | What he can try | Jobs it covers |
| --- | --- | --- |
| 1 · A whole session | [Reviewed, close](../2026-12-23-whole-session/README.md#result): choose groups and jobs on one page, check the bottle, record and finish | Weigh, vaccinate, ear tags, condition, pregnancy, inspect, deworm |
| 2 · One animal, any time | [Reviewed, close](../2026-12-23-one-animal/README.md#result): find an animal in the herd list, see its card and record something outside a session | Treat, death, missing, new tag |
| 3 · Cattle in and out | [Reviewed, close](../2026-12-23-cattle-in-and-out/README.md#result): add, buy and sell without changing the wrong animal | Birth, buy, sell |
| 4 · Whole groups | [Reviewed, close](../2026-12-23-home-and-groups/README.md#result): move a group to another camp, sort many cattle into groups at once, and record many at once, with the numbers before saving | Move, dip, count |
| 5 · No signal and two phones | [Reviewed, close](../2026-12-23-no-signal-two-phones/README.md#result): what is saved, what is not sent yet, handing over a session, and two records that disagree | All 17 |

**All five steps in one app:** [the MVP design](../2026-12-23-mvp-design/README.md) joins them and waits for his view. Once he agrees to it, it replaces the saved page here.

Statistics come after step 5 and use only what these screens record.

## Functions without a place yet

Nothing has to be dropped. These work in the app today and are not drawn in this design.

| Function | Suggestion |
| --- | --- |
| **More than two jobs in a session** | Two columns fit beside the name. With three or four jobs, leave out the breed. Beyond that, show 2 of 5 done. The 17 jobs depend on this. He picked the columns in [round 6](../2026-12-23-four-jobs/README.md), and in [round 7](../2026-12-23-many-jobs/README.md) the table that slides sideways under a fixed tag column. The saved page here still shows two jobs. |
| Custom activities | A short label as the column heading, and their fields on the card |
| Choosing a farm or camp | Tap the farm name on the opening page |
| Reaching My herd once the opening page comes first | Settled: **Herd** is a page at the bottom |
| Two animals with the same tag | Colour, group and ID on the card, as now |
| White, red, orange and pink tags | Same tag shape, more colours |
| First entry and every correction | A line under the result shows the last change. The full history opens from it. |
| Export without finishing, reuse the activities | Under three dots at the top of the list and on an earlier session |
| Selecting several cattle to delete | Hold a row, as now. A sale or death should replace most deleting. |
| Weights with up to three decimals | The study allows one. Keep what the app accepts. |

The agreed designs for editing and discarding an open session, the expired bottle and a failed save are not in this saved page. Editing, discarding and the expired bottle are drawn in [round 8](../2026-12-23-whole-session/README.md).

## To settle before building

**Asked on [the MVP design](../2026-12-23-mvp-design/README.md#to-agree).** Here the study differs from something already agreed. The agreed rule stands until Gerrit changes it.

| Agreed earlier | In this design | Recommendation |
| --- | --- | --- |
| The farmer ticks the cattle of a session one by one | The session takes every animal in the chosen groups | Take the new one, his own note in [round 8](../2026-12-23-whole-session/README.md#result) |
| Finish only when every job is done or skipped. The app refuses it otherwise. | Finishes with cattle not done and lists them | Keep the rule, and offer to skip the rest with one reason, as in [round 8](../2026-12-23-whole-session/README.md) |
| Leaving with a typed weight asks first | Closes and says it was not saved | Keep the rule |
| A dose ticked by mistake becomes a skip with a reason | Goes back to not done | Take the new one, because the animal still needs its dose |
| Cattle still to do come first | Tag order, with To do and sorting | Take the new one |
| Cream background from the original app | White | Try both on the phone in sunlight |

**Groups and camps:** a group is a lasting, numbered set of cattle. The whole group moves from camp to camp, and an animal's camp follows from its group. A farmer can give a group a name. Gerrit assumes that two groups can share a camp and that every animal has a group. The saved page here still names a session after a camp. The corrected version is in [round 9](../2026-12-23-one-animal/README.md#groups-and-camps-corrected).

**Settled on 23 December 2026:** a column heading reorders the list and hides nothing (“I agree with only reorder for now”). **To do** hides.

**Still open:** the full list of reasons, [wider limits](../../../research/weight-estimates.md#a-simple-rule-for-the-first-version) for an unusual weight after 30 days, and whether the extra tap for each dose is too slow with a full herd.

## What was checked

The whole job was run in desktop Chromium at 390 by 844, 375 by 667, 320 by 600 and 1366 by 850 pixels with no wrong or missing entries. Sorting, the All and To do switch, double taps, notes, corrections and reduced motion were tried separately. No farmer has tried it. Starting a session and making files are not part of it. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos), cropped, under [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/).
