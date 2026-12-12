# Course: CSC413 Information Retrieval
# Unit 6: Link analysis - PageRank
# Computes PageRank by power iteration with damping d = 0.85:
# PR(p) = (1-d)/N + d * sum PR(q)/outdeg(q) over pages q linking to p;
# dangling pages spread their rank evenly. Shows convergence and the effect
# of a link farm.
# Run: python3 ir_pagerank.py

LINKS = {
    "A": ["B", "C"],
    "B": ["C"],
    "C": ["A"],
    "D": ["C"],
    "E": ["A", "D", "C"],
    "F": [],            # dangling page (no out-links)
}


def pagerank(links, d=0.85, tol=1e-10, max_iter=200, verbose=False):
    pages = sorted(links)
    N = len(pages)
    pr = {p: 1 / N for p in pages}
    for it in range(1, max_iter + 1):
        dangling = sum(pr[p] for p in pages if not links[p])
        new = {}
        for p in pages:
            incoming = sum(pr[q] / len(links[q]) for q in pages if p in links[q])
            new[p] = (1 - d) / N + d * (incoming + dangling / N)
        delta = sum(abs(new[p] - pr[p]) for p in pages)
        pr = new
        if verbose and it <= 5:
            print(f"  iter {it}: " + " ".join(f"{p}={pr[p]:.4f}" for p in pages))
        if delta < tol:
            return pr, it
    return pr, max_iter


if __name__ == "__main__":
    print("Power iteration (first 5 iterations):")
    pr, it = pagerank(LINKS, verbose=True)
    print(f"Converged after {it} iterations; sum of ranks = {sum(pr.values()):.6f}")
    for p, r in sorted(pr.items(), key=lambda x: -x[1]):
        print(f"  {p}  {r:.4f}  " + "#" * int(r * 100))
    farm = dict(LINKS)
    for i in range(5):                      # five spam pages all pointing to F
        farm[f"S{i}"] = ["F"]
    farm["F"] = ["S0"]
    pr2, _ = pagerank(farm)
    print("\nAfter adding a link farm of 5 pages pointing to F:")
    for p in sorted(LINKS):
        print(f"  {p}  {pr[p]:.4f} -> {pr2[p]:.4f}")
