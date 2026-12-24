---
title: Two phones in one session without signal
summary: Whether phones can link directly, like joining a Spotify Jam, and what works between Android and iPhone.
status: draft
share: true
updated: 2026-12-24
---

# Two phones in one session without signal

**Short answer: yes between two Android phones. Between an Android phone and an iPhone it needs shared Wi-Fi today, for example from one phone's hotspot.** It does not replace sharing over the internet, because it only works while the phones are close together. Nothing here was tried on a phone.

Gerrit asked on 24 December 2026 whether joining a session over Bluetooth, "almost like a Spotify Jam", would solve two people changing the same thing.

## What it solves

| Situation | Direct link | Internet |
| --- | --- | --- |
| Two people at one crush, no signal | Both see each other's work at once, so they can't contradict each other unknowingly | Nothing until there is signal |
| One person in a far camp, the other at home | Out of reach | Joined when both have had signal |
| The other person's phone is lost before it had signal | Its shared work is also on the first phone | Lost |

A Spotify Jam can be [joined by holding phones close with Bluetooth on, by a link or by a code](https://support.spotify.com/pk-en/article/jam/). The feeling of joining can be copied. StockMan must also carry the records without internet, which is harder.

## What phones can do

| Between | Possible | Source |
| --- | --- | --- |
| Android and Android | Yes, over Bluetooth and direct Wi-Fi, with Google's Nearby Connections | [Google's list of links](https://github.com/google/nearby/blob/main/connections/README.md#supported-mediums) |
| iPhone and iPhone | Yes, with Apple's Multipeer Connectivity | [nearby_service](https://pub.dev/packages/nearby_service) uses it |
| Android and iPhone | Only on the same Wi-Fi network. Google lists Bluetooth on iPhone as possible but not built. | The same list |

- **Google's own words are cautious.** Its maintainers said in 2024 that Bluetooth between Android and iPhone would be very slow, and in 2025 that other direct links were not ready. See the [discussion](https://github.com/google/nearby/discussions/2447). Records are small, so slow may be enough. That is our guess, not a test.
- **Some Flutter packages can't cross over.** [nearby_service](https://pub.dev/packages/nearby_service) says it does not connect Android with iPhone.
- **A shared Wi-Fi network needs no internet.** One phone's hotspot or a small battery router could serve the crush. Reports on the same discussion say finding each other fails on some networks.

## What it means for StockMan

- **The farm record already fits.** A record is the same whether it travels over the internet, Bluetooth or a hotspot. The [model](../../design-lab/farm-record/model.mjs) tried both ways together. Nothing was lost or doubled, and phones that stayed close never raised a question.
- **One thing had to change now.** Every record says which record of *each* phone was already known, not only the last one from the internet. Old records can't be given that later.
- **Order of work:** sharing over the internet first, because it covers every distance and both kinds of phone. The direct link after that, as a second road for the same records.
- **[One person records, then hands over](../adr/0010-shared-herd-handover.md) stays** until sessions can be joined.

## To test before building it

1. Two Android phones and one iPhone at a steel crush, 5, 20 and 50 metres apart, with invented records.
2. Android with iPhone over a phone's hotspot in airplane mode.
3. Battery use over a morning, and what happens when a phone locks or a call comes in.
4. Joining must check that the person belongs to the farm, also without signal.
