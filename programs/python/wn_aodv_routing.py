# Course: CSC331 Wireless Networking
# Unit 6: Mobile routing protocols - AODV (lab 5)
# Ad hoc On-demand Distance Vector routing: a source floods a route request
# (RREQ) with a broadcast id, intermediate nodes record reverse routes, the
# destination (or a node with a fresh enough route) unicasts a route reply
# (RREP) back, forward routes are installed, and a link break triggers a
# route error (RERR) and a new discovery. Message counts are reported.
# Run: python3 wn_aodv_routing.py

from collections import deque

LINKS = {("S", "A"), ("S", "B"), ("A", "C"), ("B", "C"), ("B", "D"), ("C", "E"),
         ("D", "E"), ("E", "T"), ("D", "F"), ("F", "T")}


class Node:
    def __init__(self, name):
        self.name, self.seq, self.routes, self.seen = name, 0, {}, set()
        # routes: dest -> (next_hop, hops, dest_seq)


def neighbours(links, n):
    return sorted({b for a, b in links if a == n} | {a for a, b in links if b == n})


def discover(nodes, links, src, dst, bid):
    """Breadth-first flooding of RREQ, then RREP along the reverse path."""
    nodes[src].seq += 1
    rreq_tx = 0
    q = deque([(src, src, 0)])                       # (current node, previous hop, hops)
    nodes[src].seen.add((src, bid))
    replier = None
    while q:
        cur, prev, hops = q.popleft()
        if cur != src:
            nodes[cur].routes[src] = (prev, hops, nodes[src].seq)    # fresh reverse route
        if cur == dst:
            replier = cur
            break
        rreq_tx += 1                                 # cur rebroadcasts the RREQ
        for nb in neighbours(links, cur):
            if (src, bid) not in nodes[nb].seen:     # duplicate RREQs are dropped
                nodes[nb].seen.add((src, bid))
                q.append((nb, cur, hops + 1))
    if replier is None:
        return None, rreq_tx, 0
    nodes[dst].seq += 1
    path, node, hops, rrep_tx = [dst], dst, 0, 0
    while node != src:                               # unicast RREP along reverse route
        nh = nodes[node].routes[src][0]
        hops += 1
        nodes[nh].routes[dst] = (node, hops, nodes[dst].seq)   # forward route
        rrep_tx += 1
        node = nh
        path.append(node)
    return path[::-1], rreq_tx, rrep_tx


if __name__ == "__main__":
    nodes = {n: Node(n) for n in sorted({x for l in LINKS for x in l})}
    route, rreq, rrep = discover(nodes, LINKS, "S", "T", bid=1)
    print("route discovery S -> T")
    print(f"  RREQ transmissions {rreq}, RREP transmissions {rrep}")
    print("  route:", " -> ".join(route))
    print("  routing entries (dest: next hop, hops):")
    for n in route[:-1]:
        nh, h, s = nodes[n].routes["T"]
        print(f"     {n}: T via {nh}, {h} hops, dest seq {s}")

    broken = (route[-2], route[-1]) if (route[-2], route[-1]) in LINKS else (route[-1], route[-2])
    links = LINKS - {broken}
    print(f"\nlink {broken[0]}-{broken[1]} breaks: {route[-2]} sends RERR for T upstream; "
          "routes to T are invalidated")
    for n in route[:-1]:
        nodes[n].routes.pop("T", None)
    route2, rreq, rrep = discover(nodes, links, "S", "T", bid=2)
    print(f"new discovery: RREQ {rreq}, RREP {rrep}, route", " -> ".join(route2))
    print("\nAODV keeps no routes it does not need (on demand), unlike DSDV's periodic tables.")
