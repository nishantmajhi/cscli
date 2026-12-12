# Course: CSC331 Wireless Networking
# Unit 4: Spectrum reuse and channel allocation strategies (applied to WLANs)
# Access points that are within interference range form a conflict graph;
# assigning the three non-overlapping 2.4 GHz channels (1, 6, 11) is graph
# colouring. Compares everyone-on-channel-6, greedy (Welsh-Powell), DSATUR,
# and exhaustive backtracking, counting conflicting AP pairs.
# Run: python3 wn_wifi_channel_assignment.py

import math

APS = {"lobby": (0, 0), "cafe": (30, 5), "lab1": (60, 0), "lab2": (90, 10), "office": (15, 35),
       "library": (50, 40), "hall": (85, 45), "store": (30, 70), "gym": (70, 75)}
RANGE = 45                                   # metres within which two APs interfere
CHANNELS = [1, 6, 11]


def conflict_graph():
    g = {a: set() for a in APS}
    for a in APS:
        for b in APS:
            if a < b and math.dist(APS[a], APS[b]) <= RANGE:
                g[a].add(b)
                g[b].add(a)
    return g


def conflicts(g, assign):
    return sum(1 for a in g for b in g[a] if a < b and assign[a] == assign[b])


def greedy(g, order):
    assign = {}
    for a in order:
        used = {assign[b] for b in g[a] if b in assign}
        free = [c for c in CHANNELS if c not in used]
        # if no free channel, take the one used by the fewest neighbours
        assign[a] = free[0] if free else min(CHANNELS, key=lambda c: sum(assign.get(b) == c for b in g[a]))
    return assign


def dsatur(g):
    assign = {}
    while len(assign) < len(g):
        def sat(a):
            return len({assign[b] for b in g[a] if b in assign})
        a = max((x for x in g if x not in assign), key=lambda x: (sat(x), len(g[x]), x))
        used = {assign[b] for b in g[a] if b in assign}
        free = [c for c in CHANNELS if c not in used]
        assign[a] = free[0] if free else min(CHANNELS, key=lambda c: sum(assign.get(b) == c for b in g[a]))
    return assign


def backtrack(g):
    nodes = sorted(g, key=lambda a: -len(g[a]))
    best = [None, float("inf")]

    def go(i, assign, cost):
        if cost >= best[1]:
            return
        if i == len(nodes):
            best[:] = [dict(assign), cost]
            return
        a = nodes[i]
        for c in CHANNELS:
            add = sum(1 for b in g[a] if assign.get(b) == c)
            assign[a] = c
            go(i + 1, assign, cost + add)
            del assign[a]
    go(0, {}, 0)
    return best[0]


if __name__ == "__main__":
    g = conflict_graph()
    print("conflict graph (APs within", RANGE, "m):")
    for a in sorted(g):
        print(f"  {a:8} -> {sorted(g[a])}")
    plans = {"all on channel 6": {a: 6 for a in g},
             "greedy (Welsh-Powell)": greedy(g, sorted(g, key=lambda a: -len(g[a]))),
             "DSATUR": dsatur(g),
             "optimal (backtracking)": backtrack(g)}
    print()
    for name, plan in plans.items():
        print(f"{name:24} conflicting pairs: {conflicts(g, plan)}")
    print("\noptimal plan:", {a: plans['optimal (backtracking)'][a] for a in sorted(g)})
