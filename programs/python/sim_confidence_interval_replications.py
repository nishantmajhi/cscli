# Course: CSC328 Simulation and Modeling
# Unit 7: Analysis of Simulation Output - replications and confidence intervals
# Runs R independent replications of an M/M/1 queue (different seeds),
# builds a t-based 95% confidence interval for the mean delay, finds the
# number of replications needed for a target precision, and compares with
# the batch-means method on one long run.
# Run: python3 sim_confidence_interval_replications.py

import random
from math import ceil, log, sqrt

# Two-sided t critical values t(0.025, df).
T975 = {1: 12.71, 2: 4.30, 3: 3.18, 4: 2.78, 5: 2.57, 6: 2.45, 7: 2.36, 8: 2.31, 9: 2.26,
        10: 2.23, 14: 2.14, 19: 2.09, 24: 2.06, 29: 2.05, 39: 2.02, 49: 2.01}


def t_crit(df):
    keys = [k for k in T975 if k <= df]
    return T975[max(keys)] if df < 60 else 1.96


def delays(lam, mu, n, seed, warmup=200):
    """Lindley recursion: W(i+1) = max(0, W(i) + S(i) - A(i+1))."""
    rng = random.Random(seed)
    w, out = 0.0, []
    for i in range(n + warmup):
        s = -log(1 - rng.random()) / mu
        a = -log(1 - rng.random()) / lam
        w = max(0.0, w + s - a)
        if i >= warmup:                           # delete the initial transient
            out.append(w)
    return out


def ci(values):
    r = len(values)
    mean = sum(values) / r
    s = sqrt(sum((v - mean) ** 2 for v in values) / (r - 1))
    half = t_crit(r - 1) * s / sqrt(r)
    return mean, s, half


def main():
    lam, mu = 0.9, 1.0
    true_wq = lam / (mu * (mu - lam))
    print(f"M/M/1 with rho = {lam / mu}: true mean delay Wq = {true_wq:.2f}\n")

    reps = [sum(d) / len(d) for d in (delays(lam, mu, 2000, seed) for seed in range(10))]
    print("10 replications of 2000 customers, average delay per replication:")
    print("  " + " ".join(f"{x:.2f}" for x in reps))
    mean, s, half = ci(reps)
    print(f"  mean = {mean:.3f}, s = {s:.3f}, t(0.025,9) = {t_crit(9)}")
    print(f"  95% CI: {mean:.3f} +- {half:.3f} = [{mean - half:.3f}, {mean + half:.3f}]"
          f"  contains true value: {mean - half <= true_wq <= mean + half}")

    target = 0.5
    needed = ceil((t_crit(9) * s / target) ** 2)
    print(f"\nReplications needed for half-width {target}: R >= (t s / e)^2 = {needed}")
    reps2 = [sum(d) / len(d) for d in (delays(lam, mu, 2000, 100 + k) for k in range(max(needed, 10)))]
    mean, s, half = ci(reps2)
    print(f"  with R = {len(reps2)}: {mean:.3f} +- {half:.3f}"
          "  (s is re-estimated, so the rule may need another iteration)")

    print("\nCoverage check: 100 independent 10-replication experiments")
    hits = 0
    for e in range(100):
        m, _, h = ci([sum(d) / len(d) for d in (delays(lam, mu, 500, 1000 + 10 * e + k)
                                                for k in range(10))])
        hits += m - h <= true_wq <= m + h
    print(f"  intervals containing the true Wq: {hits}/100 (nominal 95; short runs are biased)")

    long_run = delays(lam, mu, 50000, 7)
    k = 20
    size = len(long_run) // k
    batches = [sum(long_run[i * size:(i + 1) * size]) / size for i in range(k)]
    mean, s, half = ci(batches)
    print(f"\nBatch means: one run of 50000, {k} batches of {size}: {mean:.3f} +- {half:.3f}")


if __name__ == "__main__":
    main()
