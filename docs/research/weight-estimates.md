---
title: Estimating an animal's weight
summary: What StockMan could estimate, how close it would be, and where that helps a farmer.
status: draft
share: false
updated: 2026-12-24
---

# Estimating an animal's weight

**22 December 2026 · Proposal.** Could StockMan estimate an animal's weight from what it already knows, use that to catch wrong entries, and give farmers something they enjoy?

**Gerrit's direction, 22 December 2026.** Start with **ahead or behind**. Build the estimate from a combination of type of cattle, age, how the weight has been moving and similar information. This settles the direction of the design. It does not approve building, and it is outside the [Alpha release](../plans/release-stages.md).

**Short answer.** Combining works best. In a mixed camp of invented cattle it was as close as, or closer than, any single source. A weight from the last month or two is still what makes an estimate sharp.

## How the pieces combine

Each step corrects the one before it. The numbers for 0017 are invented.

| Step | What it uses | 0017, a Bonsmara heifer of 12 months |
| --- | --- | --- |
| 1. Typical weight | Type, sex and age | 248 kg |
| 2. This farm, today | How far the other animals are from their own typical weight. This picks up a dry month, better veld or an empty stomach. | Others are 4% under, so 238 kg |
| 3. This animal | How it compared with similar animals at earlier weighings. Recent weighings count more, and old ones fade. | Usually 6% heavier, so about 250 kg |

If a step has no data, skip it and widen the range. An animal with no birth date can still use its last weight and the group. A new animal with a birth date can use steps 1 and 2. The app already has optional fields for breed, sex and birth date. How complete they are on a real farm is unknown.

## Two questions need two comparisons

This matters most for the first feature.

- **Is this entry believable?** Compare with step 3, the full estimate for this animal.
- **Is this animal ahead or behind?** Compare with step 2, similar animals today. Leave its own history out of the benchmark. Otherwise an animal that has always done poorly is "as expected" and never shows up.

In the trial, step 2 put about 8 of the 10 lightest animals for their type and age in its bottom ten. The full estimate put 2 to 5 there. That is by design, since it already expects them to be light.

The animal's trajectory then belongs next to the result, as the change since last time.

> **0017 · 241 kg**
> 3 kg above similar animals today. Last time it was 13 kg above.

That reads as "still fine, but slipping". "Similar" means the same type and sex, adjusted for age. Show how many animals that rests on, and say "not enough similar animals" when there are too few. The smallest useful number is not settled.

## How close is it?

No farm records were used. [The combined trial](../../design-lab/weight-estimates/combined.py) invents 150 camps of 100 cattle for each case. The mixed camps hold three types, both sexes and two age groups. Each invented farm differs from the published averages, and the estimate is not told how. The ranges cover steady and erratic growers.

| Typical miss in a mixed camp | 30 days since last weighing | 60 days | 120 days |
| --- | --- | --- | --- |
| Type, sex and age only | 11% | 13% | 13–14% |
| Type, sex, age and today's group | 8% | 8% | 8% |
| Own trajectory only | 6–7% | 7–9% | 10–11% |
| Last weight and today's group | 2.6–4.2% | 4.3–5.8% | 7.7–8.3% |
| Everything except today's group | 4.5–5.3% | 5.9–7.1% | 8.4–8.6% |
| **Everything combined** | **2.5–4.1%** | **3.5–5.3%** | **5.5–6.4%** |

- **Type and age earn their place** when the camp is mixed or the last weighing is old. After a month they add almost nothing, because the last weight already holds that information.
- **The group matters as much as the animal's own record.** Leaving it out made the estimate clearly worse in every case.
- **A longer trajectory adds little beyond the last weight,** at most 0.3 points here. It helps steady growers and does nothing for erratic ones. Extending a straight line on its own was poor, because it misses the change of season.

In camps of similar animals, last weight plus today's group did about as well up to 60 days.

## How well would it catch mistakes?

Each limit is set so that 3 of every 100 correct weights are interrupted. Mixed camp, everything combined.

