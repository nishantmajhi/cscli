# Course: CSC385 Cognitive Science
# Unit 5/8: Cognition in AI - decision making under risk and uncertainty
# A farmer chooses a crop without knowing the monsoon. Under uncertainty
# (no probabilities) the program applies maximax, maximin (Wald), Hurwicz,
# minimax regret (Savage) and Laplace criteria; under risk it computes
# expected value, expected utility with a concave (risk-averse) utility,
# and the expected value of perfect information (EVPI).
# Run: python3 cog_decision_under_uncertainty.py

import math

STATES = ["drought", "normal", "heavy rain"]
PROBS = [0.2, 0.5, 0.3]
PAYOFF = {                       # profit in thousand rupees
    "rice":    [-20, 60, 90],
    "maize":   [10, 45, 40],
    "millet":  [30, 35, 25],
    "vegetables": [-40, 80, 50],
}


def show_choice(name, scores, best=max):
    pick = best(scores, key=scores.get)
    print(f"  {name:28} " + "  ".join(f"{a}={v:7.2f}" for a, v in scores.items())
          + f"  -> {pick}")


if __name__ == "__main__":
    print("payoff table:", "  ".join(f"{s:>10}" for s in STATES))
    for a, row in PAYOFF.items():
        print(f"  {a:10} " + "  ".join(f"{v:10d}" for v in row))

    print("\nDecisions under uncertainty (probabilities unknown):")
    show_choice("maximax (optimist)", {a: max(r) for a, r in PAYOFF.items()})
    show_choice("maximin (pessimist, Wald)", {a: min(r) for a, r in PAYOFF.items()})
    alpha = 0.6
    show_choice(f"Hurwicz alpha={alpha}",
                {a: alpha * max(r) + (1 - alpha) * min(r) for a, r in PAYOFF.items()})
    col_max = [max(r[j] for r in PAYOFF.values()) for j in range(len(STATES))]
    regret = {a: max(col_max[j] - r[j] for j in range(len(STATES))) for a, r in PAYOFF.items()}
    show_choice("minimax regret (Savage)", regret, best=min)
    show_choice("Laplace (equal likelihood)", {a: sum(r) / len(r) for a, r in PAYOFF.items()})

    print(f"\nDecisions under risk, P = {dict(zip(STATES, PROBS))}:")
    ev = {a: sum(p * v for p, v in zip(PROBS, r)) for a, r in PAYOFF.items()}
    show_choice("expected value", ev)

    def utility(x):                     # concave: diminishing marginal utility
        return 100 * (1 - math.exp(-(x + 50) / 60))
    eu = {a: sum(p * utility(v) for p, v in zip(PROBS, r)) for a, r in PAYOFF.items()}
    show_choice("expected utility (risk averse)", eu)
    for a in PAYOFF:
        ce = -60 * math.log(1 - eu[a] / 100) - 50          # certainty equivalent
        print(f"    {a:10} certainty equivalent {ce:6.2f} (risk premium {ev[a] - ce:5.2f})")

    best_ev = max(ev.values())
    ev_perfect = sum(p * col_max[j] for j, p in enumerate(PROBS))
    print(f"\nEV with perfect forecast = {ev_perfect:.2f}; best EV without = {best_ev:.2f}")
    print(f"EVPI = {ev_perfect - best_ev:.2f} thousand rupees: the most a perfect "
          "monsoon forecast is worth.")
