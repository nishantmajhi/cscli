# Course: CSC410 Data Warehousing and Data Mining
# Unit 5: Frequent, closed and maximal itemsets
# Enumerates all frequent itemsets of a market-basket data set, then
# marks closed itemsets (no superset with the same support) and maximal
# itemsets (no frequent superset); shows how much they compress the result.
# Run: python3 dm_closed_maximal_itemsets.py

from itertools import combinations

BASKETS = [{"bread", "milk"}, {"bread", "diaper", "beer", "eggs"},
           {"milk", "diaper", "beer", "cola"}, {"bread", "milk", "diaper", "beer"},
           {"bread", "milk", "diaper", "cola"}, {"bread", "milk", "diaper"}]
MIN_SUP = 3


def frequent_itemsets():
    items = sorted(set().union(*BASKETS))
    out = {}
    for k in range(1, len(items) + 1):
        found = False
        for c in combinations(items, k):
            s = sum(set(c) <= b for b in BASKETS)
            if s >= MIN_SUP:
                out[frozenset(c)] = s
                found = True
        if not found:
            break
    return out


if __name__ == "__main__":
    freq = frequent_itemsets()
    print(f"{len(BASKETS)} baskets, min support {MIN_SUP}")
    print(f"{'itemset':28}{'sup':>4}  closed  maximal")
    closed = maximal = 0
    for s, sup in sorted(freq.items(), key=lambda x: (len(x[0]), sorted(x[0]))):
        supersets = [t for t in freq if s < t]
        is_closed = all(freq[t] != sup for t in supersets)
        is_max = not supersets
        closed += is_closed
        maximal += is_max
        print(f"{'{' + ', '.join(sorted(s)) + '}':28}{sup:4}  {'yes' if is_closed else '':6}  "
              f"{'yes' if is_max else ''}")
    print(f"\n{len(freq)} frequent, {closed} closed, {maximal} maximal itemsets")
    print("Closed itemsets keep every support value; maximal ones only the border.")
