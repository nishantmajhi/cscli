# Course: CSC328 Simulation and Modeling
# Unit 5: Tests for Randomness (independence) - runs tests
# (1) Runs up and down: mean (2N-1)/3, variance (16N-29)/90.
# (2) Runs above and below the mean 0.5: mean 2n1n2/N + 1/2,
#     variance 2n1n2(2n1n2 - N) / (N^2 (N-1)). Z compared with +-1.96.
# Run: python3 sim_runs_test.py

import random
from math import sqrt

Z_CRIT = 1.96          # alpha = 0.05, two-sided


def runs_up_down(r):
    signs = ["+" if b > a else "-" for a, b in zip(r, r[1:])]
    runs = 1 + sum(1 for a, b in zip(signs, signs[1:]) if a != b)
    n = len(r)
    mean, var = (2 * n - 1) / 3, (16 * n - 29) / 90
    return "".join(signs), runs, mean, var


def runs_above_below(r):
    marks = ["+" if x >= 0.5 else "-" for x in r]
    runs = 1 + sum(1 for a, b in zip(marks, marks[1:]) if a != b)
    n1, n = marks.count("+"), len(r)
    n2 = n - n1
    mean = 2 * n1 * n2 / n + 0.5
    var = 2 * n1 * n2 * (2 * n1 * n2 - n) / (n * n * (n - 1))
    return "".join(marks), runs, mean, var


def report(name, test, r):
    pattern, a, mean, var = test(r)
    z = (a - mean) / sqrt(var)
    print(f"  {name}: {pattern}")
    print(f"    runs = {a}, mean = {mean:.2f}, variance = {var:.2f}, Z0 = {z:.2f} ->",
          "independent (do not reject)" if abs(z) <= Z_CRIT else "NOT independent (reject)")


def check(title, r):
    print(title)
    report("up/down     ", runs_up_down, r)
    report("above/below ", runs_above_below, r)
    print()


def main():
    rng = random.Random(5)
    check("40 numbers from random.random():", [rng.random() for _ in range(40)])

    trend = sorted(rng.random() for _ in range(40))
    check("40 sorted numbers (uniform, but a strong upward trend):", trend)

    zigzag = []
    for _ in range(20):
        zigzag += [rng.uniform(0, 0.5), rng.uniform(0.5, 1)]
    check("40 numbers alternating low/high (too many runs):", zigzag)


if __name__ == "__main__":
    main()
