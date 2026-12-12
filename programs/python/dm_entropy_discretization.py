# Course: CSC410 Data Warehousing and Data Mining
# Unit 3: Data discretization and concept hierarchy generation
# (1) Entropy-based (supervised) discretization: recursively choose the
# split point with the largest information gain; stop when the gain is
# below a threshold or the interval is pure or small.
# (2) Concept hierarchy from distinct value counts (street < city < province
# < country) and a manual numeric hierarchy for age.
# Run: python3 dm_entropy_discretization.py

import math
from collections import Counter

# (age, buys_insurance): the middle-aged buy, the young and the old mostly do not
AGES = [(a, "yes" if 30 <= a <= 50 else "no") for a in range(20, 70, 2)]
AGES[16] = (52, "yes")                   # one noisy label


def entropy(labels):
    n = len(labels)
    return -sum(c / n * math.log2(c / n) for c in Counter(labels).values()) if n else 0.0


def best_split(data):
    labels = [c for _, c in data]
    best = None
    for i in range(1, len(data)):
        if data[i - 1][0] == data[i][0]:
            continue
        left, right = labels[:i], labels[i:]
        e = (len(left) * entropy(left) + len(right) * entropy(right)) / len(data)
        gain = entropy(labels) - e
        if best is None or gain > best[0]:
            best = (gain, (data[i - 1][0] + data[i][0]) / 2, i, left, right)
    return best


MIN_GAIN, MIN_SIZE = 0.2, 5


def accept(data, gain):
    """Stop when the interval is pure, too small, or the gain is too low."""
    return len(set(c for _, c in data)) > 1 and len(data) >= MIN_SIZE and gain >= MIN_GAIN


def discretize(data, depth=0):
    data = sorted(data)
    split = best_split(data)
    if split is None:
        return []
    gain, cut, i, left, right = split
    ok = accept(data, gain)
    print(f"{'   ' * depth}range {data[0][0]}..{data[-1][0]}: best cut {cut} gain {gain:.3f}"
          f" -> {'split' if ok else 'stop'}")
    if not ok:
        return []
    return discretize(data[:i], depth + 1) + [cut] + discretize(data[i:], depth + 1)


if __name__ == "__main__":
    print("Entropy-based discretization of age (class = buys insurance):")
    cuts = discretize(AGES)
    edges = [-math.inf] + cuts + [math.inf]
    print("Intervals:", [f"({a}, {b}]" for a, b in zip(edges, edges[1:])])
    print("\nConcept hierarchy from the number of distinct values:")
    location = {"country": 1, "province": 7, "city": 293, "street": 12850}
    for attr, n in sorted(location.items(), key=lambda x: x[1]):
        print(f"   {attr:9} {n:6} distinct values")
    print("   hierarchy: " + " < ".join(sorted(location, key=location.get, reverse=True)))
    print("\nNumeric hierarchy for age: value -> 10-year band -> life stage")
    for a, _ in AGES[::5]:
        band = f"{a // 10 * 10}-{a // 10 * 10 + 9}"
        stage = "youth" if a < 30 else ("middle_aged" if a < 55 else "senior")
        print(f"   {a} -> {band} -> {stage}")
