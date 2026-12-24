---
title: Clear out the old app
summary: The old app is gone from the project. Its safe way of saving and its Excel writer stay.
updated: 2026-12-24
---

# Clear out the old app

## What it does

Nothing new for the farmer yet. The project now holds only the start of the new app, so nobody reads or copies old code by mistake. About 14,000 lines went. The old app is kept on the branch `test/v1.0.0-alpha.2`.

## Where to look

- `stockman/lib/storage/phone_file.dart` saves the farm's diary on the phone.
- `stockman/lib/output/excel.dart` makes an Excel file.
- `stockman/lib/main.dart` is a plain start page for now.

## How it was tested

- The phone was "switched off" at every possible point while a line was being saved. The half line was dropped each time and the lines before it stayed.
- A damaged line in the middle stops the app and nothing is overwritten.
- Two saves at once never mix. A save that failed can be tried again.
- In Excel, 0017 stays text and 348.5 a number. Names with ô, < and & come out right.

Nine tests, all passed on the computer. That the app still starts on an Android phone is checked by GitHub building it, and later on a real phone.

## What I decided

- **A save that fails is taken back.** The old app left it open whether a failed save was in the file. Now nothing of it stays, so typing it again can't give two weights.
- **Several lines can be saved in one go.** The new app needs that when records come in from the other phone.
- **Excel and Word share the same zip helper,** because both files are a zip inside.
- **`pdf` is version 3.11.3 and `printing` 5.14.3.** The plan said 3.12.0, but that one needs a newer Flutter than ours.
- **The app no longer asks for location.** Nothing uses it.

## Still open

Nothing.
