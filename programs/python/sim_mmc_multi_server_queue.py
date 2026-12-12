# Course: CSC328 Simulation and Modeling
# Unit 3: Multiple-server queueing system - M/M/c bank simulation
# A bank with c tellers and one common queue, simulated with an event list.
# Runs c = 1..4 tellers, compares simulated waits with the Erlang C formula
# and picks the smallest c that keeps the average wait under 2 minutes.
# Run: python3 sim_mmc_multi_server_queue.py

import heapq
import random
from math import factorial, log


def simulate(lam, mu, c, customers, seed):
    rng = random.Random(seed)
    expo = lambda rate: -log(1 - rng.random()) / rate
    fel = [(expo(lam), "ARR")]
    free, queue, waits, clock, busy_area, last = c, [], [], 0.0, 0.0, 0.0
    while len(waits) < customers:
        clock, kind = heapq.heappop(fel)
        busy_area += (c - free) * (clock - last)
        last = clock
        if kind == "ARR":
            heapq.heappush(fel, (clock + expo(lam), "ARR"))
            if free:
                free -= 1
                waits.append(0.0)
                heapq.heappush(fel, (clock + expo(mu), "DEP"))
            else:
                queue.append(clock)
        else:
            if queue:
                waits.append(clock - queue.pop(0))
                heapq.heappush(fel, (clock + expo(mu), "DEP"))
            else:
                free += 1
    return sum(waits) / len(waits), sum(w > 0 for w in waits) / len(waits), busy_area / (c * clock)


def erlang_c_wq(lam, mu, c):
    a, rho = lam / mu, lam / (c * mu)
    if rho >= 1:
        return float("inf"), 1.0
    p0 = 1 / (sum(a ** n / factorial(n) for n in range(c)) + a ** c / (factorial(c) * (1 - rho)))
    pw = a ** c / (factorial(c) * (1 - rho)) * p0
    return pw / (c * mu - lam), pw


def main():
    lam, mu = 1.5, 0.6                  # customers per minute; one teller serves 0.6/min
    print(f"Bank: arrivals lambda = {lam}/min, each teller mu = {mu}/min "
          f"(offered load {lam / mu:.1f} tellers)")
    print(f"{'tellers':>7} {'sim Wq':>8} {'formula Wq':>11} {'sim P(wait)':>12} "
          f"{'formula':>8} {'utilisation':>12}")
    chosen = None
    for c in range(1, 6):
        wq_f, pw_f = erlang_c_wq(lam, mu, c)
        if wq_f == float("inf"):
            print(f"{c:7}   unstable: lambda >= c*mu, the queue grows without limit")
            continue
        wq, pw, util = simulate(lam, mu, c, 40000, seed=c)
        print(f"{c:7} {wq:8.3f} {wq_f:11.3f} {pw:12.3f} {pw_f:8.3f} {util:12.3f}")
        if chosen is None and wq < 2:
            chosen = c
    print(f"\nSmallest number of tellers with average wait under 2 minutes: {chosen}")


if __name__ == "__main__":
    main()
