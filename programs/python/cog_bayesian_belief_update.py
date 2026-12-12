# Course: CSC385 Cognitive Science
# Unit 3/8: Problem understanding and cognition in AI - Bayesian reasoning
# Compares normative Bayesian updating with typical human judgements:
# the medical-test problem (base-rate neglect), the taxicab problem
# (Tversky & Kahneman), natural-frequency presentation, and sequential
# updating of a belief about a coin as evidence arrives.
# Run: python3 cog_bayesian_belief_update.py

from fractions import Fraction


def posterior(prior, hit, false_alarm):
    """P(H | positive evidence) by Bayes' rule."""
    return prior * hit / (prior * hit + (1 - prior) * false_alarm)


if __name__ == "__main__":
    print("1. Medical test: prevalence 1%, sensitivity 90%, false positive rate 9%")
    p = posterior(0.01, 0.90, 0.09)
    print(f"   P(disease | positive) = {p:.3f}  (most doctors answer ~0.80-0.90)")
    print("   natural frequencies: of 1000 people, 10 are ill and 9 of them test positive;")
    print(f"   of 990 healthy, {990 * 0.09:.0f} test positive -> 9 / (9 + 89) = {9 / 98:.3f}")

    print("\n2. Taxicab problem: 15% of cabs are Blue, 85% Green;")
    print("   a witness who is 80% reliable says the cab was Blue.")
    p = posterior(0.15, 0.80, 0.20)
    print(f"   P(Blue | witness says Blue) = {p:.3f}  (typical answer 0.80 ignores the base rate)")

    print("\n3. Effect of the base rate on the same evidence (hit 0.8, false alarm 0.2):")
    for prior in (0.01, 0.05, 0.15, 0.3, 0.5, 0.8):
        print(f"   prior {prior:4.2f} -> posterior {posterior(prior, 0.8, 0.2):.3f}")

    print("\n4. Sequential updating: is this coin fair (p=0.5) or biased (p=0.8 heads)?")
    flips = "HHTHHHHTHH"
    belief = Fraction(1, 2)                      # P(biased)
    for k, f in enumerate(flips, 1):
        like_b = Fraction(4, 5) if f == "H" else Fraction(1, 5)
        like_f = Fraction(1, 2)
        belief = belief * like_b / (belief * like_b + (1 - belief) * like_f)
        print(f"   flip {k:2d} = {f}: P(biased) = {float(belief):.3f}")
    print("   Yesterday's posterior becomes today's prior - evidence accumulates.")
