---
title: Medicine and feedback in the profile
summary: The profile shows the medicine you used before and lets you send feedback from your phone.
updated: 2026-12-24
---

# Medicine and feedback in the profile

**Since 26 December 2026 the profile is called [Settings](settings-page.md),** with a gear at the top right.

## What it does

- **Medicine** shows each product you used, with its dose, its days no slaughter and its last bottle. You type a label once and pick it in every session.
- **Tap a product** to change what you copied from its label, or to take it off the list. **Add a product** puts one in before you need it.
- **Send feedback** asks what is wrong, missing or good. The phone then asks how to send it, such as WhatsApp or email.

In each pair, the approved design is on the left and the app on the right.

![The profile, a new product and feedback, beside the design](pictures/profile-extras-beside-design.png)

The list of products, and a product on a small phone with large letters:

![Medicine](pictures/profile-extras-medicine.png) ![A small phone](pictures/profile-extras-product-small.png)

## Where to look

All in `stockman/lib/screens/people/`:

- `profile_page.dart` has the two new rows.
- `medicine_page.dart` is the list, and `product_sheet.dart` is the sheet for one product.
- `feedback.dart` is the sheet for feedback.

## How it was tested

All 572 tests of the app passed on the computer. 16 of them are for this part:

- A new product is saved once, and the same name can't be used twice, also not in capitals.
- After a changed label, a dose that was given before keeps the old label.
- When the phone can't write, the product stays on the list and the app says so.
- A worker can add a product but can't take one off the list.
- Feedback holds only what was picked and typed, and the version of the app. Nothing from the farm goes along.
- Everything fits on a very small phone with letters 1.3 times as large.

Not tried on a phone yet. Only a phone can show the window that asks how to send.

## What I decided

- **The sheet for a product asks no batch or expiry.** The design does. The app asks for these in each session, from the real bottle, and keeps the last one.
- **"Used to" is left out while vaccinating is the only job with a bottle.** It comes by itself with the next job.
- **The youngest age stands beside the days no slaughter,** as in a session. The design hides it behind an extra tap.
- **The dose may stay empty.** The session then asks for it.
- **Send only works when something was typed.**
- **A small package was added, share_plus version 11.** It opens the phone's own window to send something. The newest version needs newer building tools than this project has.

## Still open

- **Breeds of the farm** has no page. It would need a new kind of saved record, and the breeds of your cattle already come first when you add one.
- A photo of yourself comes later.
- The app does not know where feedback has to go. Whoever sends it picks the person.
