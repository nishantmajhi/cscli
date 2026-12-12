# Course: CSC385 Cognitive Science
# Unit 3/8: Cognition and decision making - prospect theory vs expected value
# Implements Kahneman & Tversky's value function (loss aversion, diminishing
# sensitivity) and probability weighting, and reproduces classic choice
# patterns: the Asian disease framing effect, the certainty effect, loss
# aversion in a 50/50 gamble and the fourfold pattern of risk attitudes.
# Run: python3 cog_prospect_theory.py

ALPHA, BETA, LAMBDA, GAMMA_G, GAMMA_L = 0.88, 0.88, 2.25, 0.61, 0.69   # Tversky & Kahneman 1992


def value(x):
    return x ** ALPHA if x >= 0 else -LAMBDA * (-x) ** BETA


def weight(p, gamma):
    return p ** gamma / (p ** gamma + (1 - p) ** gamma) ** (1 / gamma)


def prospect(outcomes):
    """outcomes: list of (probability, amount) with at most one gain and one loss."""
    return sum(weight(p, GAMMA_G if x >= 0 else GAMMA_L) * value(x) for p, x in outcomes if p > 0)


def ev(outcomes):
    return sum(p * x for p, x in outcomes)


def compare(title, a, b):
    va, vb = prospect(a), prospect(b)
    fa = ", ".join(f"{p:.2f} x {x:+d}" for p, x in a)
    fb = ", ".join(f"{p:.2f} x {x:+d}" for p, x in b)
    print(f"{title}\n  A {fa}: EV={ev(a):8.1f} PT={va:8.2f}\n  B {fb}: EV={ev(b):8.1f} PT={vb:8.2f}"
          f"\n  prospect theory predicts: {'A' if va > vb else 'B'}\n")


if __name__ == "__main__":
    print("value function v(x) and probability weights w(p):")
    print("  " + "  ".join(f"v({x})={value(x):.1f}" for x in (-100, -10, 10, 100)))
    print("  " + "  ".join(f"w({p})={weight(p, GAMMA_G):.3f}" for p in (0.01, 0.1, 0.5, 0.9, 0.99)))
    print()
    # Asian disease problem: 600 lives, gains frame vs losses frame
    compare("Framing (gain frame: lives saved)", [(1.0, 200)], [(1 / 3, 600), (2 / 3, 0)])
    compare("Framing (loss frame: lives lost)", [(1.0, -400)], [(1 / 3, 0), (2 / 3, -600)])
    compare("Certainty effect", [(1.0, 3000)], [(0.8, 4000), (0.2, 0)])
    compare("Loss aversion: 50/50 win 150 / lose 100 vs nothing",
            [(0.5, 150), (0.5, -100)], [(1.0, 0)])
    print("Fourfold pattern (certainty equivalent of a gamble):")
    for p, x in ((0.05, 100), (0.95, 100), (0.05, -100), (0.95, -100)):
        target = prospect([(p, x)])
        ce = target ** (1 / ALPHA) if target >= 0 else -((-target / LAMBDA) ** (1 / BETA))
        attitude = "risk seeking" if ce > p * x else "risk averse"     # CE above EV
        print(f"  {int(p * 100):2d}% chance of {x:+d}: EV={p * x:+6.1f} CE={ce:+7.2f} -> {attitude}")
