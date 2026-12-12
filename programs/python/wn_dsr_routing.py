# Course: CSC331 Wireless Networking
# Unit 6: Mobile routing protocols - DSR (Dynamic Source Routing)
# Route discovery accumulates the full path in the route request; the
# reply returns the complete source route, which the source caches and
# puts in every data packet header. Nodes learn extra routes by snooping,
# and a broken link removes all cached routes using it.
# Run: python3 wn_dsr_routing.py

from collections import deque

LINKS = {(1, 2), (1, 3), (2, 4), (3, 4), (3, 5), (4, 6), (5, 6), (6, 7), (5, 8), (8, 7)}


def neighbours(links, n):
    return sorted({b for a, b in links if a == n} | {a for a, b in links if b == n})


def route_discovery(links, src, dst):
    """Flood RREQ; each copy carries the route record so far. Return all routes found."""
    q, found, seen, tx = deque([[src]]), [], {src}, 0
    while q:
        rec = q.popleft()
        cur = rec[-1]
        if cur == dst:
            found.append(rec)
            continue
        tx += 1
        for nb in neighbours(links, cur):
            if nb not in rec and (nb == dst or nb not in seen):
                seen.add(nb)
                q.append(rec + [nb])
    return found, tx


class Cache:
    def __init__(self):
        self.routes = {}

    def add(self, route):
        # a source route also gives routes to every intermediate node (prefixes)
        for i in range(1, len(route)):
            key = (route[0], route[i])
            if key not in self.routes or len(route[:i + 1]) < len(self.routes[key]):
                self.routes[key] = route[:i + 1]

    def remove_link(self, a, b):
        bad = [k for k, r in self.routes.items()
               if any({r[i], r[i + 1]} == {a, b} for i in range(len(r) - 1))]
        for k in bad:
            del self.routes[k]
        return bad


if __name__ == "__main__":
    routes, tx = route_discovery(LINKS, 1, 7)
    print(f"RREQ flood from 1 to 7: {tx} broadcasts; route records reaching 7:")
    for r in routes:
        print("   ", r)
    cache = Cache()
    for r in routes:
        cache.add(r)
    best = cache.routes[(1, 7)]
    print("cached shortest source route 1->7:", best)
    print("data packet header: SRC=1 DST=7 ROUTE=" + "-".join(map(str, best)))
    print("routes learned for free (prefixes):",
          {k: v for k, v in sorted(cache.routes.items()) if k[1] != 7})

    a, b = best[2], best[3]
    print(f"\nlink {a}-{b} breaks -> ROUTE ERROR to source; removed cached entries:",
          cache.remove_link(a, b))
    alt = [r for r in routes if not any({r[i], r[i + 1]} == {a, b} for i in range(len(r) - 1))]
    if alt:
        cache.add(min(alt, key=len))
        print("alternate route from the cache of earlier replies:", cache.routes[(1, 7)],
              "(no new flood needed)")
