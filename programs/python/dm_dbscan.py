# Course: CSC410 Data Warehousing and Data Mining
# Unit 7: Density-based clustering - DBSCAN
# Points with at least MinPts neighbours within Eps are core points;
# clusters grow by density-reachability from core points; border points
# join a cluster, the rest are noise. Finds two crescent-shaped clusters
# that k-means cannot separate.
# Run: python3 dm_dbscan.py [eps] [min_pts]   (default: 0.3 4)

import math
import random
import sys

rng = random.Random(3)
DATA = []
for i in range(40):                                   # two interleaved half-moons
    t = math.pi * i / 39
    DATA.append((math.cos(t) + rng.gauss(0, 0.06), math.sin(t) + rng.gauss(0, 0.06)))
    DATA.append((1 - math.cos(t) + rng.gauss(0, 0.06), 0.5 - math.sin(t) + rng.gauss(0, 0.06)))
DATA += [(-1.2, -0.8), (2.4, 1.2), (0.5, 2.0)]        # noise


def dbscan(data, eps, min_pts):
    labels = [None] * len(data)                       # None = unvisited, -1 = noise
    neighbours = lambda i: [j for j in range(len(data)) if math.dist(data[i], data[j]) <= eps]
    cluster = 0
    for i in range(len(data)):
        if labels[i] is not None:
            continue
        nb = neighbours(i)
        if len(nb) < min_pts:
            labels[i] = -1
            continue
        labels[i] = cluster
        seeds = list(nb)
        while seeds:
            j = seeds.pop()
            if labels[j] == -1:
                labels[j] = cluster                   # border point
            if labels[j] is not None:
                continue
            labels[j] = cluster
            nbj = neighbours(j)
            if len(nbj) >= min_pts:                   # j is core: expand
                seeds.extend(nbj)
        cluster += 1
    return labels, cluster


if __name__ == "__main__":
    eps = float(sys.argv[1]) if len(sys.argv) > 1 else 0.3
    min_pts = int(sys.argv[2]) if len(sys.argv) > 2 else 4
    labels, n = dbscan(DATA, eps, min_pts)
    print(f"Eps = {eps}, MinPts = {min_pts}: {n} clusters, {labels.count(-1)} noise points")
    for c in range(n):
        print(f"   cluster {c}: {labels.count(c)} points")
    grid = [[" " for _ in range(50)] for _ in range(18)]
    for (x, y), l in zip(DATA, labels):
        col, row = round((x + 1.4) * 12.5), round((2.2 - y) * 5.5)
        if 0 <= row < 18 and 0 <= col < 50:
            grid[row][col] = "*" if l == -1 else "AB"[l] if l < 2 else str(l)
    print("Map (A, B = clusters, * = noise):")
    print("\n".join("   |" + "".join(r) for r in grid))
