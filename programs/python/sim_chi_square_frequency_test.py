# Course: CSC328 Simulation and Modeling
# Unit 5: Tests for Randomness - frequency (uniformity) test with chi-square
# Splits [0,1) into n classes, compares observed counts O with expected
# E = N/n using X0^2 = sum (O-E)^2 / E, and checks it against the
# chi-square critical value at alpha = 0.05 with n-1 degrees of freedom.
# Run: python3 sim_chi_square_frequency_test.py

import random

# Chi-square critical values chi^2(0.05, df) for df = 1..20.
CHI2_05 = [3.84, 5.99, 7.81, 9.49, 11.07, 12.59, 14.07, 15.51, 16.92, 18.31,
           19.68, 21.03, 22.36, 23.68, 25.00, 26.30, 27.59, 28.87, 30.14, 31.41]


def chi_square_test(numbers, classes=10):
    n = len(numbers)
    observed = [0] * classes
    for r in numbers:
        observed[min(int(r * classes), classes - 1)] += 1
    expected = n / classes
    print(f"  {'interval':>13} {'O':>5} {'E':>6} {'(O-E)^2/E':>10}")
    chi2 = 0.0
    for i, o in enumerate(observed):
        term = (o - expected) ** 2 / expected
        chi2 += term
        print(f"  [{i / classes:.1f}, {(i + 1) / classes:.1f}) {o:5} {expected:6.1f} {term:10.3f}")
    critical = CHI2_05[classes - 2]
    print(f"  X0^2 = {chi2:.3f}, critical chi^2(0.05, {classes - 1}) = {critical}")
    print("  ->", "do not reject H0: numbers are uniform" if chi2 <= critical
          else "reject H0: numbers are NOT uniform")
    return chi2


def lcg(seed, a, c, m, n):
    out, x = [], seed
    for _ in range(n):
        x = (a * x + c) % m
        out.append(x / m)
    return out


def main():
    print("Test 1: 100 numbers from Python's Mersenne Twister (seed 42)")
    rng = random.Random(42)
    chi_square_test([rng.random() for _ in range(100)])

    print("\nTest 2: 100 numbers from a poor LCG (a=5, c=1, m=16, period 16)")
    chi_square_test(lcg(1, 5, 1, 16, 100))
    print("  (it passes, although it repeats every 16 numbers: uniformity alone is")
    print("   not enough, independence must be tested too - runs, autocorrelation)")

    print("\nTest 3: a biased generator (R = U^1.3 piles up near 0)")
    chi_square_test([rng.random() ** 1.3 for _ in range(1000)])


if __name__ == "__main__":
    main()
