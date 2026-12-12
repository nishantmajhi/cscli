# Course: CSC328 Simulation and Modeling
# Unit 2: Monte Carlo Simulation - numerical integration
# (1) Sample-mean method: integral = (b-a) * average f(X), X ~ U(a, b),
# (2) hit-or-miss method, (3) a 3-D volume, each with a 95% confidence
# interval from the sample standard deviation.
# Run: python3 sim_monte_carlo_integration.py

import random
from math import exp, pi, sin, sqrt


def sample_mean(rng, f, a, b, n):
    vals = [f(a + (b - a) * rng.random()) for _ in range(n)]
    m = sum(vals) / n
    sd = sqrt(sum((v - m) ** 2 for v in vals) / (n - 1))
    est = (b - a) * m
    half = 1.96 * (b - a) * sd / sqrt(n)
    return est, half


def hit_or_miss(rng, f, a, b, fmax, n):
    hits = sum(1 for _ in range(n) if rng.random() * fmax <= f(a + (b - a) * rng.random()))
    p = hits / n
    area = (b - a) * fmax
    return area * p, 1.96 * area * sqrt(p * (1 - p) / n)


def main():
    rng = random.Random(8)
    n = 50000
    cases = [
        ("x^2 on [0, 1]", lambda x: x * x, 0, 1, 1, 1 / 3),
        ("sin x on [0, pi]", sin, 0, pi, 1, 2.0),
        ("e^(-x^2) on [0, 2]", lambda x: exp(-x * x), 0, 2, 1, 0.8820813908),
    ]
    print(f"N = {n}")
    print(f"{'integral':22} {'exact':>9} {'sample-mean':>20} {'hit-or-miss':>20}")
    for name, f, a, b, fmax, exact in cases:
        e1, h1 = sample_mean(rng, f, a, b, n)
        e2, h2 = hit_or_miss(rng, f, a, b, fmax, n)
        print(f"{name:22} {exact:9.5f} {e1:10.5f} +- {h1:7.5f} {e2:10.5f} +- {h2:7.5f}")
    print("(the sample-mean method has the smaller interval: lower variance)")

    inside = sum(1 for _ in range(n)
                 if sum((2 * rng.random() - 1) ** 2 for _ in range(3)) <= 1)
    print(f"\nVolume of the unit sphere from points in the cube [-1,1]^3:"
          f" {8 * inside / n:.4f} (exact 4/3 pi = {4 / 3 * pi:.4f})")


if __name__ == "__main__":
    main()
