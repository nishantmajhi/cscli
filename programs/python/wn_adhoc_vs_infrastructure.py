# Course: CSC331 Wireless Networking
# Unit 6/7 (lab 6): Evaluate connectivity, delay, latency and throughput of
# ad hoc and infrastructure wireless networks
# Places random nodes in a field and compares (a) infrastructure mode, where
# every frame goes through an access point (two hops, AP must be in range),
# and (b) multi-hop ad hoc mode with shortest-path routing. Reports
# connectivity, mean hop count, end-to-end delay and the throughput of a
# flow, which shrinks with each wireless hop sharing the channel.
# Run: python3 wn_adhoc_vs_infrastructure.py

import math
import random
from collections import deque

LINK_RATE = 20.0          # Mbit/s per hop
HOP_DELAY = 2.0           # ms per hop (MAC + queueing + processing)


def bfs_hops(nodes, src, rng_m):
    dist, q = {src: 0}, deque([src])
    while q:
        u = q.popleft()
        for v in range(len(nodes)):
            if v not in dist and math.dist(nodes[u], nodes[v]) <= rng_m:
                dist[v] = dist[u] + 1
                q.append(v)
    return dist


def evaluate(n, field, radio_range, seed):
    rng = random.Random(seed)
    nodes = [(rng.uniform(0, field), rng.uniform(0, field)) for _ in range(n)]
    ap = (field / 2, field / 2)
    pairs = [(i, j) for i in range(n) for j in range(n) if i < j]
    # infrastructure: both ends must reach the AP; path = 2 hops
    in_range = [math.dist(p, ap) <= radio_range for p in nodes]
    infra = [2 for i, j in pairs if in_range[i] and in_range[j]]
    # ad hoc: multi-hop shortest path
    hops_from = [bfs_hops(nodes, i, radio_range) for i in range(n)]
    adhoc = [hops_from[i][j] for i, j in pairs if j in hops_from[i]]
    return len(pairs), infra, adhoc


def summary(name, total, hops):
    if not hops:
        print(f"  {name:15} connectivity 0%")
        return
    h = sum(hops) / len(hops)
    # a flow over k hops in one collision domain gets roughly rate / k
    thr = sum(LINK_RATE / k for k in hops) / len(hops)
    print(f"  {name:15} connectivity {100 * len(hops) / total:5.1f}%  mean hops {h:4.2f}  "
          f"delay {h * HOP_DELAY:5.2f} ms  flow throughput {thr:5.2f} Mbit/s  max hops {max(hops)}")


if __name__ == "__main__":
    for field, radio in ((200, 150), (500, 150), (1000, 150)):
        total, infra, adhoc = evaluate(30, field, radio, seed=field)
        print(f"30 nodes in {field} x {field} m, radio range {radio} m:")
        summary("infrastructure", total, infra)
        summary("ad hoc", total, adhoc)
        print()
    print("In a small area both modes connect everyone (ad hoc even uses direct links).")
    print("Once nodes leave the AP's range infrastructure mode fails, while multi-hop ad hoc")
    print("routing keeps them connected at the cost of more hops, delay and lower per-flow")
    print("throughput; a very sparse network partitions in either mode.")
