---
title: Add cattle by tag, and sort them
summary: Type tag after tag and each one is an animal at once, with the breed in eight parts. Cattle without a group can be typed or ticked into one.
updated: 2026-12-24
---

# Add cattle by tag, and sort them

## What it does

**Add cattle.** One page with a large tag that fills in while you type. Breed, tag colour and kind stand around it and stay for the next animal, so ten cows of one breed are only ten numbers. Everything you added is in a list below. A tap on one lets you type the tag again or remove it.

- A tag that is in the herd is refused and stays on the screen, in the colour it has in the herd.
- 0018 beside 18 is allowed, with a line that says so. Tags stay exactly as you type them.
- The plus beside the colours adds another one, and it stays.

**Breed.** The bar of eight parts you chose: up to four breeds, **Not known** as a part, **Not sure** and **Clear**.

**Put in a group.** From **5 without a group** on the herd page. Type the tags group by group, or tick them in a list. The button says how many go where before anything is saved, and **Undo** takes it back.

**A tag nobody knows, during a session.** A small sheet adds it to the herd and to the session. A worker may do this too. The task Correct and finish opens it from the session.

![The app beside the design](pictures/add-by-tag-beside-design.png)

## Where to look

All in `stockman/lib/screens/herd/`:

- `add_cattle.dart` is the page.
- `typed_tag.dart` decides what a typed tag means: new, already there, or into this group. The sentences on the button stand here.
- `tag_list.dart` saves the tags, one after the other.
- `pick_breed.dart` and `eighths.dart` are the breed sheet and the counting of the eight parts.
- `sort_cattle.dart` puts cattle in a group.

## How it was tested

On this computer: 27 tests for these pages, and all 473 tests of the app pass together. I also broke the code on purpose in seven places, such as an animal that is never saved and an **Undo** that does nothing. The tests noticed all seven, two of them only after I made the tests stronger.

- Ten tags typed without waiting for the page. The next number was typed right after **Add**.
- Two quick taps on **Add** make one animal, and 0451 never becomes 451.
- A phone that is full: the tag stays in the list with **Not saved**, can be tried again, and going back asks first.
- As farmer and as worker, and on a small phone with large letters.

Not tried on a phone. How fast it feels with cold hands is for you and Ignus to say.

## What I decided

- **The page never waits.** A tap on **Add** takes the number, empties the tag at once and saves in the background, in the order of typing. So you can type the next number right away. If the phone can't save one, it stays in the list and says so.
- **A tag typed wrong is taken back and added again.** Then nothing of the mistake stays in the animal's history. This works until something is recorded for the animal, such as a weight.
- **An animal of the herd that you type into a group moves there,** also from another group. The page says where it is now before you tap.
- **bonsmara and Bonsmara are one breed.** A typed breed takes the way it was written before.
- **After a tag with letters the numbers come back,** as in the design.

## Still open

- **It was bought** on the sheet for an unknown tag belongs to a later stage and is left out.
- The page starts with cow, blue and no breed each time it is opened. Remembering the last choice is easy to add if you want it.
