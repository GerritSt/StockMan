---
title: "Design round 18: profiles and one herd on several phones"
summary: Inviting someone with a code, what farmer, foreman and worker see, what happens when two phones disagree, taking over a session, and a first idea for joining one, in 5 steps.
status: draft
share: false
updated: 2026-12-24
---

# Design round 18: profiles and one herd on several phones

**Reviewed by Gerrit on 24 December 2026.** The four steps for 4 January are good and are now **part of the final design for Ignus's version**. Joining a session is drawn again in [round 19](../2026-12-24-join-a-session/README.md). This round adds to [round 17](../2026-12-24-fourth-review/README.md), the final design for Ignus's version. That morning Gerrit chose “Profiles and shared herd” for 4 January. Open [index.html](index.html) in a browser. Design only. It does not approve building.

![The review](1-the-review.png)

## What is new

| Step | What it shows | For Ignus's version |
| --- | --- | --- |
| Invite someone to the farm | The farmer opens **Profile**, then **People**, picks what the person will do and gets a code of eight digits. The other person creates an account, chooses **Join a farm** and types it | Yes |
| What each person sees | Farmer: Farm, Work, Herd. Foreman: Work, Herd, Farm. Worker: Work and Herd, with fewer buttons | Yes |
| When two phones disagree | Both worked without signal. Three questions wait for the farmer and the foreman, and the first answer counts | Yes |
| Take over a session | Someone who looks at another person's session can take it over. Their phone asks the other one | Yes |
| Join a session | Several people record in one session with their phones close together | No, a later stage |

![The code](2-the-code.png) ![Join the farm](3-join-the-farm.png)

![People on the farm](4-people-on-the-farm.png) ![What a worker sees](5-what-a-worker-sees.png)

![One tag, two animals](6-one-tag-two-animals.png) ![Who answered](7-who-answered.png)

![Waiting to take over](8-waiting-to-take-over.png) ![Join a session](9-join-a-session.png)

## Rules the app needs

The [design for sharing](../../../architecture/sharing.md) has the details behind these.

**Joining**

- The farm's name is asked at **Start a farm**, not when an account is created. Someone who joins never names a farm.
- A code works once, for one day, and carries the profile. Nobody chooses their own profile. A code can be taken back before it is used.
- The sample farm is shared in the same way.
- A farmer or foreman can change a profile or take someone off the farm. What that person recorded stays. A farm always keeps one farmer.
- When someone who is busy with a session is taken off, the app first offers to take the session over. If that phone can't be reached, for example because it is lost, taking off still works after a warning. The session then stops with what had arrived and waits on the Work page for someone else.
- The first page tells the others who joined, until they tap **OK**.

**Profiles**

- Farmer and foreman may do the same. They only start on another page.
- A worker can start sessions, find an animal, look at it and add an unknown tag during a session. A worker can't add cattle on the Herd page, move groups, invite someone or answer when two phones disagree.

**When two phones disagree**

- Only three things are asked: one group in two camps, one animal in two groups, and one tag on two animals. All else is joined without a question.
- Until then both camps show in amber on the group.
- Answering needs signal, so there is always one first answer. The other person sees who answered and what.
- For one tag on two animals, either one keeps the tag, or it was one animal added twice. The animal that loses the tag shows **No tag yet**, and its card has **First tag** to give it a new one.
- The app can't warn about the same cattle in two open sessions while there is no signal. It should not promise that.

**Taking over**

- Taking over is asking. The other phone gives the session up at its next contact, when nothing is half typed there. Until then the Work page says **Waiting for Anna's phone**, and the asker can stop waiting. So there are never two people recording.
- All that was saved comes along, and the first person sees who took it.

## Joining a session, a later stage

Gerrit's idea: “a session could almost be like a Spotify Jam, where different people can join and make edits”. Spotify lets people join [with a link, a QR code or phones close together](https://support.spotify.com/us/article/jam/), and the Jam ends when the host leaves. The step compares two ways:

1. **Each their own jobs (suggested).** The one who joins picks jobs, such as vaccinating, and records only those. Two people then can't give one animal the same dose, even when the phones lose each other.
2. **Everyone every job.** Quicker to understand. When the phones were apart, a dose or weight can be recorded twice, and the app asks afterwards.

Two Android phones can link directly. An Android phone and an iPhone [need the same Wi-Fi or hotspot](../../../research/nearby-phones.md) for now.

## Still open

- What someone sees on a phone that was off for days while they were taken off the farm. The rule is in the design for sharing, but no screen shows it.
- Too many wrong codes. The account must then wait, and only the message for one wrong code is drawn.
- A person who works on two farms.

## What was checked

All 5 steps were run from start to finish in desktop Chromium at 1366 by 640, 390 by 844 and 320 by 600 pixels, without errors or cut-off text. That includes a wrong code, a changed profile, taking someone off the farm, taking off someone whose phone can't be reached, undoing an answer, asking to take over while the other phone has no signal, and both ways of joining a session. Coming back with the answers of round 17 and saving were tried with a stand-in for the shared page. The two phones are one page that plays both. Nothing was tried on real phones, with a real service or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).

## Change one part, reach every screen

The parts are in `src/`. Change a part there and run `node src/build.mjs`.

## Result

Reviewed on 24 December 2026, 12:01.

| Step | Mark |
| --- | --- |
| Invite someone to the farm | Good |
| What each person sees | Good |
| When two phones disagree | Good |
| Take over a session: may someone take over without asking first? | Yes |
| Join a session: which way of working together? | Everyone every job. Suggested was each their own jobs |

Gerrit's one note, on joining a session: “The band at the top that shows that the two people is in the session is a bit of visual cluster. Maybe a simple icon at the bottom next to the finish session would suffice”

Afterwards Gerrit wrote: “Lets finalise the coding architecture and design for the MVP for Ignus and also create the building tasks”. That approves these screens as the design. Building needs its own yes.
