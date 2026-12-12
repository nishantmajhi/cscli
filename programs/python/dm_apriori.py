# Course: CSC410 Data Warehousing and Data Mining
# Unit 5: Mining frequent patterns - the Apriori algorithm and association rules
# Level-wise search: join L(k-1) with itself to make candidates C(k),
# prune candidates with an infrequent (k-1)-subset (Apriori property),
# count support by scanning; then generate rules A -> B with confidence
# >= min_conf, also reporting lift. Uses the AllElectronics example (Han).
# Run: python3 dm_apriori.py [min_support_count] [min_confidence]   (default: 2 0.7)

import sys
from itertools import combinations

TRANSACTIONS = {
    "T100": {"I1", "I2", "I5"}, "T200": {"I2", "I4"}, "T300": {"I2", "I3"},
    "T400": {"I1", "I2", "I4"}, "T500": {"I1", "I3"}, "T600": {"I2", "I3"},
    "T700": {"I1", "I3"}, "T800": {"I1", "I2", "I3", "I5"}, "T900": {"I1", "I2", "I3"},
}


def support_count(itemset):
    return sum(1 for t in TRANSACTIONS.values() if itemset <= t)


def apriori(min_sup):
    items = sorted({i for t in TRANSACTIONS.values() for i in t})
    L = {frozenset([i]): support_count({i}) for i in items}
    L = {s: c for s, c in L.items() if c >= min_sup}
    frequent, k = dict(L), 2
    while L:
        prev = sorted(sorted(s) for s in L)
        cands = set()
        for a, b in combinations(prev, 2):
            if a[:k - 2] == b[:k - 2]:                     # join step
                c = frozenset(a) | frozenset(b)
                if all(frozenset(sub) in L for sub in combinations(c, k - 1)):  # prune
                    cands.add(c)
        counted = {c: support_count(c) for c in cands}
        print(f"C{k}: {len(cands)} candidates after pruning; ", end="")
        L = {c: n for c, n in counted.items() if n >= min_sup}
        print(f"L{k}: " + ", ".join(f"{{{','.join(sorted(s))}}}:{n}" for s, n in
                                     sorted(L.items(), key=lambda x: sorted(x[0]))) if L else f"L{k}: empty")
        frequent.update(L)
        k += 1
    return frequent


def rules(frequent, min_conf):
    n = len(TRANSACTIONS)
    out = []
    for itemset, sup in frequent.items():
        for r in range(1, len(itemset)):
            for lhs in map(frozenset, combinations(sorted(itemset), r)):
                conf = sup / frequent[lhs]
                if conf >= min_conf:
                    lift = conf / (frequent[itemset - lhs] / n)
                    out.append((conf, lhs, itemset - lhs, sup / n, lift))
    return sorted(out, key=lambda x: (-x[0], sorted(x[1])))


if __name__ == "__main__":
    min_sup = int(sys.argv[1]) if len(sys.argv) > 1 else 2
    min_conf = float(sys.argv[2]) if len(sys.argv) > 2 else 0.7
    print(f"{len(TRANSACTIONS)} transactions, min support count {min_sup}, min confidence {min_conf}")
    print("L1: " + ", ".join(f"{{{i}}}:{support_count({i})}" for i in
                             sorted({i for t in TRANSACTIONS.values() for i in t})))
    freq = apriori(min_sup)
    print(f"\nStrong rules:")
    for conf, lhs, rhs, sup, lift in rules(freq, min_conf):
        print(f"   {','.join(sorted(lhs)):>6} -> {','.join(sorted(rhs)):<6}"
              f" support {sup:.0%}  confidence {conf:.0%}  lift {lift:.2f}")
