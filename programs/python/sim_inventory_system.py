# Course: CSC328 Simulation and Modeling
# Unit 8: Case study - simulation of an inventory system (M, N) policy
# Banks' refrigerator problem: every N = 5 days the stock is reviewed and
# topped up to level M; daily demand and lead time are random. Shortages
# are backordered. Then compares several (M, N) policies by total cost.
# Run: python3 sim_inventory_system.py

import random

DEMAND = ([0, 1, 2, 3, 4], [0.10, 0.25, 0.35, 0.21, 0.09])
LEAD = ([1, 2, 3], [0.6, 0.3, 0.1])
HOLD_COST, SHORT_COST, ORDER_COST = 1.0, 5.0, 20.0   # per unit-day, per unit-day, per order


def simulate(M, N, days, rng, show=False):
    stock, backlog = 3, 0                     # starting inventory
    pending = (8, 2)                          # first order of 8 arrives in 2 days (Banks)
    cost = holding = shortage = orders = 0
    if show:
        print(f"{'day':>3} {'begin':>5} {'demand':>6} {'end':>4} {'short':>5} {'order':>5} {'arrives in':>10}")
    for day in range(1, days + 1):
        if pending and pending[1] == 0:       # order arrives at the start of the day
            stock += pending[0]
            served = min(stock, backlog)      # backorders are filled first
            stock -= served
            backlog -= served
            pending = None
        begin = stock
        demand = rng.choices(*DEMAND)[0]
        if demand <= stock:
            stock -= demand
        else:
            backlog += demand - stock
            stock = 0
        holding += stock
        shortage += backlog
        order = ""
        if day % N == 0 and pending is None:  # periodic review: order up to M
            qty = M - stock + backlog
            lead = rng.choices(*LEAD)[0]
            pending = (qty, lead)
            orders += 1
            order = qty
        if show:
            due = pending[1] if pending else ""
            print(f"{day:3} {begin:5} {demand:6} {stock:4} {backlog:5} {order!s:>5} {due!s:>10}")
        if pending:
            pending = (pending[0], pending[1] - 1)
    cost = HOLD_COST * holding + SHORT_COST * shortage + ORDER_COST * orders
    return holding / days, shortage / days, cost / days


def main():
    rng = random.Random(4)
    print("Policy M = 11, N = 5, first 25 days")
    avg_inv, avg_short, _ = simulate(11, 5, 25, rng, show=True)
    print(f"Average ending inventory {avg_inv:.2f}, average shortage {avg_short:.2f} units/day")

    print("\nComparing policies over 5000 days (holding 1, shortage 5, order 20):")
    print(f"{'M':>3} {'N':>3} {'avg stock':>10} {'avg short':>10} {'cost/day':>9}")
    best = None
    for M in (9, 11, 13, 15):
        for N in (3, 5, 7):
            inv, short, cost = simulate(M, N, 5000, random.Random(99))
            best = min(best or (cost, M, N), (cost, M, N))
            print(f"{M:3} {N:3} {inv:10.2f} {short:10.2f} {cost:9.2f}")
    print(f"Cheapest policy: M = {best[1]}, N = {best[2]} ({best[0]:.2f} per day)")


if __name__ == "__main__":
    main()
