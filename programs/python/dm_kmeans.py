# Course: CSC410 Data Warehousing and Data Mining
# Unit 7: Partitioning methods - k-means and k-means++
# Lloyd's k-means (assign to nearest centre, recompute means, repeat
# until no change) with random initialisation vs k-means++ seeding
# (next centre chosen with probability proportional to D(x)^2); compares
# the within-cluster sum of squares (SSE) and draws the clusters.
# Run: python3 dm_kmeans.py

import math
import random

rng = random.Random(12)
CENTRES = [(2, 2), (8, 3), (5, 8), (9, 9)]
DATA = [(rng.gauss(cx, 0.8), rng.gauss(cy, 0.8)) for cx, cy in CENTRES for _ in range(15)]
K = 4


def kmeans(data, centres, max_iter=100):
    for it in range(1, max_iter + 1):
        assign = [min(range(len(centres)), key=lambda c: math.dist(p, centres[c])) for p in data]
        new = []
        for c in range(len(centres)):
            pts = [p for p, a in zip(data, assign) if a == c]
            new.append(tuple(sum(v) / len(pts) for v in zip(*pts)) if pts else centres[c])
        if new == centres:
            break
        centres = new
    sse = sum(math.dist(p, centres[a]) ** 2 for p, a in zip(data, assign))
    return centres, assign, sse, it


def random_init(data, k, r):
    return r.sample(data, k)


def kmeanspp_init(data, k, r):
    centres = [r.choice(data)]
    while len(centres) < k:
        d2 = [min(math.dist(p, c) ** 2 for c in centres) for p in data]
        centres.append(r.choices(data, weights=d2)[0])
    return centres


def draw(data, assign, centres):
    grid = [["." for _ in range(46)] for _ in range(12)]
    for p, a in zip(data, assign):
        x, y = round(p[0] * 4), round(p[1])
        if 0 <= x < 46 and 0 <= y < 12:
            grid[11 - y][x] = "abcdefgh"[a]
    for i, c in enumerate(centres):
        grid[11 - round(c[1])][round(c[0] * 4)] = "ABCDEFGH"[i]
    print("\n".join("   " + "".join(r) for r in grid))


if __name__ == "__main__":
    for name, init in (("random init", random_init), ("k-means++", kmeanspp_init)):
        sses = []
        for trial in range(5):
            _, _, sse, _ = kmeans(DATA, init(DATA, K, random.Random(trial)))
            sses.append(round(sse, 1))
        print(f"{name:12} SSE over 5 seeds: {sses}")
    centres, assign, sse, it = kmeans(DATA, kmeanspp_init(DATA, K, random.Random(0)))
    print(f"\nk-means++ run: converged in {it} iterations, SSE {sse:.2f}")
    for c in centres:
        print(f"   centre ({c[0]:.2f}, {c[1]:.2f})")
    draw(DATA, assign, centres)
