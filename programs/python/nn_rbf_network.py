# Course: CSC383 Neural Networks
# Unit 6: Radial-Basis Function networks
# (1) Cover's theorem: Gaussian hidden units centred at (0,0) and (1,1)
#     make XOR linearly separable. (2) The interpolation problem: exact
#     interpolation with one centre per data point (solve Phi w = d).
# (3) Hybrid learning: k-means places the centres, then recursive least
#     squares (RLS) estimates the output weights, for noisy sin(x) data.
# Run: python3 nn_rbf_network.py

import random
from math import exp, sin


def gauss(x, c, sigma):
    return exp(-sum((a - b) ** 2 for a, b in zip(x, c)) / (2 * sigma * sigma))


def solve(a, b):
    n = len(a)
    m = [row[:] + [v] for row, v in zip(a, b)]
    for c in range(n):
        p = max(range(c, n), key=lambda r: abs(m[r][c]))
        m[c], m[p] = m[p], m[c]
        for r in range(n):
            if r != c:
                f = m[r][c] / m[c][c]
                m[r] = [x - f * y for x, y in zip(m[r], m[c])]
    return [m[i][n] / m[i][i] for i in range(n)]


def cover_xor():
    print("1. Cover's theorem: XOR mapped by two Gaussian units (sigma^2 = 0.5)")
    t1, t2 = (0, 0), (1, 1)
    for x, d in [((0, 0), 0), ((0, 1), 1), ((1, 0), 1), ((1, 1), 0)]:
        h1, h2 = gauss(x, t1, 0.5 ** 0.5), gauss(x, t2, 0.5 ** 0.5)
        print(f"   x = {x} -> (phi1, phi2) = ({h1:.4f}, {h2:.4f})  class {d}")
    print("   class 1 points both map to (0.3679, 0.3679); the line phi1 + phi2 = 1.1")
    print("   now separates the classes: the hidden space is linearly separable.")


def interpolation():
    print("\n2. Exact interpolation: one Gaussian per sample, Phi w = d")
    xs = [0.0, 1.0, 2.0, 3.0, 4.0]
    ds = [0.0, 0.8, 0.9, 0.1, -0.7]
    phi = [[gauss([xi], [xj], 0.8) for xj in xs] for xi in xs]
    w = solve(phi, ds)
    print("   weights:", ", ".join(f"{v:+.3f}" for v in w))
    for x in [0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4]:
        y = sum(wj * gauss([x], [xj], 0.8) for wj, xj in zip(w, xs))
        mark = "  <- sample" if x in xs else ""
        print(f"   F({x:3}) = {y:+.4f}{mark}")


def kmeans_1d(xs, k, rng, iters=20):
    c = sorted(rng.sample(xs, k))
    for _ in range(iters):
        groups = [[] for _ in range(k)]
        for x in xs:
            groups[min(range(k), key=lambda j: abs(x - c[j]))].append(x)
        c = [sum(g) / len(g) if g else c[j] for j, g in enumerate(groups)]
    return sorted(c)


def hybrid():
    print("\n3. Hybrid learning: k-means centres + RLS output weights")
    rng = random.Random(5)
    data = [(x, sin(x) + rng.gauss(0, 0.1)) for x in (rng.uniform(0, 6.3) for _ in range(150))]
    k, sigma = 8, 0.6
    centres = kmeans_1d([x for x, _ in data], k, rng)
    print("   centres:", ", ".join(f"{c:.2f}" for c in centres))
    n = k + 1                                     # plus a bias unit
    w = [0.0] * n
    P = [[1000.0 * (i == j) for j in range(n)] for i in range(n)]   # inverse correlation
    for step, (x, d) in enumerate(data, 1):
        u = [gauss([x], [c], sigma) for c in centres] + [1.0]
        pu = [sum(P[i][j] * u[j] for j in range(n)) for i in range(n)]
        denom = 1 + sum(u[i] * pu[i] for i in range(n))
        gain = [v / denom for v in pu]            # Kalman-like gain vector
        e = d - sum(wi * ui for wi, ui in zip(w, u))
        w = [wi + g * e for wi, g in zip(w, gain)]
        P = [[P[i][j] - gain[i] * pu[j] for j in range(n)] for i in range(n)]
        if step in (10, 50, 150):
            mse = sum((dd - sum(wi * ui for wi, ui in zip(
                w, [gauss([xx], [c], sigma) for c in centres] + [1.0]))) ** 2
                for xx, dd in data) / len(data)
            print(f"   after {step:3} samples: training MSE {mse:.4f}")
    print("   x     sin(x)   RBF output")
    for x in [0.5, 1.5, 2.5, 3.5, 4.5, 5.5]:
        y = sum(wi * ui for wi, ui in zip(w, [gauss([x], [c], sigma) for c in centres] + [1.0]))
        print(f"   {x:3}  {sin(x):+.4f}   {y:+.4f}")


def main():
    cover_xor()
    interpolation()
    hybrid()


if __name__ == "__main__":
    main()
