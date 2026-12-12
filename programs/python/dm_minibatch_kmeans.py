# Course: CSC410 Data Warehousing and Data Mining
# Unit 7: Mini-batch k-means
# Instead of all points per iteration, each step takes a random batch,
# assigns it to the nearest centres and moves each centre toward its
# points with a per-centre learning rate 1/count. Compares SSE and the
# number of distance computations with full k-means on 3000 points.
# Run: python3 dm_minibatch_kmeans.py

import math
import random

rng = random.Random(5)
TRUE = [(0, 0), (6, 1), (3, 6)]
DATA = [(rng.gauss(cx, 1), rng.gauss(cy, 1)) for cx, cy in TRUE for _ in range(1000)]
K = 3


def sse(centres):
    return sum(min(math.dist(p, c) ** 2 for c in centres) for p in DATA)


def full_kmeans(init, iters=10):
    c, ops = [list(x) for x in init], 0
    for _ in range(iters):
        groups = [[] for _ in range(K)]
        for p in DATA:
            groups[min(range(K), key=lambda j: math.dist(p, c[j]))].append(p)
            ops += K
        c = [[sum(v) / len(g) for v in zip(*g)] if g else c[j] for j, g in enumerate(groups)]
    return c, ops


def minibatch_kmeans(init, batch=100, steps=30):
    c, counts, ops = [list(x) for x in init], [0] * K, 0
    for _ in range(steps):
        sample = rng.sample(DATA, batch)
        for p in sample:
            j = min(range(K), key=lambda j: math.dist(p, c[j]))
            ops += K
            counts[j] += 1
            eta = 1 / counts[j]                  # per-centre learning rate
            c[j] = [(1 - eta) * a + eta * b for a, b in zip(c[j], p)]
    return c, ops


if __name__ == "__main__":
    init = rng.sample(DATA, K)
    fc, fops = full_kmeans(init)
    mc, mops = minibatch_kmeans(init)
    print(f"{'method':18}{'distance calcs':>15}{'SSE':>12}  centres")
    for name, c, ops in (("full k-means", fc, fops), ("mini-batch (100)", mc, mops)):
        print(f"{name:18}{ops:15}{sse(c):12.1f}  " +
              " ".join(f"({x:.2f},{y:.2f})" for x, y in sorted(c)))
    print(f"Mini-batch used {mops / fops:.1%} of the work for a slightly higher SSE.")
