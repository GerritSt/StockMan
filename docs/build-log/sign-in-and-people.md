---
title: Account and start
summary: Someone makes an account once, picks the sample farm or their own, and after that the app opens without signal.
updated: 2026-12-24
---

# Account and start

## What it does

The first time, the app asks for a name, an email address and a password. The button says what is still missing, such as "3 more characters". That step needs signal. After that the app opens straight into the farm, also at the kraal without signal, until you sign out yourself.

Someone new picks how to start: a sample farm with 100 made-up cattle, their own farm, or joining a farm with a code. Their name stands on everything they record.

The photo at the top right of the Farm page is now a real profile. There you change your name or the farm's name, go between the sample farm and your own, and sign out. The farm stays on the phone. When someone else signs in on that phone, they don't see it.

In each pair, the design is on the left and the app on the right.

![Welcome, create an account and sign in](pictures/sign-in-and-people-beside-account.png)

![The first minutes, the profile and signing out](pictures/sign-in-and-people-beside-farm.png)

## Where to look

In `stockman/lib/`:

- `account/supabase_account.dart` talks to the sign-in service and remembers on the phone who signed in. Nothing else does either.
- `screens/start/start_page.dart` decides what the app opens with. It never asks the internet.
- `screens/start/account_pages.dart` and `first_minutes.dart` are the pages you see first.
- `screens/start/start_farm.dart` makes the sample farm or your own.
- `screens/people/profile_page.dart` is the profile.

## How it was tested

All 290 tests on the computer passed. 60 of them belong to this piece. Among those:

- The app opens in the farm when there is no signal, when the service is paused, and when the sign-in ran out and was refused.
- Two accounts on one phone each see only their own farm. The first one gets hers back after signing in again.
- Every problem has its own sentence, and what was typed stays: no signal, wrong password, email already used, email refused, too many tries, a paused service, and an app without the online address.
- Two fast taps make one farm. A full phone leaves no half farm.
- The pages fit on a very small phone with large letters. On the pages where you type, the button stays above the keyboard.

**The real sign-in service was tried too.** The program that Supabase uses ran on this computer. Eva registered through the real app start, opened the sample farm, and the app was closed. With the service switched off it opened on her farm again. That was a one-time try with an invented name, not one of the tests that run each time.

![A small phone with large letters, just after a problem](pictures/sign-in-and-people-small.png)

Not tried: a real phone, and the online project, which does not exist yet.

## What I decided

- **The phone remembers who you are, not the service.** A small file is written after signing in, and only **Sign out** removes it. So a sign-in that ran out can never shut someone out of their farm.
- **All three ways to start stand on one page.** The two design rounds drew them on two pages.
- **The farm's name is asked when a farm starts,** because someone who joins never names one.
- **A Sign out button on the first page.** Without it, someone who signed in with the wrong account would be stuck there. It was not in the design.
- **You can go to the other farm while a session is open.** The design page did not allow that, but in the app each farm has its own records, so nothing gets mixed up.
- **A problem stands just above the button,** not under the fields. On a small phone the keyboard would hide it there.
- **If the farm can't be read,** the app says so and offers **Try again**. It never makes a new farm in its place.

## Still open

- **Nobody can sign in on a real phone yet.** That needs your new Supabase project and its address in the settings file, see [the steps](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/README.md#put-it-online). Until then the app says "Signing in is not set up in this app."
- **People** and **Join a farm** open a page that says "Not built yet". They come with the task for profiles.
- Left out for now, as the task allows when time is short: your photo, the breeds of the farm, the medicine list and sending feedback.
- A forgotten password can't be reset in the app yet, as planned.
- When the service is paused for a long time, a phone may say "This needs signal", because it can't always tell the two apart.
