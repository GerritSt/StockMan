---
title: Farm service
summary: The online part of a shared farm. It passes records between phones, only for the people on that farm.
updated: 2026-12-24
---

# Farm service

## What it does

When a farmer invites someone, their farm can go online here, and both phones get the same records in the same order. Before that, a farm stays on its phone. Nothing in the app uses this yet. That comes with the task [Share between phones](../../tasks/2026-12-24-share-between-phones.md).

Think of a locked cabinet with a clerk. The app can't open the cabinet. It can only ask the clerk nine things, such as "what is new after number 40?" The clerk first looks at who is asking.

## Where to look

- [The service itself](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/migrations/20261228000000_shared_farm.sql): one file in six parts, with a list of contents at the top
- [The checks](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/tests/shared_farm.sql): a story with Anna the farmer, Dora the foreman, Ben the worker and Carl, a stranger
- [The guide](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md): how you put it online, see that it worked, and take it out again

## How it was tested

| Tried | Result |
| --- | --- |
| Carl, a removed person and someone without an account try everything | Refused each time |
| The same records sent again after a lost reply | Kept once |
| Two phones send 40 records each at the same moment | 80 arrived, none skipped or doubled |
| Eighteen people type one code at the same moment | One got in |
| Someone sends while the farmer removes them | Refused |
| Ten wrong codes | That account waits an hour |
| An account is deleted | Its work stays on the farm |
| The steps in your guide: put it in, check, take it out, put it in again | All worked |

This ran in a plain database, as GitHub does after each change, and in a **local copy of Supabase**. There, people registered with email and password and called the service over the web address, as the app will.

To test the checks themselves, 28 safety rules were broken one at a time. The checks noticed 27. The other one is the line that sorts the records, because the database happened to return them sorted without it.

**Not tried:** a real Supabase project, a phone, or poor signal.

## What I decided

- **A code dies when its maker may no longer invite.** The first draft had a hole here. A foreman could make a code, be removed, and let himself back in with it.
- **Someone who was removed only comes back with a new code.** In the draft, changing their profile from an old screen let them back in without anyone noticing.
- **Typing a code when you are already on the farm doesn't use it up.** So you can't spoil the code meant for someone else.
- **A deleted account no longer counts as the farmer.** Otherwise a farm could be left with a farmer who can't sign in.
- **It refuses a project that already has tables,** so it can't land in the older app's project by mistake.

## Still open

- **For you:** make the empty project and paste the file, with [the guide](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md). Building goes on without it. Two phones can't share a farm until it is done.
- Supabase has no region in Africa, so a shared farm is stored in Europe or elsewhere. That is fine for invented cattle. Where real farm data may be kept is still on the [list before real farm data](../architecture/sharing.md#before-real-farm-data).
- The service does not yet check which records a worker sends. The app does that. This is on the same list.
