---
title: Send the code, and ask what you think
summary: An invite code goes straight to WhatsApp or email, and the sample farm asks for feedback once the three small jobs are done.
updated: 2026-12-24
---

# Send the code, and ask what you think

Two small parts of the approved design that were still missing.

## What it does

**Send the code.** You invite someone to your farm and tap "Send the code". The phone then asks how to send it, such as WhatsApp or email. The message says which farm it is, what to do, and the code. "Copy the code" stays below it as a second way.

**Tell us what you think.** Someone who did the three small jobs on the sample farm sees one more row under Needs attention. It opens the sheet for feedback. The number beside the heading and on the Work button counts it too.

In each pair here, the design is on the left and the app on the right.

![The code and the new row, beside the design](pictures/send-code-beside.png)

## Where to look

- `stockman/lib/screens/people/invite.dart`: the sheet with the code.
- `stockman/lib/farm/first_jobs.dart`: when the question comes and when it goes.
- `stockman/lib/screens/work/first_job_rows.dart`: the row itself.

## How it was tested

- The message that goes to the phone has the farm, the steps and the right code. It can be sent again.
- The question comes after the third job, counts as 1 in both places, and stays away after it was opened, also when the app was closed in between.
- When the phone is full, the feedback sheet still opens and the row stays.
- The code sheet fits on a very small phone with letters 1.3 times as large.
- It was not tried on a phone. Only a phone can show the window that asks how to send.

## What I decided

- **The question goes as soon as it is opened,** as in the design, also when nothing is sent. "Send feedback" in the profile always stays.
- **That it was opened is written in the farm record.** Otherwise the question would come back each time the app opens. Nothing of the feedback itself is written there.
- **Everyone on a shared sample farm is asked once,** not only the first one who opens it.
- **The code stays open after sending.** The app can't know whether the message arrived.
