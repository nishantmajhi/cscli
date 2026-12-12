# Course: CSC385 Cognitive Science
# Unit 6: Structure and function in the brain - anatomical connectivity
# Represents a small brain network (regions as nodes, white-matter tracts
# as edges) and computes graph measures used in connectomics: degree, hubs,
# clustering coefficient, characteristic path length, betweenness, and the
# effect of removing a hub; compares with a random graph (small-world index).
# Run: python3 cog_brain_connectivity_graph.py

import random
from collections import deque

EDGES = """V1-V2 V2-V4 V2-MT V4-IT MT-PPC V4-PPC IT-PFC PPC-PFC PPC-FEF FEF-PFC
PFC-ACC ACC-INS INS-AMY AMY-HIP HIP-PFC HIP-ENT ENT-IT THAL-V1 THAL-PFC THAL-M1
M1-S1 S1-PPC M1-PMC PMC-PFC PMC-PPC ACC-PFC V1-MT IT-AMY S1-INS V1-V4 V4-MT
INS-PFC AMY-PFC ENT-AMY S1-PMC THAL-S1 IT-HIP""".split()


def build(edges):
    g = {}
    for e in edges:
        a, b = e.split("-")
        g.setdefault(a, set()).add(b)
        g.setdefault(b, set()).add(a)
    return g


def clustering(g, v):
    nb = list(g[v])
    k = len(nb)
    if k < 2:
        return 0.0
    links = sum(1 for i in range(k) for j in range(i + 1, k) if nb[j] in g[nb[i]])
    return 2 * links / (k * (k - 1))


def bfs(g, s):
    dist, q = {s: 0}, deque([s])
    while q:
        u = q.popleft()
        for w in g[u]:
            if w not in dist:
                dist[w] = dist[u] + 1
                q.append(w)
    return dist


def path_length(g):
    total = pairs = 0
    for s in g:
        for t, d in bfs(g, s).items():
            if t != s:
                total, pairs = total + d, pairs + 1
    return total / pairs


def betweenness(g):
    """Brandes' algorithm for unweighted graphs."""
    bc = {v: 0.0 for v in g}
    for s in g:
        stack, pred, sigma, dist = [], {v: [] for v in g}, {v: 0 for v in g}, {s: 0}
        sigma[s] = 1
        q = deque([s])
        while q:
            v = q.popleft()
            stack.append(v)
            for w in g[v]:
                if w not in dist:
                    dist[w] = dist[v] + 1
                    q.append(w)
                if dist[w] == dist[v] + 1:
                    sigma[w] += sigma[v]
                    pred[w].append(v)
        delta = {v: 0.0 for v in g}
        while stack:
            w = stack.pop()
            for v in pred[w]:
                delta[v] += sigma[v] / sigma[w] * (1 + delta[w])
            if w != s:
                bc[w] += delta[w]
    return {v: b / 2 for v, b in bc.items()}


def random_graph(nodes, m, rng):
    edges = set()
    while len(edges) < m:
        a, b = rng.sample(nodes, 2)
        edges.add("-".join(sorted((a, b))))
    return build(edges)


if __name__ == "__main__":
    g = build(EDGES)
    bc = betweenness(g)
    print(f"{len(g)} regions, {len(EDGES)} tracts\n")
    print(f"{'region':6} {'degree':>6} {'clustering':>10} {'betweenness':>11}")
    for v in sorted(g, key=lambda v: -bc[v]):
        print(f"{v:6} {len(g[v]):6d} {clustering(g, v):10.2f} {bc[v]:11.1f}")
    C = sum(clustering(g, v) for v in g) / len(g)
    L = path_length(g)
    rng = random.Random(1)
    rand = [random_graph(list(g), len(EDGES), rng) for _ in range(20)]
    rand = [r for r in rand if len(r) == len(g) and len(bfs(r, next(iter(r)))) == len(g)]
    Cr = sum(sum(clustering(r, v) for v in r) / len(r) for r in rand) / len(rand)
    Lr = sum(path_length(r) for r in rand) / len(rand)
    print(f"\nclustering C = {C:.3f} (random {Cr:.3f}); path length L = {L:.3f} (random {Lr:.3f})")
    print(f"small-world index sigma = (C/Cr)/(L/Lr) = {(C / Cr) / (L / Lr):.2f} (>1: small world)")
    hub = max(bc, key=bc.get)
    g2 = {v: {w for w in nb if w != hub} for v, nb in g.items() if v != hub}
    reach = len(bfs(g2, "V1"))
    print(f"\nlesion of hub {hub}: path length {L:.3f} -> {path_length(g2):.3f}, "
          f"V1 still reaches {reach}/{len(g2)} regions")
