# Course: CSC413 Information Retrieval
# Unit 6: Link analysis - HITS (hubs and authorities)
# Builds the base set for a query (root pages plus their in/out neighbours)
# and iterates a = A^T h, h = A a with normalisation until convergence.
# Good hubs point to good authorities; good authorities are pointed to by
# good hubs.
# Run: python3 ir_hits.py

import math

WEB = {
    "portal": ["tu.edu.np", "ioe.edu.np", "ku.edu.np"],
    "blog1": ["tu.edu.np", "ku.edu.np"],
    "blog2": ["tu.edu.np", "ioe.edu.np", "news"],
    "tu.edu.np": ["iost"],
    "ioe.edu.np": ["tu.edu.np"],
    "ku.edu.np": [],
    "news": ["blog1"],
    "iost": ["tu.edu.np"],
    "shop": ["ads"],
    "ads": [],
}
ROOT = {"tu.edu.np", "blog2"}           # pages matching the query "university nepal"


def base_set(web, root):
    base = set(root)
    for p in root:
        base |= set(web[p])                              # pages it points to
        base |= {q for q in web if p in web[q]}          # pages pointing to it
    return sorted(base)


def hits(web, pages, iters=100):
    hub = {p: 1.0 for p in pages}
    auth = {p: 1.0 for p in pages}
    for _ in range(iters):
        auth = {p: sum(hub[q] for q in pages if p in web[q]) for p in pages}
        n = math.sqrt(sum(v * v for v in auth.values()))
        auth = {p: v / n for p, v in auth.items()}
        hub = {p: sum(auth[r] for r in web[p] if r in auth) for p in pages}
        n = math.sqrt(sum(v * v for v in hub.values()))
        hub = {p: v / n for p, v in hub.items()}
    return hub, auth


if __name__ == "__main__":
    pages = base_set(WEB, ROOT)
    print("Root set:", sorted(ROOT))
    print("Base set:", pages)
    hub, auth = hits(WEB, pages)
    print(f"\n{'page':12}{'authority':>10}{'hub':>8}")
    for p in sorted(pages, key=lambda p: -auth[p]):
        print(f"{p:12}{auth[p]:10.4f}{hub[p]:8.4f}")
    print("\nTop authority:", max(pages, key=auth.get), "| top hub:", max(pages, key=hub.get))
