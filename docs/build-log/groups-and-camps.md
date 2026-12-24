---
title: Rename a group and move it to another camp
summary: A group has its own page. You can make a group, rename it, put cattle in it and move the whole group to another camp.
updated: 2026-12-24
---

# Rename a group and move it to another camp

## What it does

- **Tap a group on the Farm page** to open it. You see how many cattle it has, its camp, since when, and what was done with it.
- **Move** takes the whole group to another camp, today, yesterday or earlier. You can choose a camp or type a new one.
- **Some cattle can stay behind.** They go to another group in the old camp, or to a new group there.
- **Rename** gives the group a new name everywhere. Its history keeps the old name on old work.
- **Add cattle** lets you tick cattle in the herd list, or type their tags.
- **Session** starts a session with this group already ticked.
- **New group and New camp** are in the three dots on the Herd page. A group does not need a camp.
- **An empty group can be removed.** A group with cattle can't.

A camp belongs to the group, never to one animal. So an animal can't be in a different camp than its group.

In each pair, the approved design is on the left and the app on the right. The numbers differ because the app has its own invented cattle.

![A group, moving it and a new group, beside the design](pictures/groups-and-camps-beside-design.png)

The groups on the Farm page, and ticking who stays behind:

![The Farm page](pictures/groups-and-camps-farm.png) ![Who stays behind](pictures/groups-and-camps-who-stays.png)

## Where to look

All in `stockman/lib/screens/farm/`:

- `group_page.dart` is the page of one group, with its buttons.
- `move_group.dart` is the page that moves a group.
- `new_group.dart` has the small sheets for a new group, a new camp and a new name.
- `pick_camp.dart` and `pick_cattle.dart` are for choosing a camp and ticking cattle. Other pages can use them too.
- `../look/page_bar.dart` draws the buttons at the bottom.
- `group_history.dart` writes the lines under "Done".

## How it was tested

All 572 tests that run on the computer passed. One more needs a local copy of the online service and was left out. 38 tests are for this part:

- Group 2 is renamed and moved. Its cattle show the new name and camp in the herd list, and an older weight keeps its old camp.
- Two animals stay behind in another group, and nothing is saved when the phone can't write.
- Two groups share a camp. Only an empty group can be removed.
- Someone who becomes a worker while a group is open can start a session, but can't change anything. A worker has no Farm page, so they don't open groups otherwise.
- Everything fits on a very small phone with letters 1.3 times as large.

Three faults were put in on purpose: forgetting who stays behind, showing Move to a worker, and saving a new camp apart from its group. The tests caught all three.

The tests also found a real fault. The message "Group 2 is now Weaners" covered the button at the bottom of the next page for a few seconds. That is repaired.

![A small phone with large letters](pictures/groups-and-camps-move-small.png)

Not tried on a phone yet.

## What I decided

- **No Undo after a move.** What happened stays in the history. To go back, move the group back.
- **A new camp is saved together with the move or the new group,** or not at all. So a failed save leaves no loose camp.
- **Cattle that stay behind stay in the old camp.** You can only choose a group that is in that camp, or a new one.
- **A move can't be dated before the group came to its camp.**
- **Dam and dam are the same name.** The app does not make a second one.
- **Tags typed one after another are one line under Done,** such as "60 cattle put in Group 1". That holds for one person on one day, until something else is done with the group.
- **Session is hidden while you have a session open,** the same as on the Work page. It is also hidden for an empty group.
- **Removing a group asks once,** because it can't be undone.
- **Farm, Work and Herd stay at the bottom of a group's page,** as in the design. They were missing at first and were added the same day. A tap goes straight to that page. The herd list of one group has them too.
- **One test of the herd list was changed.** It expected "Not built yet" behind New camp, and now it expects the real sheet.

## Still open

- Renaming or removing a camp has no screen. The design has none either.
- When two phones move the same group to different camps, only one camp shows for now. The task "Two phones disagree" adds the question.
- A new group for cattle that stay behind says "since today", although the cattle were in that camp longer.
