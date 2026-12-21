"""Compare ways to estimate today's weight on invented herds. Not field evidence.

Run: python3 design-lab/weight-estimates/trial.py   (needs numpy)

Published figures used, all from a South African Bonsmara dataset (Hadebe 2018):
mean weights at weaning, a year and 18 months, the spread between animals of the
same herd, year and season (about 11.5%), and how strongly one weight tells you
the next one about 165 days later (correlation about 0.5). The study does not say
how that link fades over shorter gaps, so two shapes bracket it. Everything else
is an assumption: 2% gut fill per animal and 2% for the whole group on a day.
"""
import numpy as np

HERDS, ANIMALS, PAST = 200, 100, 3
SPREAD, FILL, GROUP_DAY = 0.115, 0.02, 0.02
LINK = {
    "steady growers": lambda days: np.exp(-((days / 198.0) ** 2)),
    "erratic growers": lambda days: np.exp(-days / 238.0),
}
rng = np.random.default_rng(11)


def herd(gap, link):
    """Three past weighings and today's, for one group of similar age and sex."""
    t = np.arange(PAST + 1) * gap
    first = rng.uniform(205, 540 - gap * PAST) if gap * PAST < 335 else 205
    mean = np.interp(first + t, [205, 365, 540, 900], [219, 250, 341.5, 430])
    cov = link(np.abs(t[:, None] - t[None, :])) * (SPREAD**2 - FILL**2)
    animal = rng.multivariate_normal(np.zeros(PAST + 1), cov, ANIMALS)
    day = 1 + rng.normal(0, GROUP_DAY, PAST + 1)
    return np.rint(mean * (1 + animal) * day * (1 + rng.normal(0, FILL, animal.shape)))


def estimates(w):
    today, last, first = w[:, -1], w[:, -2], w[:, 0]
    change = today / last
    others = lambda i: np.delete(change, i)
    sample = rng.permutation(ANIMALS)[:10]
    by_sample = last * np.median(change[sample])
    by_sample[sample] = np.nan  # score only the animals left unweighed
    return {
        "average of the group today": (today.sum() - today) / (ANIMALS - 1),
        "own last weight": last,
        "own trend, 3 weights": last + (last - first) / (PAST - 1),
        "own last x group change": last * np.array([np.median(others(i)) for i in range(ANIMALS)]),
        "own last x change of 10 sampled": by_sample,
    }


def swaps(value):
    s = str(int(value))
    return [
        int(s[:p] + s[p + 1] + s[p] + s[p + 2:])
        for p in range(len(s) - 1)
        if s[p] != s[p + 1] and not (p == 0 and s[1] == "0")
    ]


def wrong_digits(value):
    s = str(int(value))
    return [
        int(s[:p] + d + s[p + 1:])
        for p in range(len(s)) for d in "0123456789"
        if d != s[p] and not (p == 0 and d == "0")
    ]


def slipped(value):
    """A digit too many or too few, or a misplaced decimal."""
    s = str(int(value))
    return [value * 10, value / 10] + [int(s[:p] + s[p + 1:]) for p in range(len(s))]


def two_bands(typed, estimate):
    """The rule proposed in docs/research/recording-errors.md."""
    off = abs(typed / estimate - 1)
    if off <= 0.05 or off > 0.12:
        return off > 0.12
    return any(
        abs(s / estimate - 1) <= 0.05 and abs(s - estimate) <= abs(typed - estimate) / 2
        for s in swaps(typed)
    )


def trial(gap, name):
    pairs, total = {}, []
    for _ in range(HERDS):
        w = herd(gap, LINK[name])
        today = w[:, -1]
        neighbour = np.roll(today, 1)
        for method, est in estimates(w).items():
            if "sampled" in method:
                left = ~np.isnan(est)
                total.append(abs(est[left].sum() / today[left].sum() - 1))
            out = pairs.setdefault(method, {k: [] for k in ("correct", "swap", "digit", "slip", "neighbour")})
            for i in np.flatnonzero(~np.isnan(est)):
                e = est[i]
                out["correct"].append((today[i], e))
                out["neighbour"].append((neighbour[i], e))
                for kind, make in (("swap", swaps), ("digit", wrong_digits), ("slip", slipped)):
                    out[kind] += [(x, e) for x in make(today[i])]
    print(f"\n{gap} days between weighings, {name}")
    print("  typical = median miss | within 10% | limit that stops 3 of 100 correct entries,")
    print("  then % caught at that limit | two bands: % of correct entries stopped, % swaps caught")
    for method, out in pairs.items():
        off = {k: np.abs(np.array(v)[:, 0] / np.array(v)[:, 1] - 1) for k, v in out.items()}
        limit = np.quantile(off["correct"], 0.97)
        caught = "  ".join(f"{k} {100 * np.mean(off[k] > limit):3.0f}" for k in ("swap", "digit", "slip", "neighbour"))
        bands = [100 * np.mean([two_bands(a, b) for a, b in out[k]]) for k in ("correct", "swap")]
        print(
            f"  {method:32s}{100 * np.median(off['correct']):5.1f}% |{100 * np.mean(off['correct'] < 0.1):4.0f} |"
            f"{100 * limit:4.0f}%  {caught} |{bands[0]:4.0f} {bands[1]:4.0f}"
        )
    print(f"  total kg of the 90 not weighed: typical miss {100 * np.median(total):.1f}%, 9 in 10 within {100 * np.quantile(total, 0.9):.1f}%")


if __name__ == "__main__":
    for shape in LINK:
        for days in (30, 60, 120):
            trial(days, shape)
