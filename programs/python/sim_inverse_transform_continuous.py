# Course: CSC328 Simulation and Modeling
# Unit 5: Random Variate Generation - inverse-transform technique
# Solves R = F(X) for X: exponential X = -ln(1-R)/lambda, uniform
# X = a + (b-a)R, Weibull X = alpha(-ln(1-R))^(1/beta), triangular and an
# empirical continuous distribution. Sample means are compared with theory.
# Run: python3 sim_inverse_transform_continuous.py

import random
from math import gamma, log, sqrt


def exponential(r, lam):
    return -log(1 - r) / lam


def uniform(r, a, b):
    return a + (b - a) * r


def weibull(r, alpha, beta):
    return alpha * (-log(1 - r)) ** (1 / beta)


def triangular(r, a, c, b):
    """Min a, mode c, max b."""
    fc = (c - a) / (b - a)
    if r <= fc:
        return a + sqrt(r * (b - a) * (c - a))
    return b - sqrt((1 - r) * (b - a) * (b - c))


# Empirical repair times (Banks): interval upper bounds and cumulative probs.
EMP_X = [0.0, 0.5, 1.0, 1.5, 2.0]
EMP_F = [0.0, 0.31, 0.41, 0.66, 1.00]


def empirical(r):
    """Linear interpolation inside the class where F(x(i-1)) < r <= F(x(i))."""
    for i in range(1, len(EMP_X)):
        if r <= EMP_F[i]:
            slope = (EMP_X[i] - EMP_X[i - 1]) / (EMP_F[i] - EMP_F[i - 1])
            return EMP_X[i - 1] + slope * (r - EMP_F[i - 1])
    return EMP_X[-1]


def histogram(values, lo, hi, bins=10, width=40):
    counts = [0] * bins
    for v in values:
        if lo <= v < hi:
            counts[int((v - lo) / (hi - lo) * bins)] += 1
    top = max(counts)
    for i, c in enumerate(counts):
        a = lo + i * (hi - lo) / bins
        print(f"    {a:5.2f} | {'#' * (c * width // top)}")


def main():
    rng = random.Random(1)
    n = 20000
    print("Exponential, lambda = 1: first five variates from R")
    for _ in range(5):
        r = rng.random()
        print(f"  R = {r:.4f} -> X = -ln(1-R) = {exponential(r, 1):.4f}")

    cases = [
        ("Exponential(lambda=2)", lambda r: exponential(r, 2), 0.5),
        ("Uniform(5, 15)", lambda r: uniform(r, 5, 15), 10.0),
        ("Weibull(alpha=2, beta=1.5)", lambda r: weibull(r, 2, 1.5), 2 * gamma(1 + 1 / 1.5)),
        ("Triangular(0, 1, 2)", lambda r: triangular(r, 0, 1, 2), 1.0),
        ("Empirical repair times", empirical,
         sum((EMP_X[i - 1] + EMP_X[i]) / 2 * (EMP_F[i] - EMP_F[i - 1]) for i in range(1, 5))),
    ]
    print(f"\n{'distribution':28} {'sample mean':>12} {'theory':>8}   (n = {n})")
    samples = {}
    for name, gen, mean in cases:
        xs = [gen(rng.random()) for _ in range(n)]
        samples[name] = xs
        print(f"{name:28} {sum(xs) / n:12.4f} {mean:8.4f}")

    print("\nHistogram of Exponential(lambda=2):")
    histogram(samples["Exponential(lambda=2)"], 0, 2.5)
    print("Histogram of Triangular(0, 1, 2):")
    histogram(samples["Triangular(0, 1, 2)"], 0, 2)


if __name__ == "__main__":
    main()
