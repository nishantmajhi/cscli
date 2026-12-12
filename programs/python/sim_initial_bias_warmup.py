# Course: CSC328 Simulation and Modeling
# Unit 7: Analysis of Simulation Output - elimination of initial bias
# A queue started empty and idle under-estimates the steady-state delay.
# Averages many replications point by point (ensemble average), smooths it
# with Welch's moving average and picks the warm-up period to delete.
# Run: python3 sim_initial_bias_warmup.py

import random
from math import log

LAM, MU = 0.9, 1.0


def run(seed, n):
    rng = random.Random(seed)
    w, out = 0.0, []
    for _ in range(n):
        w = max(0.0, w - log(1 - rng.random()) / MU + log(1 - rng.random()) / LAM)
        out.append(w)
    return out


def main():
    n, reps = 3000, 200
    runs = [run(seed, n) for seed in range(reps)]
    # Ensemble average over replications, then batches of 50 customers.
    ens = [sum(r[i] for r in runs) / reps for i in range(n)]
    batch = 50
    points = [sum(ens[i:i + batch]) / batch for i in range(0, n, batch)]
    # Welch moving average over +-w batches.
    w = 3
    smooth = [sum(points[max(0, i - w):i + w + 1]) / len(points[max(0, i - w):i + w + 1])
              for i in range(len(points))]
    steady = LAM / (MU * (MU - LAM))
    print(f"M/M/1, rho = {LAM}, started empty. Steady-state mean delay = {steady:.1f}")
    print("Ensemble-averaged delay of customer i (200 replications, Welch smoothing):")
    for i in range(0, len(points), 2):
        bar = "#" * int(smooth[i] * 4)
        print(f"  customers {i * batch:5}-{i * batch + batch - 1:<5} {smooth[i]:6.2f} {bar}")
    warm = next(i for i, v in enumerate(smooth) if v >= 0.95 * steady) * batch
    print(f"\nThe curve levels off near customer {warm}: delete about {warm} customers.")

    biased = sum(sum(r) / n for r in runs) / reps
    trimmed = sum(sum(r[warm:]) / (n - warm) for r in runs) / reps
    print(f"Mean delay keeping all data      : {biased:.2f}")
    print(f"Mean delay after deleting warm-up: {trimmed:.2f}  (true {steady:.2f})")


if __name__ == "__main__":
    main()
