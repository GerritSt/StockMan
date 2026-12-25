---
title: How farmers say it in Afrikaans
summary: The words South African cattle farmers use for tags, groups, jobs and medicine, where each was found, and which ones are still a guess.
status: draft
share: false
updated: 2026-12-25
---

# How farmers say it in Afrikaans

Evidence for [StockMan in farmers' own Afrikaans](../plans/afrikaans.md). Read on 25 December 2026. **It shows what is written, by auctions, farm magazines, producer bodies and makers of medicine. It is not how people talk at the crush.** That has to come from Gerrit, Ignus and other farmers, on the [word page](../design/mockups/2026-12-25-farmers-afrikaans/README.md).

## What stands out

1. **Oormerk is probably the wrong word for a tag.** The [guide against stock theft](https://rpo.co.za/wp-content/uploads/2025/10/Veediefstalhandleiding.pdf) of the red meat producers lists the oormerk as a mark, beside brand and tattoo, and calls the tag an oorplaatjie. So do [ProAgri](https://proagri.co.za/boer-presies-met-beeste-om-geld-te-maak/) and a [course for farm workers](https://cdn.24.co.za/files/Cms/General/d/3745/4ebe5bfa3df14432a579937fbfd38677.pdf). Suggested: plaatjie. An Excel list may still say oormerk, and the app understands that.
2. **Dokter is a word a translation would miss.** An [article on handling equipment](https://proagri.co.za/hanteer-jou-vee-self-met-algar-se-veehanteringstoerusting/) says "weeg, doseer, ent, dokter, KI of brand".
3. **One farmer uses two words.** The same [article](https://www.georgeherald.com/News/Article/Agriculture/bek-en-klou-is-n-groter-krisis-as-wat-suid-afrika-besef-202601121242) says both "ent" and "self te spuit". A [sheet on foot and mouth disease](https://www.gardenroute.gov.za/wp-content/uploads/2026/02/2026-02-10-FAQ-Foot-and-Mouth-Disease-Afr.pdf) says "Mankheid/Kreupelheid".
4. **Geslag means two things,** male or female, and slaughtered. The app should not use it.

## The words

| In the app | Suggested | Also seen or possible | Seen at |
| --- | --- | --- | --- |
| Crush | Drukgang | Crush | [ProAgri](https://proagri.co.za/hanteer-jou-vee-self-met-algar-se-veehanteringstoerusting/), [AgriOrbit](https://agriorbit.com/n-plaasvoerkraal-voeg-waarde-tot-jou-speenkalwers-toe/), the [Elsenburg dictionary](https://www.elsenburg.com/wp-content/uploads/2022/01/dictionary-3rd-edition-published-28032019.pdf) |
| Herd | Kudde | Trop | [Veeplaas, May 2024](https://www.tulicattle.co.za/Media/Articles/04_Veeplaas_Mei_2024.pdf) has both |
| Group | Trop, unsure | Groep | "die koeie en verse in die trop" in [Veevernuf](https://www.msd-animal-health.co.za/wp-content/uploads/sites/30/2022/10/VV_2022_Q1_Veevernuf-A4-web.pdf) |
| Steer | Os, unsure | Tollie | "osse of tollies" in [ProAgri](https://proagri.co.za/ons-praat-oor-kruisteling/), "Speenkalwers/Tollies" at an [auction in Roedtan](https://auctions.swiftvee.com/auctions/doornpan-vetvee-veiling-09wd) |
| Heifer | Vers, verse | Speenverse for weaned ones | [Douglas](https://auctions.swiftvee.com/auctions/jt-co-douglas-veiling-OJL), [Steynsrus](https://events.bkb.co.za/event/steynsrus-bonsmara-aanteel-veiling) |
| Mother | Ma, unsure | Moer | "hul ma se gewig" from a farmer in Veeplaas, Moer and Vaar in a [Bonsmara catalogue](https://vleissentraal.co.za/storage/uploads/8GgkAIBt4rnn4HDSMAsUGqexBhdJuu32NqmdkBpo.pdf) |
| Vaccinate | Ent | Inent, spuit | See above |
| Deworm | Doseer, unsure | Ontwurm | [ProAgri](https://proagri.co.za/beesbestuursprogram/), [Virbac](https://za.virbac.com/home/every-health-care/droogte-bulletin) |
| Dip | Dip | Spuit, opgiet | "hoe beeste gedip word" in the workers' course |
| Wean | Speen | None found | Everywhere |
| Brand, castrate, dehorn | Brand, kastreer, onthoring | Brandmerk. Sny was not found. | The workers' course, the [Tuli journal](https://www.tulicattle.co.za/Media/Journals/2016_Tuli_Journal.pdf) |
| Pregnant | Dragtig | | Several auctions |
| Not pregnant | Leeg, unsure | Nie dragtig nie, oop | "nie-dragtige verse" in the Tuli journal. Leeg was not found. |
| Calving | Kalwing, unsure | Kalf, geboorte | "hulpverlening met kalwing" in the workers' course |
| Died | Vrek | Dood | "beeste van gif vrek" at [OFM](https://www.ofm.co.za/article/centralsa/329516/noordwes-polisiebestuur-gryp-in-nadat-beeste-van-gif-vrek-) |
| Missing | Weg, unsure | Vermis | The guide against stock theft |
| Police case number | Saaknommer, unsure | MAS-nommer | The same guide |

The other words on the page have no source and come from general Afrikaans. The ones most open to doubt are marked **Nog onseker** there. All 62 with their notes are in [words.py](../design/mockups/2026-12-25-farmers-afrikaans/src/words.py).

## Medicine and slaughter

| | Says |
| --- | --- |
| [Reverin LA 230](https://www.msd-animal-health.co.za/wp-content/uploads/sites/30/2020/03/Reverin_230_LA_tcm57-225089.pdf) | "Onttrekkingsperiode: Moet nie beeste binne 56 dae na laaste behandeling vir menslike verbruik slag nie." |
| [Bovipox](https://designbio.co.za/wp-content/uploads/2025/07/PI-X-Bovipox-Insert-DR14-DIGITAL.pdf) | "ONTTREKKINGSPERIODE", "ingeënt", "vervaldatum" |
| [Drastic Deadline](https://assets.elanco.com/7eafa302-37b3-00f8-2e74-bb902d1a0ba2/77295f59-860c-4afe-8be1-ca0bdce074d0/58183672%20bayer%20drastic%20deadline.pdf) | "Geen onttrekkingsperiode vir melk en vleis nie", "Lot nr.", "dosis" |

So onttrekkingsperiode, dosis, vervaldatum and lotnommer match the bottle. [KraalBook](https://www.kraalbook.co.za/docs) also has Afrikaans, and keeps the names of medicine in English so that they match what a vet reads.

## Regions

**Nothing was found that ties a word to a region.** Texts from Namibia, Limpopo, the Free State and Douglas use the same words for kinds of cattle. That says little, because writing hides how people talk. Ask each farmer which town they farm near, and look again after ten farms.

## Not checked

- Landbouweekblad does not let a computer read its pages, so only titles were seen. "Beheer beeste só in drukgang" is one.
- No talk among farmers, such as WhatsApp groups or videos.
- The quotes were read by computer from the pages. Check one before printing it anywhere.

**Next test.** Five farmers fill in the page or the paper. A word that two of them change is wrong.
