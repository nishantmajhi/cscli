# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Holdout, random subsampling and k-fold cross-validation
# Estimates the accuracy of a 1-nearest-neighbour classifier on a
# synthetic two-class data set with holdout (2/3 - 1/3), k-fold (k = 5, 10),
# stratified folds and leave-one-out, reporting mean and spread.
# Run: python3 dm_kfold_cross_validation.py

import math
import random
from statistics import mean, pstdev

rng = random.Random(8)
DATA = [((rng.gauss(0, 1), rng.gauss(0, 1)), "A") for _ in range(40)] + \
       [((rng.gauss(1.5, 1), rng.gauss(1.5, 1)), "B") for _ in range(40)]


def nn_predict(train, x):
    return min(train, key=lambda r: math.dist(r[0], x))[1]


def accuracy(train, test):
    return sum(nn_predict(train, x) == y for x, y in test) / len(test)


def kfold(data, k, stratified=False):
    d = data[:]
    rng.shuffle(d)
    if stratified:                       # deal each class round-robin into folds
        d.sort(key=lambda r: r[1])
    folds = [d[i::k] for i in range(k)]
    accs = []
    for i in range(k):
        train = [r for j, f in enumerate(folds) if j != i for r in f]
        accs.append(accuracy(train, folds[i]))
    return accs


if __name__ == "__main__":
    d = DATA[:]
    rng.shuffle(d)
    cut = len(d) * 2 // 3
    print(f"Holdout (train {cut}, test {len(d) - cut}): accuracy {accuracy(d[:cut], d[cut:]):.3f}")
    subs = []
    for _ in range(10):
        rng.shuffle(d)
        subs.append(accuracy(d[:cut], d[cut:]))
    print(f"Random subsampling x10: mean {mean(subs):.3f}, std {pstdev(subs):.3f}")
    for k, strat in ((5, False), (10, False), (10, True)):
        accs = kfold(DATA, k, strat)
        print(f"{'Stratified ' if strat else ''}{k}-fold CV: folds {[round(a, 2) for a in accs]}")
        print(f"   mean accuracy {mean(accs):.3f}, std {pstdev(accs):.3f}")
    loo = kfold(DATA, len(DATA))
    print(f"Leave-one-out ({len(DATA)} folds): accuracy {mean(loo):.3f}")
