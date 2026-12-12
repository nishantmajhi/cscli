# Course: CSC328 Simulation and Modeling
# Unit 4: Markov Chains - features, n-step transitions and steady state
# A brand-switching example (three soap brands): the next purchase depends
# only on the current brand (Markov property). Computes P^n, solves pi = pi P
# for the steady state and checks it by simulating a long chain.
# Run: python3 sim_markov_chain.py

import random

STATES = ["Brand A", "Brand B", "Brand C"]
P = [[0.80, 0.10, 0.10],
     [0.20, 0.70, 0.10],
     [0.10, 0.30, 0.60]]


def matmul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(len(b))) for j in range(len(b[0]))]
            for i in range(len(a))]


def vecmul(v, m):
    return [sum(v[k] * m[k][j] for k in range(len(v))) for j in range(len(m[0]))]


def steady_state(p):
    """Solve pi (P - I) = 0 with sum(pi) = 1 by Gaussian elimination."""
    n = len(p)
    # Equations: for each j, sum_i pi_i (P[i][j] - delta_ij) = 0; replace last with sum = 1.
    a = [[p[i][j] - (i == j) for i in range(n)] for j in range(n)]
    a[-1] = [1.0] * n
    b = [0.0] * (n - 1) + [1.0]
    for col in range(n):
        piv = max(range(col, n), key=lambda r: abs(a[r][col]))
        a[col], a[piv], b[col], b[piv] = a[piv], a[col], b[piv], b[col]
        for r in range(n):
            if r != col:
                f = a[r][col] / a[col][col]
                a[r] = [x - f * y for x, y in zip(a[r], a[col])]
                b[r] -= f * b[col]
    return [b[i] / a[i][i] for i in range(n)]


def show(m, title):
    print(title)
    print("          " + "".join(f"{s:>9}" for s in STATES))
    for s, row in zip(STATES, m):
        print(f"  {s:8}" + "".join(f"{x:9.4f}" for x in row))


def main():
    show(P, "One-step transition matrix P:")
    p2 = matmul(P, P)
    show(p2, "\nTwo-step matrix P^2 (e.g. A today -> C in two purchases):")
    pn = P
    for _ in range(19):
        pn = matmul(pn, P)
    show(pn, "\nP^20: every row converges to the same distribution:")

    share = [0.3, 0.3, 0.4]
    print("\nMarket share week by week, starting from", share)
    for week in range(1, 6):
        share = vecmul(share, P)
        print(f"  week {week}: " + ", ".join(f"{x:.4f}" for x in share))

    pi = steady_state(P)
    print("\nSteady state pi = pi P:", ", ".join(f"{s} {x:.4f}" for s, x in zip(STATES, pi)))
    print("Mean recurrence times 1/pi:", ", ".join(f"{1 / x:.2f}" for x in pi))

    rng = random.Random(1)
    state, visits = 0, [0, 0, 0]
    for _ in range(100000):
        state = rng.choices(range(3), P[state])[0]
        visits[state] += 1
    print("Simulated long-run fractions:", ", ".join(f"{v / 100000:.4f}" for v in visits))


if __name__ == "__main__":
    main()
