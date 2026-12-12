# Course: CSC328 Simulation and Modeling
# Unit 5: Tests for Randomness (independence) - gap test
# Takes the first digit of each random number and records the gaps
# (number of other digits) between repeats of the same digit. Theory:
# F(x) = P(gap <= x) = 1 - 0.9^(x+1). The observed and theoretical CDFs
# are compared with the Kolmogorov-Smirnov statistic.
# Run: python3 sim_gap_test.py

import random
from math import sqrt


def gaps_of(digits):
    last, gaps = {}, []
    for i, d in enumerate(digits):
        if d in last:
            gaps.append(i - last[d] - 1)
        last[d] = i
    return gaps


def gap_test(digits, title):
    gaps = gaps_of(digits)
    n = len(gaps)
    print(f"{title}: {len(digits)} digits, {n} gaps")
    print(f"  {'gap class':>10} {'freq':>5} {'rel':>6} {'cum rel':>8} {'F(x)':>7} {'|diff|':>7}")
    d_max, cum = 0.0, 0
    for lo in range(0, 64, 4):                       # gap classes 0-3, 4-7, ...
        hi = lo + 3
        f = sum(lo <= g <= hi for g in gaps)
        cum += f
        theory = 1 - 0.9 ** (hi + 1)
        diff = abs(cum / n - theory)
        d_max = max(d_max, diff)
        if f or lo < 40:
            print(f"  {lo:4}-{hi:<5} {f:5} {f / n:6.3f} {cum / n:8.3f} {theory:7.3f} {diff:7.3f}")
    crit = 1.36 / sqrt(n)
    print(f"  D = {d_max:.3f}, critical D(0.05) = 1.36/sqrt({n}) = {crit:.3f} ->",
          "independent (do not reject)" if d_max <= crit else "NOT independent (reject)")
    print()


def main():
    rng = random.Random(11)
    gap_test([rng.randrange(10) for _ in range(500)], "random.random() digits")

    # A faulty generator that tends to repeat the previous digit.
    sticky, d = [], 0
    for _ in range(500):
        d = d if rng.random() < 0.3 else rng.randrange(10)
        sticky.append(d)
    gap_test(sticky, "'sticky' generator (30% repeats)")


if __name__ == "__main__":
    main()
