---
title: Code that lasts
summary: Weak spots in the first code design, and five choices that keep the app easy to extend and safe to change.
status: living
share: true
updated: 2026-12-24
---

# Code that lasts

**Decided on 24 December 2026.** Gerrit agreed to choices 2, 3, 4 and 5. For choice 1 he said "I don't understand this well enough and therefore you can do as you recommend", so our recommendation holds, as it does for the way the tasks are cut. His measure for all of it: "I just want code that is easy for me to understand therefore modular and in good structure." The result is in the [code design](../plans/stages/2-field-mvp/mvp-code-design.md) and, in plain words, in [how the code is laid out](../../stockman/README.md).

He had asked to discuss the code before any building, "to be certain that things will be done in a propper longgevity coding manner". What he agreed that morning stays: [one growing list of what happened](farm-record.md), a herd that belongs to the farm, and [a service that puts records in order](sharing.md). This page looks at what that design would make hard later.

## Weak spots in the first design

| Weak spot | What would happen |
| --- | --- |
| Every kind of record has its own rules in the farm state, about 35 of them | Each new job changes files that everything depends on, and the way two phones are joined |
| An older app stops at a record it does not know | When one phone on the farm updates first, the other can't work, perhaps in the camp |
| Records have a version, but nobody wrote down how an old one is read | The first change to a job risks years of history |
| Rules return English sentences, and `FarmBook` leans on Flutter | Another language, or the same rules on a server, means changing the rules |
| The layers exist only on paper | The first agent in a hurry breaks them and nobody notices |
| The old app stays beside the new one | 14,000 lines that agents read and copy from, with packages for maps, location and Google sign-in that the new app does not use |

## The choices

### 1. A record says what happened and what it changed

The herd is worked out from a short, fixed list of changes: an animal joined or left, its tag, its group, a group's camp, a name, a breed, no slaughter until, a reminder, a mark such as missing. A sale says "sold to B" and "0017 left". A lease next year says "leased" and the same "0017 left".

- The farm needs no knowledge of jobs, only of these changes.
- An older app keeps a record it does not know, and the herd stays right. It says "Update the app to see this".
- Two phones disagree when both changed the same thing. That is one rule instead of one for each kind.
- A correction replaces an earlier record with its changes. So every job can be corrected in the same way.

**Alternative.** Each kind of record is understood by the code, as in the first design. Records are a little shorter. **Later:** very hard to change, because saved records can't be given their changes afterwards with certainty.

### 2. A job is one file

It names what is asked, which checks fit, whether it needs its own confirming step, and what it changes. The popup, the table column, the correction, Excel, Word and print work from that. Jobs that need more, such as a birth, add a page of their own.

**Alternative.** Build each job by hand where it is needed. The first two are quicker that way, the other fifteen slower. **Later:** possible, at the cost of rewriting the jobs that exist by then.

### 3. Old records stay readable for good

Each job has a version. When its shape changes, a small step beside it reads the old shape as the new one. The saved line is never rewritten. For every version given to someone, one example farm file is kept, and a test opens all of them before each release.

**Alternative.** Convert the whole file at an update. A fault there damages everything at once. **Later:** the files of the first version must exist from the first version.

### 4. The rules stand apart, and a test guards it

`farm/` is plain Dart: no screens, no files, no internet, no clock and no words for the farmer. It says "tag in use" and the screen makes the sentence. A test fails when a file uses a layer it may not use. Names in the records are neutral, `animal` and not `cattle`, so sheep would not need new ones.

**Alternative.** Agree on it without a test. **Later:** moderate, one file at a time.

### 5. The old app goes first

The old pages leave the project before the new ones are built. The file on the phone and the Excel writer move over with their tests. Git keeps the old version, and the Alpha stays on `test/v1.0.0-alpha.2`. Gerrit said that morning: "We can scrap the entire old app if necessary."

**Alternative.** Keep it beside the new app until after Ignus's version, as planned until now. **Later:** easy, but every agent works among two apps until then. **Lost for now:** its map, documents, calving and pregnancy pages, which the new app gets again as designed.

## What it means for the tasks

Gerrit asked for "mostly execution tasks", with room for an agent's own intuition.

- **The old app goes out, then one agent builds one working slice:** pick 0017, save a weight, reopen the app, find it and send the Excel file. Every layer then exists once with its tests. It takes the place of a frame with empty files, and the others [copy it](../../tasks/2026-12-24-first-slice.md).
- **Every task says three things:** what it gets from the architecture, what is fixed, and what the agent decides. Fixed are what is saved, the order of safety steps and what the farmer sees. The rest of the work inside its own files is the agent's.
- **Eighteen tasks instead of seventeen,** about as much work as before.

## Tried

A [small trial in Dart](../../design-lab/lasting-code/README.md) saved all 17 jobs in one way, let an older and a newer app work together, read an old weight in a new shape and played 2,000 random stories on two phones. It shows that the idea holds, not that the app works.

## What stays easy to change

The look of any screen, the order of pages, the limits of a check, one file or a database on the phone, and the layout of Excel, Word and print. An agent may decide more freely there.
