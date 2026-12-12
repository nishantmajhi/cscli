# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Classification by decision tree induction - ID3
# Builds a decision tree on the buys_computer training set (Han et al.):
# at each node pick the attribute with the highest information gain
# Gain(A) = Info(D) - Info_A(D); prints the gains, the tree and
# classifies a new tuple. Also shows gain ratio (C4.5) and Gini (CART).
# Run: python3 dm_id3_decision_tree.py

import math
from collections import Counter

ATTRS = ["age", "income", "student", "credit_rating"]
DATA = [
    ("youth", "high", "no", "fair", "no"), ("youth", "high", "no", "excellent", "no"),
    ("middle_aged", "high", "no", "fair", "yes"), ("senior", "medium", "no", "fair", "yes"),
    ("senior", "low", "yes", "fair", "yes"), ("senior", "low", "yes", "excellent", "no"),
    ("middle_aged", "low", "yes", "excellent", "yes"), ("youth", "medium", "no", "fair", "no"),
    ("youth", "low", "yes", "fair", "yes"), ("senior", "medium", "yes", "fair", "yes"),
    ("youth", "medium", "yes", "excellent", "yes"), ("middle_aged", "medium", "no", "excellent", "yes"),
    ("middle_aged", "high", "yes", "fair", "yes"), ("senior", "medium", "no", "excellent", "no"),
]


def info(rows):
    n = len(rows)
    return -sum(c / n * math.log2(c / n) for c in Counter(r[-1] for r in rows).values())


def gini(rows):
    n = len(rows)
    return 1 - sum((c / n) ** 2 for c in Counter(r[-1] for r in rows).values())


def partition(rows, a):
    parts = {}
    for r in rows:
        parts.setdefault(r[a], []).append(r)
    return parts


def gain(rows, a):
    parts = partition(rows, a)
    return info(rows) - sum(len(p) / len(rows) * info(p) for p in parts.values())


def gain_ratio(rows, a):
    parts = partition(rows, a)
    split = -sum(len(p) / len(rows) * math.log2(len(p) / len(rows)) for p in parts.values())
    return gain(rows, a) / split if split else 0.0


def id3(rows, attrs):
    labels = Counter(r[-1] for r in rows)
    if len(labels) == 1 or not attrs:
        return labels.most_common(1)[0][0]
    best = max(attrs, key=lambda a: gain(rows, a))
    return (ATTRS[best], best, {v: id3(p, [a for a in attrs if a != best])
                                for v, p in sorted(partition(rows, best).items())})


def show(tree, indent=""):
    if isinstance(tree, str):
        print(f"{indent}-> {tree}")
        return
    name, _, branches = tree
    for v, sub in branches.items():
        print(f"{indent}{name} = {v}")
        show(sub, indent + "    ")


def classify(tree, x):
    while not isinstance(tree, str):
        _, a, branches = tree
        tree = branches[x[a]]
    return tree


if __name__ == "__main__":
    print(f"Info(D) = {info(DATA):.3f} bits")
    print(f"{'attribute':15}{'gain':>7}{'gain ratio':>12}{'Gini split':>12}")
    for i, a in enumerate(ATTRS):
        parts = partition(DATA, i)
        g = sum(len(p) / len(DATA) * gini(p) for p in parts.values())
        print(f"{a:15}{gain(DATA, i):7.3f}{gain_ratio(DATA, i):12.3f}{g:12.3f}")
    tree = id3(DATA, list(range(len(ATTRS))))
    print("\nDecision tree (ID3):")
    show(tree)
    x = ("youth", "medium", "yes", "fair")
    print(f"\nClassify {dict(zip(ATTRS, x))}: buys_computer = {classify(tree, x)}")
    acc = sum(classify(tree, r[:-1]) == r[-1] for r in DATA) / len(DATA)
    print(f"Training accuracy: {acc:.0%}")
