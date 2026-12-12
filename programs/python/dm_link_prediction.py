# Course: CSC410 Data Warehousing and Data Mining
# Unit 8: Link mining - predicting links (positive and negative)
# Scores non-adjacent pairs by common neighbours, Jaccard, Adamic-Adar
# and preferential attachment; evaluates by hiding some edges. For signed
# networks, predicts the sign of a hidden edge from balance with common
# neighbours.
# Run: python3 dm_link_prediction.py

import math
import random
from itertools import combinations

rng = random.Random(4)
EDGES = [(0, 1), (0, 2), (1, 2), (1, 3), (2, 3), (3, 4), (4, 5), (4, 6), (5, 6), (5, 7),
         (6, 7), (7, 8), (8, 9), (8, 10), (9, 10), (2, 4), (6, 8), (0, 3), (5, 8)]
SIGNED = {(0, 1): 1, (0, 2): 1, (1, 2): 1, (1, 3): -1, (2, 3): -1, (0, 3): -1, (3, 4): 1}


def graph(edges):
    g = {n: set() for e in EDGES for n in e}
    for a, b in edges:
        g[a].add(b)
        g[b].add(a)
    return g


SCORES = {
    "common neighbours": lambda g, a, b: len(g[a] & g[b]),
    "Jaccard": lambda g, a, b: len(g[a] & g[b]) / len(g[a] | g[b]) if g[a] | g[b] else 0,
    "Adamic-Adar": lambda g, a, b: sum(1 / math.log(len(g[z])) for z in g[a] & g[b] if len(g[z]) > 1),
    "preferential attach.": lambda g, a, b: len(g[a]) * len(g[b]),
}

if __name__ == "__main__":
    edges = EDGES[:]
    rng.shuffle(edges)
    hidden, train = set(edges[:4]), edges[4:]
    g = graph(train)
    cands = [(a, b) for a, b in combinations(sorted(g), 2) if b not in g[a]]
    print("Hidden edges:", sorted(hidden))
    for name, f in SCORES.items():
        ranked = sorted(cands, key=lambda e: -f(g, *e))[:4]
        hits = sum(tuple(sorted(e)) in hidden for e in ranked)
        print(f"{name:21} top-4 {ranked}  precision@4 = {hits / 4:.2f}")
    print("\nSign prediction by balance (hide edge (0, 3)):")
    known = {k: v for k, v in SIGNED.items() if k != (0, 3)}
    s = lambda a, b: known.get((a, b)) or known.get((b, a))
    votes = [s(0, z) * s(z, 3) for z in range(5) if s(0, z) and s(z, 3)]
    print(f"   paths through common neighbours give sign products {votes}")
    pred = 1 if sum(votes) > 0 else -1
    print(f"   predicted sign {pred:+d}, true sign {SIGNED[(0, 3)]:+d}")
