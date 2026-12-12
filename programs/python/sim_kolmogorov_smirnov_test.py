# Course: CSC328 Simulation and Modeling
# Unit 5: Tests for Randomness - Kolmogorov-Smirnov test for uniformity
# Sorts the numbers, computes D+ = max(i/N - R(i)), D- = max(R(i) - (i-1)/N)
# and D = max(D+, D-), and compares D with the critical value D(alpha, N).
# Run: python3 sim_kolmogorov_smirnov_test.py

import random
from math import sqrt

# Critical values D(0.05, N) for small N; for N > 35 use 1.36 / sqrt(N).
KS_05 = {1: 0.975, 2: 0.842, 3: 0.708, 4: 0.624, 5: 0.565, 6: 0.521, 7: 0.486,
         8: 0.457, 9: 0.432, 10: 0.410, 15: 0.338, 20: 0.294, 25: 0.27, 30: 0.24, 35: 0.23}


def critical(n):
    return KS_05[n] if n in KS_05 else 1.36 / sqrt(n)


def ks_test(numbers, show_table=True):
    r = sorted(numbers)
    n = len(r)
    d_plus = max((i + 1) / n - r[i] for i in range(n))
    d_minus = max(r[i] - i / n for i in range(n))
    if show_table:
        print(f"  {'i':>3} {'R(i)':>6} {'i/N':>6} {'i/N-R(i)':>9} {'R(i)-(i-1)/N':>13}")
        for i in range(n):
            print(f"  {i + 1:3} {r[i]:6.2f} {(i + 1) / n:6.2f} {(i + 1) / n - r[i]:9.2f}"
                  f" {r[i] - i / n:13.2f}")
    d = max(d_plus, d_minus)
    dc = critical(n)
    print(f"  D+ = {d_plus:.3f}, D- = {d_minus:.3f}, D = {d:.3f}, D(0.05, {n}) = {dc:.3f}")
    print("  ->", "do not reject H0 (uniform)" if d <= dc else "reject H0 (not uniform)")


def main():
    print("Banks example: 0.44, 0.81, 0.14, 0.05, 0.93")
    ks_test([0.44, 0.81, 0.14, 0.05, 0.93])

    rng = random.Random(7)
    print("\n100 numbers from random.random():")
    ks_test([rng.random() for _ in range(100)], show_table=False)

    print("\n200 numbers from a faulty generator squeezed into [0.2, 0.8]:")
    ks_test([0.2 + 0.6 * rng.random() for _ in range(200)], show_table=False)


if __name__ == "__main__":
    main()
