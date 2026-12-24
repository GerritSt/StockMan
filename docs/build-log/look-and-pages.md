---
title: Look and three pages
summary: The app now looks like the design you approved, with a Farm, a Work and a Herd page. Every later screen is made from the same parts.
updated: 2026-12-24
---

# Look and three pages

## What it does

The app opens with the simple header and three pages at the bottom.

- **Farm** shows the photo, the name, how many cattle there are of each kind, and the groups with their camps. An empty farm shows the first step instead: add your cattle.
- **Work** starts a new session. When you have one open, the same button goes on with it and says how far it is, such as "Continue Group 1, 1 of 11 done". Below it is what needs attention, and the last three sessions.
- **Herd** lists every animal with its tag, kind, group and camp. A line on top shows cattle without a group. The three dots open new group and new camp.

On every page you can search for a tag. Type 17, and tag 17 comes before 0017.

![The app with the sample farm](pictures/look-and-pages-app.png)

Beside the design it looks like this. In each pair, the design is on the left and the app on the right.

![The three pages beside the design](pictures/look-and-pages-beside-pages.png)

![The popup, a sheet and the tag colours beside the design](pictures/look-and-pages-beside-parts.png)

The numbers differ because the test makes its own invented cattle.

## Where to look

All in `stockman/lib/screens/`:

- `look/look.dart` has every colour, size and letter style. To change the green, change it here once.
- `look/` also has the shared parts, one file for each: header, ear tag, popup, number pad and choices.
- `farm/farm_page.dart`, `work/work_page.dart` and `herd/herd_page.dart` are the three pages.
- `app.dart` holds the bar at the bottom.

## How it was tested

177 tests on the computer, all passed. 25 of them are new for this task. Among those:

- All pages, the popup and the sheets fit on a normal phone (360 wide) and a very small one (320 wide), also with letters 1.3 times as large.
- 0451 typed with four fingers down at once reads 0451. A number typed right after **Add** goes to the next animal.
- A worker sees no button for something a worker may not do.
- A screen reader can read a tag and use the number pad.

Three faults were put in on purpose. The tests caught two. The number pad test missed one, so it was made stricter and now catches it.

This is the smallest phone with the large letters:

![A small phone with large letters](pictures/look-and-pages-small.png)

Not tried on a phone yet. A phone must still show how the number pad feels with a thumb, and how it reads in the sun.

## What I decided

- **The app uses the phone's own letters.** The design page used others only because it runs in a browser. The design thread confirmed this.
- **A button for something that is not built yet is left out.** So Work has no Move a group, Dip or Count yet, and Herd has no filter and no weights. Each comes with its own task.
- **A key counts when the finger comes down,** not when it goes up. So fast typing loses nothing.
- **One word on a button is never cut in two.** On a small phone it gets a little smaller.
- **Most small signs come from the standard Android set.** They are close to the drawn ones, not the same.
- **Search is its own page** with the tag number ready to type.

## Still open

- Breed, last weight and warnings such as "Lame" are not in the herd list yet. They come with the herd task.
- The five numbers on the Farm page don't open a list yet.
- The bar at the bottom is the same for everyone. Another order for a foreman or worker comes with the profiles.
- Every farm shows the photo of the sample farm. Choosing your own photo is not built.
