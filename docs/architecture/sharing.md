---
title: How two phones share one farm
summary: The online service, joining with a code, profiles, and what happens when two phones disagree.
status: living
share: true
updated: 2026-12-24
---

# How two phones share one farm

On 24 December 2026 Gerrit chose to have profiles and a shared herd in [Ignus's version](../plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january). This page is the design for it, on top of [the farm record](farm-record.md). Only invented cattle may be shared with it.

## The short answer

**The phone stays in charge, and the service passes records on.** Everything keeps working without signal. A farm stays on its phone until someone is invited. Only then do its records go online. If sharing is not ready in time, the app still works on one phone.

## Joining a farm

1. The farmer or foreman picks a profile and shows a code of 8 digits. It works once, for one day, and carries the profile. It can be taken back before it is used.
2. The other person creates an account, types the code and gets the whole farm.
3. The farmer or foreman can change a profile or remove someone. A farm always keeps one farmer.

The sample farm can be shared too, because Ignus and his father play with it together. It is never mixed with real cattle.

## Profiles

| | Farmer | Foreman | Worker |
| --- | --- | --- | --- |
| Start sessions, record, skip, correct, finish, export | Yes | Yes | Yes |
| Add an unknown tag during a session | Yes | Yes | Yes |
| Treat, dip, count, record a birth, give a new tag, mark missing or found, set a reminder | Yes | Yes | Yes |
| Add, buy and sell cattle, record a death, add groups and camps, move a group | Yes | Yes | No |
| Invite, change a profile, remove someone | Yes | Yes | No |
| Answer when two phones disagree | Yes | Yes | No |
| Take all records out in one file | Yes | No | No |

This follows Gerrit's rule of 23 December: farmer and foreman may do the same, and a worker can only start sessions and work with the cattle. On 25 December he made one exception: only a farmer takes all records out. The pages for each profile are in [design round 18](../design/mockups/2026-12-24-profiles-and-joining/README.md), which Gerrit reviewed the same day.

**The phone applies these rules, except for inviting, changing and removing people, which the service checks too.** The service always checks that a person belongs to the farm. That is enough for invented cattle. Before real farm data the service must also check which records a worker sends.

## Sending and receiving

- **When:** as the app opens, after each save, and every 15 seconds while it is on the screen. After a failure it waits longer, up to a minute. Nothing runs while the app is closed.
- **Sending:** up to 500 records at a time, whole or not at all. A phone sends only its own records. After a lost reply it sends them again, and the service recognises them.
- **Receiving:** "what is new after number 40?" The service gives numbers while it holds the farm, so a phone never misses one.
- **On the phone** there are two files for each farm: what this phone recorded, and what came from the service with its numbers. Neither is ever rewritten.
- **The order** is the service's numbers first, then what this phone has not sent.
- **Someone who is removed** gets no more records. The farm closes on their phone at the next contact. What they had not sent stays on the phone and is not sent.
- **Someone who is busy with a session** is asked for it first, by taking over. If their phone can't be reached, for example because it is lost, they can still be removed after a warning. The session then stops with what had arrived, and someone else can take it over.
- **Photos** of cattle, the farm and people go last, one in each contact, so that nothing waits for more than one photo. After an answer that didn't come, the phone asks for 25 records at a time, and then for one. [More](../build-log/photos.md#with-weak-signal-and-between-two-phones). The photo of a vet's report goes with its own record.

## When two phones disagree

Two records disagree when they changed the same thing and neither phone knew of the other's. Both stay. The farmer and the foreman are asked. Answering needs signal, and the first answer to reach the service counts. The other person then sees who answered.

| Both phones recorded | The question | Until then |
| --- | --- | --- |
| One group in two camps | Where is Group 3? | Both camps are shown |
| One animal in two groups | Which group is it in? | The last one received, marked **To check** |
| The same tag for two new animals | One animal or two? For two, which one keeps the tag? The other waits for a new one. | Both stay, marked **To check** |

Everything else is joined without a question. Two names for one group: the last one received counts, and the history shows both.

**One person records in a session,** as [decided](../adr/0010-shared-herd-handover.md). Others can look and ask to take over. The first phone gives it up by itself when nothing is half typed, so there are never two. Both need signal. The asker can stop waiting, and the request ends when the session is finished first. The app warns when someone else already has the same cattle in an open session for the same job. **Without signal it can't warn, so an animal could still get two doses.**

**The first page tells the others** who joined, whose profile changed, who took over and who answered, until they tap OK. Each of these is a record, so it also stays in the history.

## The service

One database with closed tables for farms, members, invites, wrong codes and records. The app can't read them. It can only call nine functions: `share_farm`, `invite`, `cancel_invite`, `join_farm`, `my_farms`, `farm_people`, `change_person`, `send_records` and `fetch_records`. Each one first asks who is calling.

**Tried on 24 December 2026** in a throwaway database, with [the functions](../../design-lab/shared-herd/service.sql) and [a check](../../design-lab/shared-herd/verify.sql). It was not tried on Supabase or a phone.

| Tried | Result |
| --- | --- |
| A stranger with a farm of their own reads, sends, invites, joins or removes on another farm | Refused each time |
| Reading a table directly, or calling without an account | Refused |
| Sending in someone else's name, or changing a record that was sent | Refused |
| The same records sent again after a lost reply | Kept once |
| A code used twice, by someone else, or after a day | Refused |
| Ten wrong codes in an hour | That account must wait |
| A removed person reads or sends | Refused. A new code lets them back in as the same person. |
| Two phones send 40 records each at once while someone keeps asking what is new | 80 received, none skipped or doubled |
| An account is deleted | The records stay |

The [model of two phones](../../design-lab/farm-record/model.mjs) covers what the phones do with the records.

## Before real farm data

This is the first version of sharing. It is not ready for a real farm until these are done:

1. The service checks what a worker may send, and limits new accounts that keep guessing codes.
2. A backup that was restored once, and a paid project, because a free one pauses.
3. Where the data is stored, a privacy text, and deleting an account, checked against the law.
4. A forgotten password, confirmed email and a lost phone.
5. The [safety checks](../plans/stages/2-field-mvp/field-mvp-testing.md#step-1--safety-with-invented-cattle) for the farm's first week.
