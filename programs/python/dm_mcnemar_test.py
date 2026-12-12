# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Comparing two classifiers - McNemar's test
# Runs two classifiers (1-NN and a nearest-centroid classifier) on the
# same test set, counts the discordant pairs n01 (A wrong, B right) and
# n10 (A right, B wrong) and computes chi^2 = (|n01 - n10| - 1)^2 / (n01 + n10);
# compares with 3.841 (alpha = 0.05, 1 degree of freedom).
# Run: python3 dm_mcnemar_test.py

import math
import random

rng = random.Random(21)


def sample(n):
    out = []
    for _ in range(n):
        c = rng.choice("AB")
        r = rng.gauss(1.0 if c == "A" else 2.2, 0.35)        # ring-shaped classes
        t = rng.uniform(0, 2 * math.pi)
        out.append(((r * math.cos(t), r * math.sin(t)), c))
    return out


TRAIN, TEST = sample(150), sample(200)


def one_nn(x):
    return min(TRAIN, key=lambda r: math.dist(r[0], x))[1]


CENT = {c: tuple(sum(p[0][i] for p in TRAIN if p[1] == c) / sum(p[1] == c for p in TRAIN)
                 for i in range(2)) for c in "AB"}


def centroid(x):
    return min(CENT, key=lambda c: math.dist(CENT[c], x))


if __name__ == "__main__":
    a_ok = [one_nn(x) == y for x, y in TEST]
    b_ok = [centroid(x) == y for x, y in TEST]
    n00 = sum(not a and not b for a, b in zip(a_ok, b_ok))
    n01 = sum(not a and b for a, b in zip(a_ok, b_ok))
    n10 = sum(a and not b for a, b in zip(a_ok, b_ok))
    n11 = sum(a and b for a, b in zip(a_ok, b_ok))
    print(f"Accuracy: 1-NN {sum(a_ok) / len(TEST):.3f}, nearest centroid {sum(b_ok) / len(TEST):.3f}")
    print("Contingency table           B correct   B wrong")
    print(f"   A (1-NN) correct      {n11:10}{n10:10}")
    print(f"   A (1-NN) wrong        {n01:10}{n00:10}")
    chi = (abs(n01 - n10) - 1) ** 2 / (n01 + n10) if n01 + n10 else 0.0
    print(f"McNemar chi^2 = (|{n01} - {n10}| - 1)^2 / ({n01} + {n10}) = {chi:.3f}")
    print("Significant difference at 5% level" if chi > 3.841 else
          "No significant difference at 5% level")
