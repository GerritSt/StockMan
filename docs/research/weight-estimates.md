---
title: Estimating an animal's weight
summary: What StockMan could estimate, how close it would be, and where that helps a farmer.
status: draft
share: false
updated: 2026-12-22
---

# Estimating an animal's weight

**22 December 2026 · Proposal for Gerrit.** Could StockMan estimate an animal's weight from what it already knows, use that to catch wrong entries, and give farmers something they enjoy? Nothing here is approved for building. It is outside the [Alpha release](../plans/release-stages.md).

**Short answer.** Yes, if the animal was weighed in the last month or two. Take its last weight and apply the change its group mates show today. Breed, age and sex alone are too rough to check an entry beyond a slipped decimal. The feature farmers may enjoy most uses the same sum: weigh ten animals and see an estimate for the rest of the camp.

## What each kind of information gives

| Known about the animal | How close | Good for |
| --- | --- | --- |
| Breed, age and sex | Animals of the same herd, year and season still differ by about 11% (one standard deviation). About one in three misses by more. | A starting curve for a new farm. Catching 3480 typed for 348. |
| The average of its group today | About the same, with no breed table needed | An animal with no history |
| Its own last weight | Good after a month. Drifts as the whole group gains or loses. | A dated reminder on the screen |
| Its own trend over three weighings | Better than the last weight. Wrong when the season turns. | A target date |
| **Its last weight, moved by today's group change** | **Best in every case tried** | Checking entries, estimating animals not weighed |
| Chest girth with a tape | 95% of animals within about 20% in one East African study | A farm without a scale |
| A photo or video | About 6% average error in an Australian trial with fixed cameras | Later, if at all |

**Why the group matters.** Suppose 0017 weighed 332 kg two months ago after gaining 16 kg a month. The animals weighed before it today are typically 4% lighter than last time, because the veld is dry. The estimate for 0017 is 332 × 0.96, about 319 kg. Its own upward trend would have said 364 kg and stopped a correct entry. The same step allows for a day when every animal is empty or full.

If the whole group jumps by 15%, suspect the scale, the units or the list before the animals. That warning needs no extra data.

## How well would it catch mistakes?

No farm records were used. [A small trial](../../design-lab/weight-estimates/trial.py) invents 200 herds of 100 growing cattle, using published South African Bonsmara averages and spread. It then plants typing mistakes. The range in each cell covers steady and erratic growers. Each limit is set so that 3 of every 100 correct weights are interrupted.

| Estimate from last weight and group change | 30 days | 60 days | 120 days |
| --- | --- | --- | --- |
| Typical miss | 2.5–4% | 4–5% | 6–7% |
| Limit needed | 8–14% | 12–18% | 21–24% |
| Swapped digits caught, such as 384 for 348 | 68–80% | 60–70% | 49–52% |
| One wrong digit caught | 47–55% | 42–48% | 34–36% |
| Missing digit, extra digit or slipped decimal caught | All | All | All |
| Another animal's weight caught | 40–61% | 26–44% | 14–20% |

