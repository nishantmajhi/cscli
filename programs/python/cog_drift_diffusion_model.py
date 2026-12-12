# Course: CSC385 Cognitive Science
# Unit 2/3: Information-processing models - the drift diffusion model of
# two-choice decisions. Noisy evidence accumulates until it hits +a or -a;
# simulation gives accuracy and reaction-time distributions, compared with
# the analytic accuracy 1/(1+exp(-2va/s^2)), and shows the speed-accuracy
# trade-off when the boundary separation changes.
# Run: python3 cog_drift_diffusion_model.py

import math
import random

DT, S, T0 = 0.001, 1.0, 0.3            # step (s), noise, non-decision time (s)


def trial(v, a, rng):
    x, t = 0.0, 0.0
    sd = S * math.sqrt(DT)
    while abs(x) < a:
        x += v * DT + rng.gauss(0, sd)
        t += DT
    return x > 0, t + T0


def run(v, a, n, rng):
    res = [trial(v, a, rng) for _ in range(n)]
    correct = [t for ok, t in res if ok]
    errors = [t for ok, t in res if not ok]
    return len(correct) / n, correct, errors


def mean(x):
    return sum(x) / len(x) if x else float("nan")


if __name__ == "__main__":
    rng = random.Random(2)
    print(f"{'drift v':>7} {'bound a':>7} {'acc sim':>8} {'acc theory':>10} "
          f"{'mean RT ok':>10} {'mean RT err':>11} {'theory RT':>9}")
    for v, a in ((0.5, 1.0), (1.0, 1.0), (2.0, 1.0), (1.0, 0.5), (1.0, 1.5)):
        acc, ok, err = run(v, a, 1500, rng)
        theory = 1 / (1 + math.exp(-2 * v * a / S ** 2))
        mean_dt = a / v * math.tanh(v * a / S ** 2) + T0       # analytic mean decision time
        print(f"{v:7.1f} {a:7.1f} {acc:8.3f} {theory:10.3f} {mean(ok):10.3f} "
              f"{mean(err):11.3f} {mean_dt:9.3f}")
    print("\nHarder stimuli (low drift) -> slower and less accurate responses;")
    print("wider boundaries (caution) -> slower but more accurate: speed-accuracy trade-off.")

    _, ok, _ = run(1.0, 1.0, 3000, rng)
    print("\nRT distribution, v=1, a=1 (correct responses) - right-skewed like human data:")
    for lo in [0.3 + 0.1 * k for k in range(14)]:
        n = sum(1 for t in ok if lo <= t < lo + 0.1)
        print(f"  {lo:4.1f}-{lo + 0.1:4.1f}s |{'#' * (n // 20)} {n}")
