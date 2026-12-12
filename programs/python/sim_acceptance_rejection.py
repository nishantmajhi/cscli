# Course: CSC328 Simulation and Modeling
# Unit 5: Random Variate Generation - acceptance-rejection technique
# To sample from a density f(x) on [a, b] with f(x) <= c: draw X uniform
# on [a, b] and R uniform on [0, 1]; accept X if R <= f(X)/c, else retry.
# Examples: Beta(2, 4) and a density with no closed-form inverse CDF.
# Run: python3 sim_acceptance_rejection.py

import random
from math import exp, pi, sqrt


def beta24(x):
    return 20 * x * (1 - x) ** 3                 # Beta(2, 4) density, max 2.109 at x = 0.25


def bimodal(x):
    """Mixture of two bell shapes on [0, 10]; its CDF cannot be inverted by hand."""
    g = lambda m, s: exp(-((x - m) / s) ** 2 / 2) / (s * sqrt(2 * pi))
    return 0.6 * g(3, 0.8) + 0.4 * g(7, 1.2)


def accept_reject(rng, f, a, b, c):
    tries = 0
    while True:
        tries += 1
        x = a + (b - a) * rng.random()           # candidate from the uniform "envelope"
        if rng.random() <= f(x) / c:             # accept with probability f(x)/c
            return x, tries


def histogram(xs, lo, hi, bins=20):
    counts = [0] * bins
    for x in xs:
        counts[min(int((x - lo) / (hi - lo) * bins), bins - 1)] += 1
    top = max(counts)
    for i, c in enumerate(counts):
        print(f"   {lo + i * (hi - lo) / bins:5.2f} | {'#' * (c * 45 // top)}")


def run(name, f, a, b, c, rng, n=20000):
    results = [accept_reject(rng, f, a, b, c) for _ in range(n)]
    xs = [x for x, _ in results]
    tries = sum(t for _, t in results)
    print(f"{name}: c = {c}, area of envelope = c(b-a) = {c * (b - a):.2f}")
    print(f"   acceptance rate {n / tries:.3f} (theory 1/(c(b-a)) = {1 / (c * (b - a)):.3f}),"
          f" sample mean {sum(xs) / n:.3f}")
    histogram(xs, a, b)
    print()


def main():
    rng = random.Random(9)
    print("Step-by-step for Beta(2, 4) with c = 2.11:")
    for _ in range(5):
        x, r = rng.random(), rng.random()
        ok = r <= beta24(x) / 2.11
        print(f"   X = {x:.3f}, R = {r:.3f}, f(X)/c = {beta24(x) / 2.11:.3f} -> "
              f"{'accept' if ok else 'reject'}")
    print()
    run("Beta(2, 4) (theory mean 1/3)", beta24, 0, 1, 2.11, rng)
    run("Bimodal mixture on [0, 10]", bimodal, 0, 10, 0.31, rng)


if __name__ == "__main__":
    main()
