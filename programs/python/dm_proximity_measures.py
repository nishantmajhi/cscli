# Course: CSC410 Data Warehousing and Data Mining
# Unit 2/7: Similarity and dissimilarity between objects
# Nominal (simple matching), binary symmetric and asymmetric (Jaccard),
# numeric (Minkowski: Manhattan, Euclidean, supremum), ordinal (rank to
# [0,1]), cosine, and Gower-style mixed-type dissimilarity matrices.
# Run: python3 dm_proximity_measures.py

import math

PATIENTS = {   # name: (fever, cough, test1..test4) binary, Y=1 N=0  (Han et al. style)
    "Jack": (1, 0, 1, 0, 0, 0), "Mary": (1, 0, 1, 0, 1, 0), "Jim": (1, 1, 0, 0, 0, 0)}
POINTS = {"x1": (1, 2), "x2": (3, 5), "x3": (2, 0), "x4": (4, 5)}
MIXED = [  # (test1 nominal, test2 ordinal, test3 numeric)
    ("code A", "excellent", 45), ("code B", "fair", 22), ("code C", "good", 64), ("code A", "excellent", 28)]
ORDER = ["fair", "good", "excellent"]


def minkowski(a, b, h):
    if h == math.inf:
        return max(abs(x - y) for x, y in zip(a, b))
    return sum(abs(x - y) ** h for x, y in zip(a, b)) ** (1 / h)


def binary_counts(a, b):
    q = sum(x == 1 and y == 1 for x, y in zip(a, b))
    r = sum(x == 1 and y == 0 for x, y in zip(a, b))
    s = sum(x == 0 and y == 1 for x, y in zip(a, b))
    t = sum(x == 0 and y == 0 for x, y in zip(a, b))
    return q, r, s, t


def mixed_dissim(i, j):
    a, b = MIXED[i], MIXED[j]
    nums = [m[2] for m in MIXED]
    d_nom = 0 if a[0] == b[0] else 1
    z = lambda v: ORDER.index(v) / (len(ORDER) - 1)
    d_ord = abs(z(a[1]) - z(b[1]))
    d_num = abs(a[2] - b[2]) / (max(nums) - min(nums))
    return (d_nom + d_ord + d_num) / 3


def table(title, names, f):
    print(f"\n{title}")
    print("      " + "".join(f"{n:>8}" for n in names))
    for a in names:
        print(f"  {a:4}" + "".join(f"{f(a, b):8.3f}" for b in names))


if __name__ == "__main__":
    names = list(POINTS)
    for h, label in ((1, "Manhattan (h=1)"), (2, "Euclidean (h=2)"), (math.inf, "Supremum (h=inf)")):
        table(label, names, lambda a, b: minkowski(POINTS[a], POINTS[b], h))
    cos = lambda a, b: sum(x * y for x, y in zip(a, b)) / (math.hypot(*a) * math.hypot(*b))
    table("Cosine similarity", names, lambda a, b: cos(POINTS[a], POINTS[b]))
    print("\nAsymmetric binary dissimilarity d = (r+s)/(q+r+s) (ignores 0-0 matches):")
    p = list(PATIENTS)
    for i, a in enumerate(p):
        for b in p[i + 1:]:
            q, r, s, t = binary_counts(PATIENTS[a], PATIENTS[b])
            print(f"   d({a},{b}) = {(r + s) / (q + r + s):.2f}   symmetric {(r + s) / (q + r + s + t):.2f}"
                  f"   Jaccard sim {q / (q + r + s):.2f}")
    print("\nMixed-type dissimilarity (nominal, ordinal, numeric averaged):")
    for i in range(len(MIXED)):
        print("   " + "  ".join(f"{mixed_dissim(i, j):.2f}" for j in range(len(MIXED))))
