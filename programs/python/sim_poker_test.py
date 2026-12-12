# Course: CSC328 Simulation and Modeling
# Unit 5: Tests for Randomness (independence) - poker test
# Looks at the three digits of numbers like 0.255: all different
# (p = 0.72), exactly one pair (p = 0.27) or all three alike (p = 0.01),
# and compares the counts with chi-square (2 degrees of freedom).
# Run: python3 sim_poker_test.py

import random

PROBS = {"all different": 0.72, "one pair": 0.27, "three alike": 0.01}
CHI2_05_DF2 = 5.99


def classify(r):
    digits = f"{r:.3f}"[2:5]
    distinct = len(set(digits))
    return {3: "all different", 2: "one pair", 1: "three alike"}[distinct]


def poker_test(counts, title):
    n = sum(counts.values())
    print(f"{title} (N = {n})")
    chi2 = 0.0
    for name, p in PROBS.items():
        o, e = counts.get(name, 0), n * p
        term = (o - e) ** 2 / e
        chi2 += term
        print(f"  {name:14} O = {o:4}  E = {e:6.1f}  (O-E)^2/E = {term:7.2f}")
    print(f"  X0^2 = {chi2:.2f}, critical chi^2(0.05, 2) = {CHI2_05_DF2} ->",
          "do not reject independence" if chi2 <= CHI2_05_DF2 else "reject independence")
    print()


def main():
    # Banks' example: 1000 three-digit numbers gave 680 / 289 / 31.
    poker_test({"all different": 680, "one pair": 289, "three alike": 31},
               "Banks textbook counts")

    rng = random.Random(3)
    counts = {}
    for _ in range(1000):
        c = classify(rng.random())
        counts[c] = counts.get(c, 0) + 1
    poker_test(counts, "random.random()")

    print("Probabilities from first principles (10 digits):")
    print(f"  all different = 10*9*8/1000 = {10 * 9 * 8 / 1000}")
    print(f"  one pair      = 3*10*9/1000 = {3 * 10 * 9 / 1000}")
    print(f"  three alike   = 10/1000     = {10 / 1000}")


if __name__ == "__main__":
    main()
