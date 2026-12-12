# Course: CSC482 Geographical Information System
# Unit 5: Geo-statistics - semivariogram and ordinary kriging
# Computes the empirical semivariogram of soil pH samples, fits a
# spherical model (nugget, sill, range) by a small grid search, then
# predicts values with ordinary kriging (solving the kriging system with
# a Lagrange multiplier) and reports the kriging variance at each target.
# Run: python3 gis_kriging_variogram.py

import math
import random


def samples(seed=12, n=40):
    rng = random.Random(seed)
    pts = []
    for _ in range(n):
        x, y = rng.uniform(0, 100), rng.uniform(0, 100)
        z = 6.5 + 0.8 * math.sin(x / 18) + 0.6 * math.cos(y / 22) + rng.gauss(0, 0.08)
        pts.append((x, y, z))
    return pts


def empirical(pts, lag=10, nlags=8):
    bins = [[0.0, 0] for _ in range(nlags)]
    for i in range(len(pts)):
        for j in range(i + 1, len(pts)):
            d = math.dist(pts[i][:2], pts[j][:2])
            k = int(d // lag)
            if k < nlags:
                bins[k][0] += 0.5 * (pts[i][2] - pts[j][2]) ** 2
                bins[k][1] += 1
    return [((k + 0.5) * lag, s / n, n) for k, (s, n) in enumerate(bins) if n]


def spherical(h, nugget, sill, rng):
    if h == 0:
        return 0.0
    if h >= rng:
        return sill
    return nugget + (sill - nugget) * (1.5 * h / rng - 0.5 * (h / rng) ** 3)


def fit(emp):
    best = None
    for nug in [i * 0.01 for i in range(0, 11)]:
        for sill in [0.2 + i * 0.05 for i in range(30)]:
            for r in range(10, 201, 5):
                err = sum(n * (g - spherical(h, nug, sill, r)) ** 2 for h, g, n in emp)
                if best is None or err < best[0]:
                    best = (err, nug, sill, r)
    return best[1:]


def solve(A, b):
    n = len(b)
    M = [row[:] + [v] for row, v in zip(A, b)]
    for i in range(n):
        p = max(range(i, n), key=lambda r: abs(M[r][i]))
        M[i], M[p] = M[p], M[i]
        for r in range(n):
            if r != i:
                f = M[r][i] / M[i][i]
                M[r] = [a - f * c for a, c in zip(M[r], M[i])]
    return [M[i][n] / M[i][i] for i in range(n)]


def krige(pts, x, y, model):
    n = len(pts)
    A = [[model(math.dist(pts[i][:2], pts[j][:2])) for j in range(n)] + [1.0] for i in range(n)]
    A.append([1.0] * n + [0.0])                      # weights sum to 1 (unbiased)
    b = [model(math.dist(p[:2], (x, y))) for p in pts] + [1.0]
    w = solve(A, b)
    est = sum(wi * p[2] for wi, p in zip(w, pts))
    var = sum(wi * bi for wi, bi in zip(w, b))       # sum w_i gamma_i0 + mu
    return est, var, w[:n]


if __name__ == "__main__":
    pts = samples()
    emp = empirical(pts)
    print("empirical semivariogram:")
    for h, g, n in emp:
        print(f"  lag {h:5.1f}  gamma {g:.4f}  pairs {n:3d} |{'#' * round(g * 80)}")
    nug, sill, rng = fit(emp)
    print(f"\nfitted spherical model: nugget {nug:.2f}, sill {sill:.2f}, range {rng} m")
    model = lambda h: spherical(h, nug, sill, rng)
    print("\nordinary kriging predictions:")
    for x, y in ((50, 50), (10, 90), (99, 1), pts[0][:2]):
        est, var, w = krige(pts, x, y, model)
        truth = 6.5 + 0.8 * math.sin(x / 18) + 0.6 * math.cos(y / 22)
        print(f"  ({x:5.1f}, {y:5.1f}): pH {est:.3f} (trend {truth:.3f}), kriging sd {math.sqrt(max(var, 0)):.3f},"
              f" weights sum {sum(w):.3f}")
    print("At a sample location kriging returns the sample value with zero variance (exact interpolator).")
