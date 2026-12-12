# Course: CSC410 Data Warehousing and Data Mining
# Unit 7: Hierarchical methods - agglomerative (AGNES) and divisive (DIANA)
# AGNES merges the closest clusters using single, complete or average
# linkage and prints the merge sequence and a text dendrogram; DIANA
# repeatedly splits the cluster with the largest diameter by moving out
# the "splinter group".
# Run: python3 dm_hierarchical_clustering.py

import math
from itertools import combinations

POINTS = {"A": (1, 1), "B": (1.5, 1.5), "C": (5, 5), "D": (3, 4), "E": (4, 4), "F": (3, 3.5)}


def d(a, b):
    return math.dist(POINTS[a], POINTS[b])


LINK = {"single": min, "complete": max, "average": lambda ds: sum(ds) / len(ds)}


def agnes(linkage):
    clusters = [frozenset(p) for p in POINTS]
    merges = []
    while len(clusters) > 1:
        dist, a, b = min((LINK[linkage]([d(x, y) for x in a for y in b]), a, b)
                         for a, b in combinations(clusters, 2))
        merges.append((dist, a, b))
        clusters = [c for c in clusters if c not in (a, b)] + [a | b]
    return merges


def diana(cluster):
    cluster = set(cluster)
    avg = lambda x, group: sum(d(x, y) for y in group if y != x) / max(1, len(group) - (x in group))
    splinter = {max(cluster, key=lambda x: avg(x, cluster))}
    rest = cluster - splinter
    moved = True
    while moved and len(rest) > 1:
        moved = False
        best = max(rest, key=lambda x: avg(x, rest) - avg(x, splinter))
        if avg(best, rest) - avg(best, splinter) > 0:
            splinter.add(best)
            rest.remove(best)
            moved = True
    return sorted(splinter), sorted(rest)


if __name__ == "__main__":
    for linkage in LINK:
        print(f"AGNES with {linkage} linkage:")
        for dist, a, b in agnes(linkage):
            print(f"   merge {''.join(sorted(a)):>6} + {''.join(sorted(b)):<6} at distance {dist:.3f}")
    print("\nText dendrogram (single linkage, height = merge distance):")
    for dist, a, b in agnes("single"):
        print(f"   {dist:5.2f} |" + "-" * int(dist * 8) + f" {''.join(sorted(a | b))}")
    print("\nDIANA (divisive):")
    queue = [sorted(POINTS)]
    while queue:
        c = max(queue, key=lambda c: max((d(x, y) for x, y in combinations(c, 2)), default=0))
        queue.remove(c)
        if len(c) < 2:
            continue
        s, r = diana(c)
        print(f"   split {''.join(c):>6} -> {''.join(s)} | {''.join(r)}")
        queue += [s, r]
