# Course: CSC328 Simulation and Modeling
# Unit 2: Models of Arrival Processes - Poisson, non-stationary Poisson,
# batch arrivals. Poisson: exponential interarrival times. NSPP: thinning
# (Lewis-Shedler) with a time-varying rate lambda(t). Batch: Poisson
# arrival epochs, each bringing a random number of customers.
# Run: python3 sim_arrival_processes.py

import random
from math import log


def poisson_process(rng, rate, horizon):
    t, times = 0.0, []
    while True:
        t += -log(1 - rng.random()) / rate       # exponential interarrival time
        if t > horizon:
            return times
        times.append(t)


def rate_of_day(t):
    """Arrivals per hour at a bank open 9:00-17:00 (t in hours since 9:00)."""
    if t < 2:
        return 10
    if t < 4:
        return 30                                # lunch-time rush
    return 15


def nspp_thinning(rng, rate_fn, max_rate, horizon):
    """Generate at the maximum rate, keep each arrival with prob rate(t)/max."""
    t, times = 0.0, []
    while True:
        t += -log(1 - rng.random()) / max_rate
        if t > horizon:
            return times
        if rng.random() <= rate_fn(t) / max_rate:
            times.append(t)


def batch_arrivals(rng, rate, horizon, sizes, probs):
    epochs = poisson_process(rng, rate, horizon)
    return [(t, rng.choices(sizes, probs)[0]) for t in epochs]


def main():
    rng = random.Random(12)

    times = poisson_process(rng, rate=5, horizon=200)
    gaps = [b - a for a, b in zip([0.0] + times, times)]
    counts = [sum(int(t) == h for t in times) for h in range(200)]
    mean_c = sum(counts) / len(counts)
    var_c = sum((c - mean_c) ** 2 for c in counts) / (len(counts) - 1)
    print("Stationary Poisson process, lambda = 5 per hour, 200 hours")
    print(f"  first arrivals: {[round(t, 3) for t in times[:6]]}")
    print(f"  mean interarrival {sum(gaps) / len(gaps):.3f} h (theory 1/lambda = 0.2)")
    print(f"  arrivals per hour: mean {mean_c:.2f}, variance {var_c:.2f} (Poisson: both = 5)")

    print("\nNon-stationary Poisson process by thinning (bank day 9:00-17:00)")
    days = [nspp_thinning(rng, rate_of_day, 30, 8) for _ in range(200)]
    for h in range(8):
        avg = sum(sum(h <= t < h + 1 for t in d) for d in days) / len(days)
        print(f"  {9 + h:2}:00-{10 + h:2}:00 lambda = {rate_of_day(h + 0.5):2}  "
              f"simulated {avg:5.2f}  {'#' * round(avg)}")

    print("\nBatch arrivals: buses arrive (lambda = 2/h) with 1-4 passengers")
    batches = batch_arrivals(rng, 2, 100, [1, 2, 3, 4], [0.4, 0.3, 0.2, 0.1])
    for t, size in batches[:6]:
        print(f"  t = {t:5.2f} h: batch of {size}")
    total = sum(s for _, s in batches)
    print(f"  over 100 h: {len(batches)} batches, {total} customers = {total / 100:.2f} per hour")
    print("  (theory: 2 batches/h x mean batch size 2.0 = 4 customers per hour)")


if __name__ == "__main__":
    main()
