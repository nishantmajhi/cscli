# Course: CSC410 Data Warehousing and Data Mining
# Unit 8: Signed networks - structural balance and status theory
# Edges are + (friend/trust) or - (enemy/distrust). Balance theory: a
# triangle is balanced if the product of its signs is +. Status theory:
# a directed A -+-> B means B has higher status; checks consistency and
# shows a triangle where the two theories disagree.
# Run: python3 dm_signed_network_balance.py

from itertools import combinations, permutations

UNDIRECTED = {("A", "B"): +1, ("A", "C"): +1, ("B", "C"): +1, ("C", "D"): -1,
              ("B", "D"): -1, ("D", "E"): +1, ("C", "E"): -1, ("A", "E"): +1}


def sign(a, b):
    return UNDIRECTED.get((a, b)) or UNDIRECTED.get((b, a))


def triangles():
    nodes = sorted({n for e in UNDIRECTED for n in e})
    for a, b, c in combinations(nodes, 3):
        s = [sign(a, b), sign(b, c), sign(a, c)]
        if all(s):
            yield (a, b, c), s


def status_consistent(edges):
    """Directed signed edges (u, v, s): s=+1 means v has higher status than u.
    Consistent if some ordering of statuses satisfies every edge."""
    nodes = sorted({n for u, v, _ in edges for n in (u, v)})
    for perm in permutations(nodes):
        rank = {n: i for i, n in enumerate(perm)}
        if all((rank[v] > rank[u]) if s > 0 else (rank[v] < rank[u]) for u, v, s in edges):
            return True, perm
    return False, None


if __name__ == "__main__":
    print("Balance theory on undirected triangles:")
    balanced = 0
    for tri, s in triangles():
        ok = s[0] * s[1] * s[2] > 0
        balanced += ok
        kind = {3: "+++ friends", 1: "++- unstable", -1: "+-- common enemy", -3: "--- all enemies"}[sum(s)]
        print(f"   {tri}: signs {['+' if x > 0 else '-' for x in s]} "
              f"{'balanced' if ok else 'UNBALANCED'} ({kind})")
    total = sum(1 for _ in triangles())
    print(f"{balanced}/{total} triangles balanced")

    print("\nStatus theory on directed edges:")
    case = [("X", "Y", +1), ("Y", "Z", +1), ("X", "Z", -1)]
    print("   X +-> Y (Y above X), Y +-> Z (Z above Y), X --> Z (Z below X)")
    ok, order = status_consistent(case)
    print(f"   status consistent? {ok}")
    prod = 1
    for _, _, s in case:
        prod *= s
    print(f"   balance (ignoring direction): product of signs = {prod:+d} -> "
          f"{'balanced' if prod > 0 else 'unbalanced'}")
    case2 = [("X", "Y", -1), ("Y", "Z", -1), ("X", "Z", -1)]
    ok2, order2 = status_consistent(case2)
    print("   X --> Y, Y --> Z, X --> Z (each target has LOWER status):")
    print(f"   status consistent? {ok2}, order low->high {order2}")
    print("   balance: product of signs = -1 -> unbalanced (all enemies)")
    print("Here the theories conflict: status theory accepts the triangle"
          " (X > Y > Z), balance theory rejects it.")
