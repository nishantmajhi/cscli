# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Lazy learners - k-nearest-neighbour classification
# Classifies loan applicants (age, income) by majority vote of the k
# nearest training tuples after min-max normalisation (otherwise income
# dominates the distance); compares k = 1, 3, 5 with leave-one-out accuracy.
# Run: python3 dm_knn_classifier.py

import math
from collections import Counter

TRAIN = [  # age, monthly income (Rs), class
    (25, 40000, "reject"), (35, 60000, "reject"), (45, 80000, "reject"), (20, 20000, "reject"),
    (35, 120000, "approve"), (52, 18000, "reject"), (23, 95000, "approve"), (40, 62000, "reject"),
    (60, 100000, "approve"), (48, 220000, "approve"), (33, 150000, "approve"), (28, 30000, "reject"),
]
QUERY = (48, 142000)


def scaler(rows):
    cols = list(zip(*[r[:2] for r in rows]))
    lo, hi = [min(c) for c in cols], [max(c) for c in cols]
    return lambda x: tuple((v - l) / (h - l) for v, l, h in zip(x, lo, hi))


def knn(train, x, k, scale):
    d = sorted((math.dist(scale(r[:2]), scale(x)), r) for r in train)
    votes = Counter(r[2] for _, r in d[:k])
    return votes.most_common(1)[0][0], d[:k]


if __name__ == "__main__":
    s = scaler(TRAIN)
    raw = lambda x: x
    print(f"Query applicant: age {QUERY[0]}, income {QUERY[1]}")
    for name, sc in (("raw values", raw), ("min-max normalised", s)):
        label, near = knn(TRAIN, QUERY, 3, sc)
        print(f"\n3-NN on {name}: {label}")
        for dist, r in near:
            print(f"   neighbour {r}  distance {dist:.3f}")
    print("\nLeave-one-out accuracy (normalised):")
    for k in (1, 3, 5):
        ok = sum(knn(TRAIN[:i] + TRAIN[i + 1:], r[:2], k, s)[0] == r[2] for i, r in enumerate(TRAIN))
        print(f"   k = {k}: {ok}/{len(TRAIN)}")
