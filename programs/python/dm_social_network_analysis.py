# Course: CSC410 Data Warehousing and Data Mining
# Unit 8: Social network analysis - degree, friends of friends,
# centrality and degree assortativity
# On a small friendship graph: degree distribution, friend-of-friend
# suggestions (ranked by mutual friends), closeness and betweenness
# centrality (BFS), clustering coefficient, and the degree assortativity
# coefficient (do popular people befriend popular people?).
# Run: python3 dm_social_network_analysis.py

from collections import deque
from itertools import combinations

EDGES = [("Ram", "Sita"), ("Ram", "Hari"), ("Ram", "Gita"), ("Sita", "Gita"), ("Hari", "Gita"),
         ("Gita", "Anu"), ("Anu", "Bikash"), ("Bikash", "Mohan"), ("Bikash", "Rita"),
         ("Mohan", "Rita"), ("Rita", "Sunil"), ("Sunil", "Mohan")]
G = {}
for a, b in EDGES:
    G.setdefault(a, set()).add(b)
    G.setdefault(b, set()).add(a)


def bfs(src):
    dist, paths, order, q = {src: 0}, {src: 1}, [], deque([src])
    while q:
        u = q.popleft()
        order.append(u)
        for v in G[u]:
            if v not in dist:
                dist[v], paths[v] = dist[u] + 1, 0
                q.append(v)
            if dist[v] == dist[u] + 1:
                paths[v] += paths[u]
    return dist, paths, order


def betweenness():
    bc = dict.fromkeys(G, 0.0)
    for s in G:                                   # Brandes' algorithm (unweighted)
        dist, sigma, order = bfs(s)
        delta = dict.fromkeys(G, 0.0)
        for w in reversed(order):
            for v in G[w]:
                if dist.get(v) == dist[w] - 1:
                    delta[v] += sigma[v] / sigma[w] * (1 + delta[w])
            if w != s:
                bc[w] += delta[w]
    return {v: b / 2 for v, b in bc.items()}      # undirected: each pair counted twice


def assortativity():
    xs, ys = [], []
    for a, b in EDGES:                            # both directions of every edge
        xs += [len(G[a]), len(G[b])]
        ys += [len(G[b]), len(G[a])]
    n = len(xs)
    mx, my = sum(xs) / n, sum(ys) / n
    cov = sum((x - mx) * (y - my) for x, y in zip(xs, ys))
    var = sum((x - mx) ** 2 for x in xs)
    return cov / var


if __name__ == "__main__":
    bc = betweenness()
    print(f"{'person':8}{'degree':>7}{'closeness':>10}{'betweenness':>12}{'clustering':>11}")
    for v in sorted(G, key=lambda v: -len(G[v])):
        dist, _, _ = bfs(v)
        close = (len(G) - 1) / sum(dist.values())
        links = sum(1 for a, b in combinations(G[v], 2) if b in G[a])
        k = len(G[v])
        cc = 2 * links / (k * (k - 1)) if k > 1 else 0.0
        print(f"{v:8}{k:7}{close:10.3f}{bc[v]:12.2f}{cc:11.2f}")
    print("\nFriend-of-friend suggestions (ranked by mutual friends):")
    for v in ("Ram", "Anu", "Rita"):
        fof = {}
        for f in G[v]:
            for ff in G[f]:
                if ff != v and ff not in G[v]:
                    fof[ff] = fof.get(ff, 0) + 1
        print(f"   {v:6}: " + ", ".join(f"{p} ({n} mutual)" for p, n in
                                        sorted(fof.items(), key=lambda x: (-x[1], x[0]))))
    r = assortativity()
    print(f"\nDegree assortativity r = {r:.3f} "
          f"({'assortative' if r > 0 else 'disassortative'}: "
          f"{'high-degree people link to each other' if r > 0 else 'hubs link to low-degree people'})")
