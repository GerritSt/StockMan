"""How often would a fixed 12% limit stop a correct weight, for three simple rules?

Run: python3 design-lab/weight-estimates/simple_rule.py   (needs numpy)

Uses the invented herds of combined.py, all growing animals. Not field evidence.
"""
import numpy as np
from combined import herd
from trial import LINK, swaps

HERDS, LIMIT, BEFORE = 100, 0.12, 10


def expected(w):
    today, last, earlier = w[:, -1], w[:, -2], w[:, -3]
    change = today / last
    seen = [np.median(change[i - BEFORE:i]) if i >= BEFORE else np.nan for i in range(len(w))]
    return {
        "own gain between last two": last + (last - earlier),
        "last weight": last,
        "last weight + 10 before": last * np.array(seen),
    }


def trial(gap):
    correct, swapped = {}, {}
    for link in LINK.values():
        for mixed in (True, False):
            for _ in range(HERDS):
                w = herd(gap, link, mixed)[0]
                for name, e in expected(w).items():
                    pairs = [(v, x) for v, x in zip(w[:, -1], e) if not np.isnan(x)]
                    correct.setdefault(name, []).extend(abs(v / x - 1) for v, x in pairs)
                    swapped.setdefault(name, []).extend(abs(s / x - 1) for v, x in pairs for s in swaps(v))
    for name, off in correct.items():
        print(f"{gap:4d} days  {name:26s} correct stopped {100 * np.mean(np.array(off) > LIMIT):3.0f}%"
              f"  swaps caught {100 * np.mean(np.array(swapped[name]) > LIMIT):3.0f}%"
              f"  limit for 3 in 100: {100 * np.quantile(off, 0.97):3.0f}%")


if __name__ == "__main__":
    for days in (30, 60, 120):
        trial(days)
