# Course: CSC328 Simulation and Modeling
# Unit 5: Tests for Randomness (independence) - autocorrelation test
# Tests the correlation between R(i), R(i+m), R(i+2m), ... (lag m starting
# at i): rho = 1/(M+1) * sum R(i+km) R(i+(k+1)m) - 0.25,
# sigma = sqrt(13M + 7) / (12 (M+1)), Z0 = rho / sigma, accept if |Z0| <= 1.96.
# Run: python3 sim_autocorrelation_test.py

import random
from math import sqrt

BANKS = [0.12, 0.01, 0.23, 0.28, 0.89, 0.31, 0.64, 0.28, 0.83, 0.93,
         0.99, 0.15, 0.33, 0.35, 0.91, 0.41, 0.60, 0.27, 0.75, 0.88,
         0.68, 0.49, 0.05, 0.43, 0.95, 0.58, 0.19, 0.36, 0.69, 0.87]


def autocorrelation_test(r, i, m, verbose=False):
    n = len(r)
    big_m = (n - i) // m - 1                    # largest M with i + (M+1)m <= N
    pairs = [(r[i - 1 + k * m], r[i - 1 + (k + 1) * m]) for k in range(big_m + 1)]
    if verbose:
        print("  products:", " + ".join(f"({a:.2f})({b:.2f})" for a, b in pairs))
    rho = sum(a * b for a, b in pairs) / (big_m + 1) - 0.25
    sigma = sqrt(13 * big_m + 7) / (12 * (big_m + 1))
    z = rho / sigma
    verdict = "independent" if abs(z) <= 1.96 else "AUTOCORRELATED"
    print(f"  i={i}, m={m}: M={big_m}, rho={rho:+.4f}, sigma={sigma:.4f}, Z0={z:+.3f} -> {verdict}")


def main():
    print("Banks example (30 numbers), 3rd, 8th, 13th, ... numbers (i = 3, m = 5):")
    autocorrelation_test(BANKS, 3, 5, verbose=True)

    rng = random.Random(2)
    good = [rng.random() for _ in range(500)]
    print("\n500 numbers from random.random(), several lags:")
    for m in (1, 2, 5, 10):
        autocorrelation_test(good, 1, m)

    # Faulty generator: every number is close to the one 5 places earlier.
    bad = [rng.random() for _ in range(5)]
    for k in range(5, 500):
        bad.append((bad[k - 5] + 0.1 * rng.random()) % 1.0)
    print("\nFaulty generator with a hidden period-5 pattern:")
    for m in (1, 2, 5, 10):
        autocorrelation_test(bad, 1, m)


if __name__ == "__main__":
    main()
