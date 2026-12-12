# Course: CSC413 Information Retrieval
# Unit 8: Text clustering - k-means, k-medoids and hierarchical agglomerative
# Clusters short documents represented as TF-IDF unit vectors with
# spherical k-means (cosine, farthest-first seeding), k-medoids (a real document as each centre)
# and single/complete-link agglomerative clustering (prints the merges).
# Run: python3 ir_text_clustering.py

import math
import re
from collections import Counter

DOCS = ["cricket match nepal wins", "nepal cricket team wins series", "football match goal wins",
        "stock market shares fall", "share market index rises", "bank interest rates market",
        "monsoon rain floods valley", "heavy rain landslide road", "flood rain warning issued"]
tok = lambda s: re.findall(r"[a-z]+", s)
DF = Counter(w for d in DOCS for w in set(tok(d)))


def vec(d):
    v = {w: c * math.log(len(DOCS) / DF[w]) for w, c in Counter(tok(d)).items()}
    n = math.sqrt(sum(x * x for x in v.values())) or 1
    return {w: x / n for w, x in v.items()}


V = [vec(d) for d in DOCS]
cos = lambda a, b: sum(x * b.get(w, 0) for w, x in a.items())


def kmeans(k, iters=20):
    # farthest-first seeding: start at doc 0, then repeatedly take the
    # document least similar to all centres chosen so far
    chosen = [0]
    while len(chosen) < k:
        chosen.append(min((i for i in range(len(V)) if i not in chosen),
                          key=lambda i: max(cos(V[i], V[c]) for c in chosen)))
    cents = [V[i] for i in chosen]
    for _ in range(iters):
        assign = [max(range(k), key=lambda c: cos(v, cents[c])) for v in V]
        new = []
        for c in range(k):
            s = Counter()
            for v, a in zip(V, assign):
                if a == c:
                    s.update(v)
            n = math.sqrt(sum(x * x for x in s.values())) or 1
            new.append({w: x / n for w, x in s.items()})
        cents = new
    return assign


def kmedoids(k):
    medoids = list(range(k))                         # start with first k docs
    cost = lambda ms: sum(1 - max(cos(v, V[m]) for m in ms) for v in V)
    improved = True
    while improved:                                  # PAM swap step
        improved = False
        for i in range(k):
            for o in range(len(V)):
                if o in medoids:
                    continue
                trial = medoids[:i] + [o] + medoids[i + 1:]
                if cost(trial) < cost(medoids) - 1e-12:
                    medoids, improved = trial, True
    assign = [max(range(k), key=lambda c: cos(v, V[medoids[c]])) for v in V]
    return medoids, assign


def hac(linkage):
    clusters = [[i] for i in range(len(V))]
    sim = lambda a, b: (max if linkage == "single" else min)(cos(V[i], V[j]) for i in a for j in b)
    print(f"\n{linkage}-link agglomerative merges:")
    while len(clusters) > 1:
        s, i, j = max((sim(clusters[i], clusters[j]), i, j)
                      for i in range(len(clusters)) for j in range(i + 1, len(clusters)))
        print(f"   sim {s:.3f}: {clusters[i]} + {clusters[j]}")
        clusters[i] = clusters[i] + clusters[j]
        del clusters[j]


def show(assign, k):
    for c in range(k):
        print(f"   cluster {c}: " + " | ".join(DOCS[i] for i, a in enumerate(assign) if a == c))


if __name__ == "__main__":
    print("Spherical k-means (k=3):")
    show(kmeans(3), 3)
    m, a = kmedoids(3)
    print("k-medoids (k=3), medoids:", [DOCS[i] for i in m])
    show(a, 3)
    hac("single")
    hac("complete")
