# Course: CSC410 Data Warehousing and Data Mining
# Unit 8: Graph mining algorithm - beam search for frequent substructures
# A Subdue-style search over a labelled graph (molecules / org charts):
# start from single labelled edges, extend each candidate by one edge,
# keep only the best `BEAM` candidates by (instances x size), and report
# the most frequent connected patterns.
# Run: python3 dm_graph_beam_search.py

from collections import defaultdict

# Graph of 3 small "molecules": node -> label, undirected labelled edges
LABELS = {1: "C", 2: "O", 3: "H", 4: "C", 5: "O", 6: "H", 7: "C", 8: "O", 9: "H", 10: "N",
          11: "C", 12: "N"}
EDGES = [(1, 2), (1, 3), (4, 5), (4, 6), (7, 8), (7, 9), (7, 10), (11, 12), (4, 1)]
BEAM, MAX_SIZE = 3, 3
ADJ = defaultdict(set)
for a, b in EDGES:
    ADJ[a].add(b)
    ADJ[b].add(a)


def canonical(edges):
    """Label-based canonical form of an edge set (good enough for tiny patterns)."""
    deg = defaultdict(int)
    for a, b in edges:
        deg[a] += 1
        deg[b] += 1
    sig = sorted(tuple(sorted((LABELS[a] + str(deg[a]), LABELS[b] + str(deg[b])))) for a, b in edges)
    return tuple(sig)


def extend(instance):
    nodes = {n for e in instance for n in e}
    for n in nodes:
        for m in ADJ[n]:
            e = tuple(sorted((n, m)))
            if e not in instance:
                yield instance | {e}


def beam_search():
    patterns = defaultdict(set)
    for a, b in EDGES:
        e = frozenset([tuple(sorted((a, b)))])
        patterns[canonical(e)].add(e)
    best_all = []
    for size in range(1, MAX_SIZE + 1):
        scored = sorted(patterns.items(), key=lambda kv: -len(kv[1]) * size)[:BEAM]
        for key, inst in scored:
            best_all.append((len(inst), size, key))
        if size == MAX_SIZE:
            break
        nxt = defaultdict(set)
        for key, inst in scored:                      # only the beam is extended
            for i in inst:
                for j in extend(i):
                    nxt[canonical(j)].add(frozenset(j))
        patterns = nxt
    return best_all


if __name__ == "__main__":
    print(f"Graph: {len(LABELS)} labelled nodes, {len(EDGES)} edges, beam width {BEAM}")
    print("(pattern nodes are written label+degree, e.g. C3 = carbon with 3 bonds)")
    for count, size, key in beam_search():
        desc = ", ".join(f"{a}-{b}" for a, b in key)   # label + degree in pattern
        print(f"   size {size}: pattern [{desc}] occurs {count} time(s)")
