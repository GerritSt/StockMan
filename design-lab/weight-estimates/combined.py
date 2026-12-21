"""Does combining type, sex, age, own growth and the group beat each on its own?

Run: python3 design-lab/weight-estimates/combined.py   (needs numpy)

Invented herds only. Type curves use South African breed averages at 205, 365 and
540 days (Scholtz and others, 2000, quoted by FAO). Every invented farm differs from
those averages, because a real one will. The estimate never sees the farm's true
curve or how erratic its animals are. The adult weights, sex difference and size of
the farm's departure from the averages are assumptions. See trial.py for the rest.
"""
import numpy as np
from trial import FILL, GROUP_DAY, LINK, PAST, SPREAD, slipped, swaps, wrong_digits

HERDS, ANIMALS = 150, 100
AGES = [0, 205, 365, 540, 1500, 4000]
CURVES = np.log([[36, 214, 248, 325, 490, 490], [26, 155, 178, 239, 365, 365], [35, 215, 263, 353, 495, 495]])
rng = np.random.default_rng(5)


def curve(kind, male, age):
    base = np.array([np.interp(a, AGES, CURVES[k]) for k, a in zip(kind, age)])
    return base + male * np.interp(age, [0, 205, 540], [0.03, 0.06, 0.12])


def herd(gap, link, mixed):
    n = ANIMALS
    kind = rng.choice(3, n, p=[0.5, 0.3, 0.2]) if mixed else np.zeros(n, int)
    male = rng.integers(0, 2, n) if mixed else np.zeros(n, int)
    age0 = 205 + rng.uniform(-45, 45, n) + (365 * (rng.random(n) < 0.3) if mixed else 0)
    t = np.arange(PAST + 1) * gap
    published = np.array([curve(kind, male, age0 + d) for d in t]).T
    farm = rng.normal(0, 0.08) + rng.normal(0, 0.05, 3)[kind] + rng.normal(0, 0.03) * male
    farm = farm[:, None] + rng.normal(0, 0.05) * (age0[:, None] + t - 365) / 365
    cov = link(np.abs(t[:, None] - t[None, :])) * (SPREAD**2 - FILL**2)
    animal = rng.multivariate_normal(np.zeros(PAST + 1), cov, n)
    season = np.cumsum(rng.normal(0, 0.05 * np.sqrt(gap / 60), PAST + 1))  # good and dry spells
    day = season + rng.normal(0, GROUP_DAY, PAST + 1)
    w = np.exp(published + farm + animal + day + rng.normal(0, FILL, animal.shape))
    return np.rint(w), published, animal[:, -1], kind, male, age0


def weights(gap, count):
    """How much each past weight tells us, using a middle guess at the link."""
    link = lambda d: (LINK["steady growers"](d) + LINK["erratic growers"](d)) / 2
    t = np.arange(PAST + 1)[-count - 1:] * gap
    cov = link(np.abs(t[:, None] - t[None, :])) * (SPREAD**2 - FILL**2) + np.eye(count + 1) * FILL**2
    return np.linalg.solve(cov[:-1, :-1], cov[:-1, -1])


def others(x):
    """Average of everyone else, so an entry never helps to approve itself."""
    return (x.sum() - x) / (len(x) - 1)


def fit(x, y):
    """Learn this farm's correction by type, sex and age, pulled towards the averages."""
    pull = np.diag([1e-6] + [2.0] * (x.shape[1] - 1))
    return np.linalg.solve(x.T @ x + pull, x.T @ y)


def estimates(w, published, gap, kind, male, age0):
    y, t = np.log(w), np.arange(PAST + 1) * gap
    design = lambda j: np.column_stack(
        [np.ones(len(y)), kind == 1, kind == 2, male, (age0 + t[j] - 365) / 365]).astype(float)
    # Each past day: how far was the animal from others of its type, sex and age?
    gaps = np.array([y[:, j] - published[:, j] - design(j) @ fit(design(j), y[:, j] - published[:, j])
                     for j in range(PAST)]).T
    # The farm's correction from past days, then today's shift from the other animals.
    past = np.mean([fit(design(j), y[:, j] - published[:, j]) for j in range(PAST)], axis=0)
    expected = published[:, -1] + design(PAST) @ past
    finish = lambda e: np.exp(e + others(y[:, -1] - e))
    plain = y[:, :-1] - y[:, :-1].mean(axis=0)
    change = y[:, -1] - y[:, -2]
    out = {
        "type, sex and age, published": np.exp(published[:, -1]),
        "type, sex, age + group today": finish(expected),
        "own trajectory": np.exp(y[:, -2] + (y[:, -2] - y[:, 0]) / (PAST - 1)),
        "own last weight + group today": np.exp(y[:, -2] + others(change)),
        "all, without type, sex and age": finish(plain @ weights(gap, PAST)),
        "all, without group today": np.exp(expected + gaps @ weights(gap, PAST)),
        "all, last weight only": finish(expected + gaps[:, -1:] @ weights(gap, 1)),
        "ALL COMBINED": finish(expected + gaps @ weights(gap, PAST)),
    }
    return out


def trial(gap, shape, mixed):
    off, caught, slow = {}, {}, {}
    for _ in range(HERDS):
        w, published, truth, *traits = herd(gap, LINK[shape], mixed)
        est, today = estimates(w, published, gap, *traits), w[:, -1]
        light = set(np.argsort(truth)[:10])
        for name, e in est.items():
            off.setdefault(name, []).append(np.abs(today / e - 1))
            slow.setdefault(name, []).append(len(light & set(np.argsort(today / e)[:10])) * 10)
            c = caught.setdefault(name, {"swap": [], "digit": [], "slip": [], "neighbour": []})
            c["neighbour"].append(np.abs(np.roll(today, 1) / e - 1))
            for key, make in (("swap", swaps), ("digit", wrong_digits), ("slip", slipped)):
                c[key].append(np.concatenate([np.abs(np.array(make(v), float) / x - 1) for v, x in zip(today, e)]))
    print(f"\n{'Mixed' if mixed else 'Similar'} animals, {gap} days, {shape}")
    print("  method | typical miss | within 10% | limit for 3 false alarms in 100 | caught: swap digit slip neighbour | light animals found")
    for name in off:
        o = np.concatenate(off[name])
        limit = np.quantile(o, 0.97)
        got = " ".join(f"{100 * np.mean(np.concatenate(v) > limit):4.0f}" for v in caught[name].values())
        print(f"  {name:32s}{100 * np.median(o):5.1f}% {100 * np.mean(o < 0.1):4.0f} {100 * limit:4.0f}% |{got} |{np.mean(slow[name]):4.0f}")


if __name__ == "__main__":
    for mixed in (True, False):
        for shape in LINK:
            for days in (30, 60, 120):
                trial(days, shape, mixed)
