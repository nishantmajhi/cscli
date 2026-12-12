# Course: CSC410 Data Warehousing and Data Mining
# Unit 3: Data reduction - PCA, sampling and histograms
# Principal component analysis by hand (covariance matrix, eigenvectors by
# power iteration with deflation), keeping the components that explain 95%
# of variance; simple random sampling with/without replacement, stratified
# sampling, and an equal-width histogram as a numerosity reduction.
# Run: python3 dm_data_reduction.py

import math
import random

rng = random.Random(10)
# 3-D data that really lies near a 2-D plane: z ~ x + y
DATA = []
for _ in range(60):
    x, y = rng.gauss(0, 3), rng.gauss(0, 1)
    DATA.append((x, y, x + y + rng.gauss(0, 0.3)))


def covariance(rows):
    n, d = len(rows), len(rows[0])
    mean = [sum(r[j] for r in rows) / n for j in range(d)]
    return mean, [[sum((r[i] - mean[i]) * (r[j] - mean[j]) for r in rows) / (n - 1)
                   for j in range(d)] for i in range(d)]


def eigen(M, k, iters=300):
    n, M, out = len(M), [r[:] for r in M], []
    for _ in range(k):
        v = [1.0] * n
        for _ in range(iters):
            w = [sum(M[i][j] * v[j] for j in range(n)) for i in range(n)]
            s = math.sqrt(sum(x * x for x in w))
            v = [x / s for x in w]
        lam = sum(v[i] * sum(M[i][j] * v[j] for j in range(n)) for i in range(n))
        out.append((lam, v))
        M = [[M[i][j] - lam * v[i] * v[j] for j in range(n)] for i in range(n)]
    return out


if __name__ == "__main__":
    mean, C = covariance(DATA)
    pairs = eigen(C, 3)
    total = sum(l for l, _ in pairs)
    print("Principal components (eigenvalue, explained variance, direction):")
    cum = 0.0
    for i, (l, v) in enumerate(pairs, 1):
        cum += l / total
        print(f"   PC{i}: {l:7.3f}  {l / total:6.1%}  cumulative {cum:6.1%}  "
              f"[{', '.join(f'{x:6.3f}' for x in v)}]")
    keep = next(i for i in range(1, 4) if sum(l for l, _ in pairs[:i]) / total >= 0.95)
    print(f"Keep {keep} components (>= 95% of variance): 3 attributes -> {keep}")
    r = DATA[0]
    proj = [sum((r[j] - mean[j]) * pairs[c][1][j] for j in range(3)) for c in range(keep)]
    print(f"First tuple {tuple(round(x, 2) for x in r)} -> {[round(x, 3) for x in proj]}")

    ids = list(range(1, 21))
    print("\nSRSWOR of 5:", sorted(rng.sample(ids, 5)))
    print("SRSWR of 5 :", sorted(rng.choice(ids) for _ in range(5)))
    strata = {"youth": ids[:12], "middle": ids[12:18], "senior": ids[18:]}
    print("Stratified 25% sample:", {k: sorted(rng.sample(v, max(1, len(v) // 4)))
                                     for k, v in strata.items()})
    prices = [1, 1, 5, 5, 5, 8, 8, 10, 10, 10, 12, 14, 14, 14, 15, 15, 15, 15, 18, 18, 18, 18,
              20, 20, 20, 21, 21, 21, 21, 25, 25, 25, 25, 25, 28, 28, 30, 30, 30]
    print(f"\nHistogram reduction of {len(prices)} prices into 3 equal-width buckets:")
    for lo in (1, 11, 21):
        c = sum(lo <= p <= lo + 9 for p in prices)
        print(f"   {lo:2}-{lo + 9:2}: {'#' * c} {c}")
