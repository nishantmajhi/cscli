# Course: CSC328 Simulation and Modeling
# Unit 6: Verification and Validation of Simulation Models
# Naylor and Finger's three-step approach on a bank model: (1) face
# validity, (2) checking assumptions (KS test that observed interarrival
# times are exponential), (3) input-output validation: a t-test comparing
# the model's average delay with the real system's (calibrate if rejected).
# Verification: a long run must reproduce the M/M/1 formula.
# Run: python3 sim_model_validation.py

import random
from math import exp, log, sqrt

# "Real system" data collected at the bank (minutes).
OBSERVED_IAT = [2.1, 0.4, 1.7, 3.9, 0.8, 1.1, 0.2, 2.6, 1.4, 0.9, 5.2, 0.6, 1.9, 0.3, 2.2,
                1.0, 0.7, 3.1, 1.6, 0.5, 2.8, 1.2, 0.1, 1.8, 4.4, 0.9, 1.3, 2.0, 0.6, 1.5]
OBSERVED_DELAY = 2.70           # average customer delay measured on 10 real mornings

T_025_9 = 2.262


def ks_exponential(data):
    lam = len(data) / sum(data)
    xs = sorted(data)
    n = len(xs)
    d = max(max((i + 1) / n - (1 - exp(-lam * x)), (1 - exp(-lam * x)) - i / n)
            for i, x in enumerate(xs))
    return lam, d, 1.36 / sqrt(n)


def bank_model(lam, mean_service, customers, seed):
    """Average delay in queue of the first `customers` customers (Lindley recursion)."""
    rng = random.Random(seed)
    w = total = 0.0                       # the first customer finds the bank empty
    for _ in range(customers):
        total += w
        s = -log(1 - rng.random()) * mean_service
        a = -log(1 - rng.random()) / lam
        w = max(0.0, w + s - a)
    return total / customers


def replicate(lam, mean_service):
    results = [bank_model(lam, mean_service, 90, seed) for seed in range(10)]
    m = sum(results) / 10
    s = sqrt(sum((x - m) ** 2 for x in results) / 9)
    t0 = (m - OBSERVED_DELAY) / (s / sqrt(10))
    return m, s, t0


def main():
    print("Step 1 - face validity: experts agree the model has one teller,")
    print("FIFO queue, random arrivals and service; outputs move in the right")
    print("direction (more arrivals -> longer delays).\n")

    lam, d, crit = ks_exponential(OBSERVED_IAT)
    print("Step 2 - validate assumptions: are interarrival times exponential?")
    print(f"  estimated rate lambda = {lam:.3f}/min, KS D = {d:.3f}, critical = {crit:.3f} ->",
          "accept exponential" if d <= crit else "reject")

    print("\nStep 3 - input-output validation (t-test, 10 replications of a 90-customer morning)")
    for service in (1.0, 1.2):
        m, s, t0 = replicate(lam, service)
        verdict = "model valid" if abs(t0) <= T_025_9 else "reject: calibrate the model"
        print(f"  mean service {service} min: model delay {m:.2f} (s = {s:.2f}) vs real "
              f"{OBSERVED_DELAY}: t0 = {t0:+.2f} -> {verdict}")

    print("\nVerification: a very long run must reproduce the known M/M/1")
    print("result Wq = rho / (mu - lambda) for mean service 1.0:")
    mu = 1.0
    print(f"  simulated {bank_model(lam, 1 / mu, 400000, 1):.3f}, "
          f"formula {lam / mu / (mu - lam):.3f}")


if __name__ == "__main__":
    main()
