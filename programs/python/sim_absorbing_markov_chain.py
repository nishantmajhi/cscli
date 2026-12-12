# Course: CSC328 Simulation and Modeling
# Unit 4: Markov Chains - applications: absorbing chains (gambler's ruin)
# A gambler with Rs 1-4 bets Rs 1 per game (win prob p) until reaching
# Rs 5 or going broke. With P = [[Q, R], [0, I]], the fundamental matrix
# N = (I - Q)^-1 gives expected games, and B = N R the ruin probabilities.
# Run: python3 sim_absorbing_markov_chain.py

import random

TARGET, P_WIN = 5, 0.45


def inverse(m):
    """Gauss-Jordan inverse of a small square matrix."""
    n = len(m)
    a = [row[:] + [float(i == j) for j in range(n)] for i, row in enumerate(m)]
    for c in range(n):
        piv = max(range(c, n), key=lambda r: abs(a[r][c]))
        a[c], a[piv] = a[piv], a[c]
        d = a[c][c]
        a[c] = [x / d for x in a[c]]
        for r in range(n):
            if r != c:
                f = a[r][c]
                a[r] = [x - f * y for x, y in zip(a[r], a[c])]
    return [row[n:] for row in a]


def main():
    transient = list(range(1, TARGET))           # money 1..4
    q = [[0.0] * len(transient) for _ in transient]
    r = [[0.0, 0.0] for _ in transient]          # columns: broke (0), target (5)
    for i, s in enumerate(transient):
        for nxt, p in ((s + 1, P_WIN), (s - 1, 1 - P_WIN)):
            if nxt == 0:
                r[i][0] += p
            elif nxt == TARGET:
                r[i][1] += p
            else:
                q[i][transient.index(nxt)] += p
    n = inverse([[float(i == j) - q[i][j] for j in range(len(q))] for i in range(len(q))])
    b = [[sum(n[i][k] * r[k][j] for k in range(len(r))) for j in range(2)] for i in range(len(n))]
    steps = [sum(row) for row in n]

    print(f"Gambler's ruin: bet Rs 1 per game, P(win) = {P_WIN}, stop at Rs 0 or Rs {TARGET}")
    print("Fundamental matrix N = (I - Q)^-1 (expected visits to each state):")
    for s, row in zip(transient, n):
        print(f"   from Rs {s}: " + " ".join(f"{x:6.3f}" for x in row))

    rng = random.Random(3)
    print(f"\n{'start':>5} {'P(ruin)':>8} {'sim':>6} {'E[games]':>9} {'sim':>6}")
    for i, s in enumerate(transient):
        ruined = games = 0
        for _ in range(20000):
            money = s
            while 0 < money < TARGET:
                money += 1 if rng.random() < P_WIN else -1
                games += 1
            ruined += money == 0
        print(f"{s:5} {b[i][0]:8.4f} {ruined / 20000:6.3f} {steps[i]:9.3f} {games / 20000:6.2f}")


if __name__ == "__main__":
    main()