| | 30 days | 60 days | 120 days |
| --- | --- | --- | --- |
| Limit needed | 8–13% | 11–17% | 18–21% |
| Swapped digits caught, such as 384 for 348 | 72–83% | 63–74% | 53–57% |
| One wrong digit caught | 50–57% | 44–51% | 37–40% |
| Missing digit, extra digit or slipped decimal caught | All | All | All |
| Another animal's weight caught, mixed camp | 74–83% | 63–75% | 46–54% |
| Another animal's weight caught, similar animals | 41–63% | 29–48% | 13–20% |

- **The check helps and never proves a weight.** Confirming the tag still matters more, above all when the animals look alike.
- **One fixed limit will not do.** The limit has to widen with the time since the last weighing. In [an earlier trial](../../design-lab/weight-estimates/trial.py) on similar animals, the 5% and 12% bands in the [weight recheck proposal](https://github.com/GerritSt/StockMan/blob/docs/design-weight-recheck/docs/research/recording-errors.md#testing-a-weight-prediction) interrupted 24–37% of correct entries at 60 days when used with the animal's own trend.
- **If the whole group jumps by 15%,** suspect the scale, the units or the list before the animals.

### A simple rule for the first version

Added on 24 December 2026. [This trial](../../design-lab/weight-estimates/simple_rule.py) asks how often a fixed limit of 12% would stop a **correct** weight, on the same invented herds of growing animals.

| Expected weight | 30 days since last weighing | 60 days | 120 days |
| --- | --- | --- | --- |
| Last weight plus the animal's own gain between its last two | 23% | 31% | 47% |
| Last weight only | 11% | 31% | 61% |
| **Last weight, moved by the middle change of the 10 animals before it** | **4%** | **12%** | **30%** |
| Limit that would stop 3 in 100 with the last rule | 13% | 17% | 26% |

All three caught about three in four swapped digits, so the simplest gain is fewer false stops. **Agreed by Gerrit on 24 December 2026, with 49% after 120 days:** use the last rule, with a limit of 12% up to 30 days, 17% up to 60 and 26% up to 120. After that, say nothing about small differences. Until ten animals are weighed there is only the last weight, which needs 17%, 27% and 49%. Gerrit said yes to typing a weight twice when it is more than 12% from expected.

**A first weight has nothing to be compared with.** Gerrit chose on 24 December 2026 to ask twice above 1500 kg. That number is a suggestion to catch an extra digit. It was not checked on real herds, and a wrong 900 kg for a calf still gets through.

**Limits of these trials.** The results follow from the assumptions, so they rank the methods and say little about one farm. Adult weights, sex differences and how far a farm departs from the averages are guesses. The group step used all the other animals weighed that day. Early in a session there are only a few, so the first animals get a wider range. Earlier weights are assumed correct. Pregnancy, calving, illness and a change of camp are left out. A cow's weight depends heavily on the first two, so start with growing animals.

## What a farmer would see

**While weighing.** Nothing, when the entry looks right. When it does not, use the agreed [hidden re-entry](https://github.com/GerritSt/StockMan/blob/docs/design-weight-recheck/docs/adr/0010-weight-recheck.md). Never show the estimate before the weight is saved. A recorder who sees 348 may type 348.

**After saving · first to design.** Ahead or behind, as shown above. This is the everyday reward for recording. Refresh it at the end of the session, when every similar animal has been weighed.

**Weigh ten, know the camp.** Pick ten animals at random, weigh them, and see an estimate for the other ninety and a total for the camp. In the earlier trial at 60 days a single animal was typically 4–6% out, while the total for the ninety was typically 1–2% out and missed by more than 4–5% one time in ten. The ten must be a fair mix. The first ten through the gate may not be.

**Guess the weight.** The farmer guesses, the scale answers, then StockMan shows its own guess. Keep a score over the day. It is fun, and it measures how good the estimates are on that farm. Keep it optional and separate from the entry field so a guess can never be saved as a weight.

**Falling behind.** List the animals that gained less than their group since last time. It uses the same comparison and may be the most useful of all, because it points at an animal to look at. One weighing can mislead when an animal is empty or full, so show the dates and suggest a second look.

## Rules to keep

- Mark every estimate with "about", its date and what it is based on. Never store it as a weight, export it as one, or use it in a later estimate.
- Never use an estimate for a medicine dose, a sale weight or a withdrawal decision.
- Say "not enough to go on" when the last weight is old, the group changed, or the animal calved. The older the last weight, the less it adds. At 120 days it cut the typical miss from 8% to about 6%, against about 3% at 30 days.
- Work offline from weights already on the phone.

## Suggested order

1. **Ahead or behind after saving,** agreed as the starting point. It is useful straight away and interrupts nobody.
2. **Record silently how far each estimate was from the scale,** for at least two weighings of a real group. This sets honest limits.
3. **Switch on the check** with limits that widen over time.
4. **Weigh ten, know the camp,** then the guessing game.

Leave photos until later. A six-year study found that a photo model did worse than simply guessing the average when tried on one later year's cattle. An app called Cattle Worth advertises 95–97% accuracy from one photo. That is the maker's claim.

AgriWebb already projects weights from the last weight and a daily gain. Its help pages do not mention checking entries against the group. Other products were not checked.

## What we need to know from the farm

How often are the same animals weighed, and do they stay in the same group between weighings? If it is once or twice a year, the check catches only gross mistakes, and weighing ten becomes the stronger idea. One past list with two weighings of the same animals, with type, sex and birth month, would test all of this. Keep that list private and out of this repository.

## Sources read on 22 December 2026

- [FAO, quoting Scholtz and others, 2000](https://www.fao.org/4/y3970e/y3970e05.htm). Average weights by breed at 205, 365 and 540 days. Bonsmara 214, 248 and 325 kg. Nguni 155, 178 and 239 kg. Angus 215, 263 and 353 kg. These are old averages. Newer figures or the farm's own would be better.
- [Hadebe, 2018, North-West University](https://repository.nwu.ac.za/bitstreams/4f607563-2068-446a-b310-91d26f9dc142/download). South African Bonsmara records. Mean 219 kg at weaning, 250 kg at a year and 341.5 kg at 18 months. Within herd, year and season the spread is about 25, 29 and 37 kg, calculated from its variances. One weight predicts the next only loosely, with a correlation of 0.46 from weaning to a year and 0.53 from a year to 18 months. The table was read from extracted PDF text and should be checked against the original.
- [Lesosky and others, 2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3552367/). Chest girth in East African shorthorn zebu. The breed and size differ from South African beef cattle.
- [Goopy and others, 2017](https://www.publish.csiro.au/AN/fulltext/AN16577). Girth is not sensitive enough to follow seasonal changes in weight.
- [Meat & Livestock Australia, V.TEC.1731](https://www.mla.com.au/research-and-development/reports/2025/v.tec.1731---video-based-automated-cattle-weighing-system). 1,685 cattle, 6.06% average error from top and side cameras.
- [BoviShift](https://arxiv.org/pdf/2611.14476). Photo model error of 34 kg on known years and 64 kg on 2025 cattle, against 61 kg for guessing the average. It did better than the average on 2026 cattle.
- [Rangeland weighing review, University of Tennessee](https://plf.tennessee.edu/wp-content/uploads/sites/229/2024/01/Implications-for-daily-body-weight-data-on-beef-cattle-grazing-extensive-rangelands.pdf). It cites an initial loss of 3.5% of body weight within three hours (Heitschmidt, 1982). Weigh at a similar time each visit.
- [AgriWebb projected weights](https://help.agriwebb.com/en/articles/4848973-assumed-daily-gain-individuals) and [Cattle Worth](https://www.drovers.com/news/sizing-herd-how-ai-smartphone-app-replacing-cattle-scale).
