# Course: CSC385 Cognitive Science
# Unit 6: Attention and perception experiments - signal detection theory
# Simulates a detection experiment (faint tone present/absent) for a
# liberal, neutral and conservative observer, computes hit and false-alarm
# rates, sensitivity d' = z(H) - z(F) and criterion c, and prints the ROC
# curve with its area (AUC) compared with the theoretical Phi(d'/sqrt 2).
# Run: python3 cog_signal_detection_theory.py

import random
from statistics import NormalDist

Z = NormalDist()
D_PRIME = 1.5


def experiment(criterion, n=2000, seed=0):
    rng = random.Random(seed)
    hits = sum(rng.gauss(D_PRIME, 1) > criterion for _ in range(n))    # signal trials
    fas = sum(rng.gauss(0, 1) > criterion for _ in range(n))           # noise trials
    return hits / n, fas / n


if __name__ == "__main__":
    print(f"true d' = {D_PRIME}")
    print(f"{'observer':13} {'criterion':>9} {'hit rate':>8} {'FA rate':>8} {'d prime':>8} {'c':>6}")
    for name, k in (("liberal", 0.25), ("neutral", 0.75), ("conservative", 1.4)):
        h, f = experiment(k)
        d = Z.inv_cdf(h) - Z.inv_cdf(f)
        c = -(Z.inv_cdf(h) + Z.inv_cdf(f)) / 2
        print(f"{name:13} {k:9.2f} {h:8.3f} {f:8.3f} {d:8.3f} {c:+6.2f}")
    print("Hit and false-alarm rates change with the criterion; d' stays the same.\n")

    print("ROC curve (criterion swept from -2 to 4):")
    pts = sorted((1 - Z.cdf(k), 1 - NormalDist(D_PRIME, 1).cdf(k))
                 for k in [x / 4 for x in range(-8, 17)])
    pts = [(0.0, 0.0)] + pts + [(1.0, 1.0)]
    for fa, hit in pts[::3]:
        print(f"  FA={fa:.3f} hit={hit:.3f} |{'#' * round(hit * 40)}")
    auc = sum((x2 - x1) * (y1 + y2) / 2 for (x1, y1), (x2, y2) in zip(pts, pts[1:]))
    print(f"area under ROC (trapezoid) = {auc:.3f}; theory Phi(d'/sqrt(2)) = "
          f"{Z.cdf(D_PRIME / 2 ** 0.5):.3f}")
