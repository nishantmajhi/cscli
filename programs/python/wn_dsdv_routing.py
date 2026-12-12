# Course: CSC331 Wireless Networking
# Unit 6: Mobile routing protocols - DSDV (lab 5)
# Destination-Sequenced Distance-Vector routing on a mobile ad hoc network:
# every node keeps (destination, next hop, metric, sequence number) and
# periodically broadcasts its table; newer sequence numbers win, equal ones
# prefer shorter metrics. A link break is advertised with metric infinity
# and an odd sequence number, and the tables reconverge.
# Run: python3 wn_dsdv_routing.py

INF = 99
NODES = "ABCDEF"
LINKS = {("A", "B"), ("B", "C"), ("C", "D"), ("B", "E"), ("E", "D"), ("D", "F"), ("A", "E")}


def neighbours(links, n):
    return sorted({b for a, b in links if a == n} | {a for a, b in links if b == n})


def init_tables():
    # entry: dest -> [next_hop, metric, seq]
    return {n: {n: [n, 0, 0]} for n in NODES}


def broadcast_round(tables, links, own_seq):
    """Each node advertises its full table (with a fresh even seq for itself)."""
    for n in NODES:
        tables[n][n] = [n, 0, own_seq[n]]
    updates = 0
    adverts = {n: {d: (m, s) for d, (_, m, s) in tables[n].items()} for n in NODES}
    for n in NODES:
        for nb in neighbours(links, n):
            for dest, (metric, seq) in adverts[nb].items():
                new_metric = min(INF, metric + 1)
                cur = tables[n].get(dest)
                if (cur is None or seq > cur[2] or (seq == cur[2] and new_metric < cur[1])):
                    if cur is None or cur[:2] != [nb, new_metric]:
                        updates += 1                 # route (not just seq) changed
                    tables[n][dest] = [nb, new_metric, seq]
    return updates


def show(tables, node):
    print(f"  routing table of {node}: dest -> (next hop, hops, seq)")
    for d in sorted(tables[node]):
        nh, m, s = tables[node][d]
        print(f"     {d}: ({nh}, {'inf' if m >= INF else m}, {s})")


def converge(tables, links, own_seq, label):
    rounds = 0
    while True:
        rounds += 1
        for n in NODES:
            own_seq[n] += 2                       # destinations issue even sequence numbers
        if (broadcast_round(tables, links, own_seq) == 0 and rounds > 1) or rounds >= 20:
            break
    print(f"{label}: converged after {rounds} periodic updates")


def path(tables, src, dst):
    p = [src]
    while p[-1] != dst:
        nh, m, _ = tables[p[-1]].get(dst, (None, INF, 0))
        if nh is None or m >= INF or len(p) > len(NODES):
            return None
        p.append(nh)
    return p


if __name__ == "__main__":
    tables, seq = init_tables(), {n: 0 for n in NODES}
    converge(tables, LINKS, seq, "initial topology")
    show(tables, "A")
    print("  route A->F:", " -> ".join(path(tables, "A", "F")))

    print("\nlink E-D breaks: E advertises D (and F) with metric inf and an odd sequence number")
    links = LINKS - {("E", "D")}
    for dest in ("D", "F"):
        nh, m, s = tables["E"][dest]
        tables["E"][dest] = [nh, INF, s + 1]      # odd seq = broken-link notice
    broadcast_round(tables, links, seq)
    print("  after one round, A's entry for F:", tables["A"]["F"])
    converge(tables, links, seq, "after the break")
    show(tables, "A")
    print("  route A->F:", " -> ".join(path(tables, "A", "F")))
