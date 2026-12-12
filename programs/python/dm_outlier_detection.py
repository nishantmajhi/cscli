# Course: CSC410 Data Warehousing and Data Mining
# Unit 7: Outlier analysis
# Statistical (z-score > 3 and Tukey's IQR fences), distance-based
# (DB(p, D): fewer than p fraction of points within distance D) and
# density-based (local outlier factor, LOF) detection on transaction data.
# Run: python3 dm_outlier_detection.py

import math
import random
from statistics import mean, pstdev

rng = random.Random(9)
AMOUNTS = [round(rng.gauss(2000, 400)) for _ in range(40)] + [6500, 150]
POINTS = [(rng.gauss(0, 1), rng.gauss(0, 1)) for _ in range(30)] + \
         [(rng.gauss(6, 0.2), rng.gauss(6, 0.2)) for _ in range(10)] + [(3, 3), (6.9, 5.2)]


def quartiles(x):
    s = sorted(x)
    q = lambda f: s[int(f * (len(s) - 1))]
    return q(0.25), q(0.75)


def knn_dist(i, k):
    return sorted(math.dist(POINTS[i], p) for j, p in enumerate(POINTS) if j != i)[:k]


def lof(k=4):
    n = len(POINTS)
    neigh = [sorted((j for j in range(n) if j != i), key=lambda j: math.dist(POINTS[i], POINTS[j]))[:k]
             for i in range(n)]
    kdist = [math.dist(POINTS[i], POINTS[neigh[i][-1]]) for i in range(n)]
    reach = lambda i, j: max(kdist[j], math.dist(POINTS[i], POINTS[j]))
    lrd = [1 / (sum(reach(i, j) for j in neigh[i]) / k) for i in range(n)]
    return [sum(lrd[j] for j in neigh[i]) / k / lrd[i] for i in range(n)]


if __name__ == "__main__":
    m, s = mean(AMOUNTS), pstdev(AMOUNTS)
    print(f"Transaction amounts: mean {m:.0f}, sd {s:.0f}")
    print("z-score > 3       :", [a for a in AMOUNTS if abs(a - m) / s > 3])
    q1, q3 = quartiles(AMOUNTS)
    lo, hi = q1 - 1.5 * (q3 - q1), q3 + 1.5 * (q3 - q1)
    print(f"IQR fences [{lo:.0f}, {hi:.0f}]:", [a for a in AMOUNTS if a < lo or a > hi])

    D, p = 1.5, 0.95
    db = [i for i in range(len(POINTS))
          if sum(math.dist(POINTS[i], q) > D for q in POINTS) / len(POINTS) >= p]
    print(f"\nDistance-based DB({p}, {D}) outliers:", [tuple(round(v, 2) for v in POINTS[i]) for i in db])
    scores = lof()
    top = sorted(range(len(POINTS)), key=lambda i: -scores[i])[:4]
    print("Highest LOF scores (LOF >> 1 = outlier):")
    for i in top:
        print(f"   point ({POINTS[i][0]:5.2f}, {POINTS[i][1]:5.2f})  LOF {scores[i]:.2f}")
    print("(6.9, 5.2) is near the dense cluster at (6, 6) but far relative to its"
          " density: LOF catches local outliers.")
