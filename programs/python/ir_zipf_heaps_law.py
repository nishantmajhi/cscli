# Course: CSC413 Information Retrieval
# Unit 2: Word statistics - Zipf's law and Heaps' law
# Generates a seeded synthetic corpus whose word choice follows a Zipf
# distribution, then measures rank x frequency (Zipf: f ~ C / r) and the
# vocabulary growth V = K n^beta (Heaps), fitted by least squares on logs.
# Run: python3 ir_zipf_heaps_law.py

import math
import random
from collections import Counter

VOCAB = 200_000
N_TOKENS = 100_000


def corpus(seed=11):
    rng = random.Random(seed)
    cum, total = [], 0.0
    for r in range(1, VOCAB + 1):                           # Zipf with s = 1
        total += 1 / r
        cum.append(total)
    words = [f"w{r}" for r in range(1, VOCAB + 1)]
    return rng.choices(words, cum_weights=cum, k=N_TOKENS)


def fit_line(xs, ys):
    n = len(xs)
    mx, my = sum(xs) / n, sum(ys) / n
    b = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)
    return my - b * mx, b


if __name__ == "__main__":
    toks = corpus()
    freq = Counter(toks).most_common()
    print("Zipf's law: frequency x rank should be roughly constant")
    print(f"  {'rank':>5} {'word':>7} {'freq':>6} {'r*f':>7}")
    for r in (1, 2, 3, 5, 10, 20, 50, 100, 500, 1000):
        w, f = freq[r - 1]
        print(f"  {r:5} {w:>7} {f:6} {r * f:7}")
    xs = [math.log(r) for r in range(1, 1001)]
    ys = [math.log(freq[r - 1][1]) for r in range(1, 1001)]
    a, b = fit_line(xs, ys)
    print(f"  log f = {a:.2f} + ({b:.3f}) log r   -> Zipf exponent ~ {-b:.2f}")

    print("\nHeaps' law: vocabulary size V after n tokens")
    seen, pts = set(), []
    for i, t in enumerate(toks, 1):
        seen.add(t)
        if i in (100, 300, 1000, 3000, 10000, 30000, 100000):
            pts.append((i, len(seen)))
    a, beta = fit_line([math.log(n) for n, _ in pts], [math.log(v) for _, v in pts])
    for n, v in pts:
        print(f"  n = {n:6}  V = {v:5}  predicted {math.exp(a) * n ** beta:7.0f}")
    print(f"  fitted V = {math.exp(a):.2f} * n^{beta:.3f}")
