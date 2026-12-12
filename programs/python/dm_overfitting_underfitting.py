# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Overfitting and underfitting
# Fits polynomials of degree 0..9 to noisy samples of a smooth curve by
# least squares (normal equations, Gaussian elimination) and compares
# training and test error: low degree underfits, high degree overfits.
# Run: python3 dm_overfitting_underfitting.py

import math
import random

rng = random.Random(6)
f = lambda x: math.sin(2 * math.pi * x)
TRAIN = [(x, f(x) + rng.gauss(0, 0.2)) for x in [i / 9 for i in range(10)]]
TEST = [(x, f(x) + rng.gauss(0, 0.2)) for x in [rng.random() for _ in range(50)]]


def solve(A, b):
    n = len(A)
    M = [A[i][:] + [b[i]] for i in range(n)]
    for c in range(n):
        p = max(range(c, n), key=lambda r: abs(M[r][c]))
        M[c], M[p] = M[p], M[c]
        for r in range(c + 1, n):
            k = M[r][c] / M[c][c]
            for j in range(c, n + 1):
                M[r][j] -= k * M[c][j]
    x = [0.0] * n
    for i in range(n - 1, -1, -1):
        x[i] = (M[i][n] - sum(M[i][j] * x[j] for j in range(i + 1, n))) / M[i][i]
    return x


def fit(data, deg):
    X = [[x ** p for p in range(deg + 1)] for x, _ in data]
    XtX = [[sum(r[i] * r[j] for r in X) for j in range(deg + 1)] for i in range(deg + 1)]
    Xty = [sum(r[i] * y for r, (_, y) in zip(X, data)) for i in range(deg + 1)]
    return solve(XtX, Xty)


def rmse(coef, data):
    return math.sqrt(sum((sum(c * x ** p for p, c in enumerate(coef)) - y) ** 2
                         for x, y in data) / len(data))


if __name__ == "__main__":
    print(f"{'degree':>6}{'train RMSE':>12}{'test RMSE':>11}  diagnosis")
    results = []
    for deg in range(10):
        c = fit(TRAIN, deg)
        results.append((deg, rmse(c, TRAIN), rmse(c, TEST)))
    best = min(results, key=lambda r: r[2])
    for deg, tr, te in results:
        diag = ("best" if deg == best[0] else "underfit" if deg < best[0]
                else "overfit" if te > 1.2 * best[2] else "ok")
        print(f"{deg:6}{tr:12.4f}{te:11.4f}  {diag:9} " + "#" * min(50, int(te * 40)))
    print("Training error keeps falling with degree; test error falls then rises.")
