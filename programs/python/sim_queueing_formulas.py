# Course: CSC328 Simulation and Modeling
# Unit 3: Queuing notation (Kendall A/B/c/N/K) and measures of performance
# Steady-state formulas for M/M/1, M/M/c (Erlang C), M/M/1/N (finite
# capacity), M/M/c/c (Erlang B loss system), M/G/1 (Pollaczek-Khinchine,
# including M/D/1) and the finite-population M/M/1//K model.
# Little's law L = lambda W ties the measures together.
# Run: python3 sim_queueing_formulas.py

from math import factorial


def mm1(lam, mu):
    rho = lam / mu
    L = rho / (1 - rho)
    return {"rho": rho, "L": L, "Lq": rho * rho / (1 - rho), "W": L / lam, "Wq": rho / (mu - lam),
            "P0": 1 - rho}


def mmc(lam, mu, c):
    a, rho = lam / mu, lam / (c * mu)
    p0 = 1 / (sum(a ** n / factorial(n) for n in range(c)) + a ** c / (factorial(c) * (1 - rho)))
    pwait = a ** c / (factorial(c) * (1 - rho)) * p0          # Erlang C formula
    lq = pwait * rho / (1 - rho)
    wq = lq / lam
    return {"rho": rho, "L": lq + a, "Lq": lq, "W": wq + 1 / mu, "Wq": wq, "P0": p0, "Pwait": pwait}


def mm1n(lam, mu, n):
    rho = lam / mu
    if rho == 1:
        probs = [1 / (n + 1)] * (n + 1)
    else:
        probs = [(1 - rho) * rho ** k / (1 - rho ** (n + 1)) for k in range(n + 1)]
    L = sum(k * p for k, p in enumerate(probs))
    lam_eff = lam * (1 - probs[n])                             # blocked customers are lost
    Lq = L - (1 - probs[0])
    return {"rho": lam_eff / mu, "L": L, "Lq": Lq, "W": L / lam_eff, "Wq": Lq / lam_eff,
            "P0": probs[0], "Pblock": probs[n]}


def erlang_b(a, c):
    b = 1.0
    for k in range(1, c + 1):                                  # stable recursion
        b = a * b / (k + a * b)
    return b


def mg1(lam, mean_s, var_s):
    rho = lam * mean_s
    lq = (lam ** 2 * var_s + rho ** 2) / (2 * (1 - rho))       # Pollaczek-Khinchine
    wq = lq / lam
    return {"rho": rho, "L": lq + rho, "Lq": lq, "W": wq + mean_s, "Wq": wq, "P0": 1 - rho}


def finite_population(lam, mu, k):
    """M/M/1//K: K customers (e.g. machines), each fails at rate lam when up."""
    terms = [factorial(k) / factorial(k - n) * (lam / mu) ** n for n in range(k + 1)]
    p0 = 1 / sum(terms)
    probs = [t * p0 for t in terms]
    L = sum(n * p for n, p in enumerate(probs))
    lam_eff = sum((k - n) * lam * p for n, p in enumerate(probs))
    Lq = L - (1 - p0)
    return {"rho": 1 - p0, "L": L, "Lq": Lq, "W": L / lam_eff, "Wq": Lq / lam_eff, "P0": p0}


def show(name, m):
    extra = "".join(f"  {k}={v:.3f}" for k, v in m.items() if k in ("Pwait", "Pblock"))
    print(f"{name:30} {m['rho']:6.3f} {m['L']:7.3f} {m['Lq']:7.3f} {m['W']:7.3f} "
          f"{m['Wq']:7.3f} {m['P0']:6.3f}{extra}")


def main():
    lam, mu = 4.0, 5.0                     # customers per hour
    print(f"Arrival rate lambda = {lam}/h, service rate mu = {mu}/h per server")
    print(f"{'model':30} {'rho':>6} {'L':>7} {'Lq':>7} {'W':>7} {'Wq':>7} {'P0':>6}")
    show("M/M/1", mm1(lam, mu))
    show("M/M/2", mmc(lam, mu, 2))
    show("M/M/3", mmc(lam, mu, 3))
    show("M/M/1/5 (room for 5)", mm1n(lam, mu, 5))
    show("M/D/1 (constant service)", mg1(lam, 1 / mu, 0.0))
    show("M/G/1 (service sd=0.3h)", mg1(lam, 1 / mu, 0.3 ** 2))
    show("M/M/1//6 (6 machines, 0.5/h)", finite_population(0.5, mu, 6))

    m = mm1(lam, mu)
    print(f"\nLittle's law check for M/M/1: L = {m['L']:.3f}, lambda*W = {lam * m['W']:.3f}")
    print("Constant service (M/D/1) halves Lq compared with M/M/1: variability causes queues.")

    print("\nErlang B (M/M/c/c): telephone trunks needed for 10 Erlang of traffic")
    for c in (10, 12, 14, 16, 18):
        print(f"   c = {c:2}: blocking probability {erlang_b(10, c):.4f}")


if __name__ == "__main__":
    main()