- **The check helps and never proves a weight.** Most misses are small, such as 345 for 354. A weight from the wrong animal often looks normal, so confirming the tag still matters more.
- **One fixed limit will not do.** The 5% and 12% bands in the [weight recheck proposal](https://github.com/GerritSt/StockMan/blob/docs/design-weight-recheck/docs/research/recording-errors.md#testing-a-weight-prediction) interrupted 24–37% of correct entries at 60 days when used with the animal's own trend, and 10–21% with the group change. The limit has to widen with the time since the last weighing.
- **Without history,** the group average needs a limit near 25%. It catches slipped decimals and about half of swapped digits.

These results follow from the assumptions. They rank the methods and say little about one farm. The trial assumes one group of similar age, correct earlier weights and no calving, illness or change of feed. A mixed camp would do worse.

## What a farmer would see

**While weighing.** Nothing, when the entry looks right. When it does not, use the agreed [hidden re-entry](https://github.com/GerritSt/StockMan/blob/docs/design-weight-recheck/docs/adr/0010-weight-recheck.md). Never show the estimate before the weight is saved. A recorder who sees 348 may type 348.

**After saving.** "0017 · 348.5 kg · 9 kg ahead of its group." This is the everyday reward for recording.

**Weigh ten, know the camp.** Pick ten animals at random, weigh them, and see an estimate for the other ninety and a total for the camp. In the trial at 60 days a single animal was typically 4–6% out, while the total for the ninety was typically 1–2% out and missed by more than 4–5% one time in ten. The ten must be a fair mix. The first ten through the gate may not be.

**Guess the weight.** The farmer guesses, the scale answers, then StockMan shows its own guess. Keep a score over the day. It is fun, and it measures how good the estimates are on that farm. Keep it optional and separate from the entry field so a guess can never be saved as a weight.

**Falling behind.** List the animals that gained less than their group since last time. It uses the same sum and may be the most useful of all, because it points at an animal to look at. One weighing can mislead when an animal is empty or full, so show the dates and suggest a second look.

## Rules to keep

- Mark every estimate with "about", its date and what it is based on. Never store it as a weight, export it as one, or use it in a later estimate.
- Never use an estimate for a medicine dose, a sale weight or a withdrawal decision.
- Say "not enough to go on" when the last weight is old, the group changed, or the animal calved. In the trial, a 120-day-old weight was only slightly better than the group average.
- Work offline from weights already on the phone.

## Suggested order

1. **Show the change against the group after saving.** It is useful straight away and interrupts nobody.
2. **Record silently how far each estimate was from the scale,** for at least two weighings of a real group. This sets honest limits.
3. **Switch on the check** with limits that widen over time.
4. **Weigh ten, know the camp,** then the guessing game.

Leave photos until later. A six-year study found that a photo model did worse than simply guessing the average when tried on one later year's cattle. An app called Cattle Worth advertises 95–97% accuracy from one photo. That is the maker's claim.

AgriWebb already projects weights from the last weight and a daily gain. Its help pages do not mention checking entries against the group. Other products were not checked.

## What we need to know from the farm

How often are the same animals weighed, and do they stay in the same group between weighings? If it is once or twice a year, the check catches only gross mistakes, and weighing ten becomes the stronger idea. One past list with two weighings of the same animals would test all of this. Keep that list private and out of this repository.

## Sources read on 22 December 2026

- [Hadebe, 2018, North-West University](https://repository.nwu.ac.za/bitstreams/4f607563-2068-446a-b310-91d26f9dc142/download). South African Bonsmara records. Mean 219 kg at weaning, 250 kg at a year and 341.5 kg at 18 months. Within herd, year and season the spread is about 25, 29 and 37 kg, calculated from its variances. One weight predicts the next only loosely, with a correlation of 0.46 from weaning to a year and 0.53 from a year to 18 months. The table was read from extracted PDF text and should be checked against the original.
- [Lesosky and others, 2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3552367/). Chest girth in East African shorthorn zebu. The breed and size differ from South African beef cattle.
- [Goopy and others, 2017](https://www.publish.csiro.au/AN/fulltext/AN16577). Girth is not sensitive enough to follow seasonal changes in weight.
- [Meat & Livestock Australia, V.TEC.1731](https://www.mla.com.au/research-and-development/reports/2025/v.tec.1731---video-based-automated-cattle-weighing-system). 1,685 cattle, 6.06% average error from top and side cameras.
- [BoviShift](https://arxiv.org/pdf/2611.14476). Photo model error of 34 kg on known years and 64 kg on 2025 cattle, against 61 kg for guessing the average. It did better than the average on 2026 cattle.
- [Rangeland weighing review, University of Tennessee](https://plf.tennessee.edu/wp-content/uploads/sites/229/2024/01/Implications-for-daily-body-weight-data-on-beef-cattle-grazing-extensive-rangelands.pdf). It cites an initial loss of 3.5% of body weight within three hours (Heitschmidt, 1982). Weigh at a similar time each visit.
- [AgriWebb projected weights](https://help.agriwebb.com/en/articles/4848973-assumed-daily-gain-individuals) and [Cattle Worth](https://www.drovers.com/news/sizing-herd-how-ai-smartphone-app-replacing-cattle-scale).
