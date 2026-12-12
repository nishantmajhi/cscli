# Course: CSC328 Simulation and Modeling
# Unit 2: Monte Carlo Simulation - the newsvendor (newspaper seller) problem
# Banks' example: papers cost 33 cents and sell for 50 cents, scrap is 5
# cents. Day type (good/fair/poor) and demand are drawn from tables with
# random digits. Simulates 20 days by hand-style table, then finds the
# best number of papers to buy over many days.
# Run: python3 sim_newspaper_seller_problem.py

import random

COST, PRICE, SCRAP = 0.33, 0.50, 0.05
DAY_TYPES = [("good", 0.35), ("fair", 0.45), ("poor", 0.20)]
DEMANDS = [40, 50, 60, 70, 80, 90, 100]
DEMAND_PROB = {
    "good": [0.03, 0.05, 0.15, 0.20, 0.35, 0.15, 0.07],
    "fair": [0.10, 0.18, 0.40, 0.20, 0.08, 0.04, 0.00],
    "poor": [0.44, 0.22, 0.16, 0.12, 0.06, 0.00, 0.00],
}


def lookup(digits, items, probs):
    """Map random digits (00-99) to an item using cumulative probability ranges."""
    cum = 0
    for item, p in zip(items, probs):
        cum += round(p * 100)
        if digits < cum:
            return item
    return items[-1]


def one_day(rng, bought):
    d1, d2 = rng.randrange(100), rng.randrange(100)
    kind = lookup(d1, [k for k, _ in DAY_TYPES], [p for _, p in DAY_TYPES])
    demand = lookup(d2, DEMANDS, DEMAND_PROB[kind])
    sold = min(demand, bought)
    revenue = sold * PRICE
    lost = max(0, demand - bought) * (PRICE - COST)        # lost profit from excess demand
    salvage = (bought - sold) * SCRAP
    profit = revenue - bought * COST - lost + salvage
    return d1, kind, d2, demand, revenue, lost, salvage, profit


def main():
    rng = random.Random(33)
    bought = 70
    print(f"Buying {bought} papers a day, 20 simulated days")
    print(f"{'day':>3} {'RD':>3} {'type':>5} {'RD':>3} {'dem':>4} {'revenue':>8} "
          f"{'lost':>6} {'scrap':>6} {'profit':>7}")
    total = 0
    for day in range(1, 21):
        d1, kind, d2, demand, rev, lost, salv, prof = one_day(rng, bought)
        total += prof
        print(f"{day:3} {d1:3} {kind:>5} {d2:3} {demand:4} {rev:8.2f} {lost:6.2f} "
              f"{salv:6.2f} {prof:7.2f}")
    print(f"Total profit for 20 days: ${total:.2f}")

    print("\nAverage daily profit over 10000 days for each purchase quantity:")
    best = None
    for q in range(40, 101, 10):
        r2 = random.Random(1)                    # common random numbers for a fair comparison
        avg = sum(one_day(r2, q)[-1] for _ in range(10000)) / 10000
        best = max(best or (avg, q), (avg, q))
        print(f"   buy {q:3}: ${avg:6.2f} {'#' * int(avg * 6)}")
    print(f"Best policy: buy {best[1]} papers (about ${best[0]:.2f} per day)")


if __name__ == "__main__":
    main()
