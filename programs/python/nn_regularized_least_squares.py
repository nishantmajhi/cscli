# Course: CSC383 Neural Networks
# Unit 3: Model Building through Regression - linear regression, least
# squares and MAP estimation. Fits y = w0 + w1 x + ... + w9 x^9 to 10 noisy
# samples. Ordinary least squares (maximum likelihood) overfits; regularised
# least squares w = (X'X + lambda I)^-1 X'y equals the MAP estimate with a
# Gaussian prior on w, and generalises better (finite sample-size effect).
# Run: python3 nn_regularized_least_squares.py

import random
from math import pi, sin


def solve(a, b):
    """Gaussian elimination with partial pivoting for a x = b."""
    n = len(a)
    m = [row[:] + [bi] for row, bi in zip(a, b)]
    for c in range(n):
        p = max(range(c, n), key=lambda r: abs(m[r][c]))
        m[c], m[p] = m[p], m[c]
        for r in range(c + 1, n):
            f = m[r][c] / m[c][c]
            m[r] = [x - f * y for x, y in zip(m[r], m[c])]
    x = [0.0] * n
    for r in range(n - 1, -1, -1):
        x[r] = (m[r][n] - sum(m[r][k] * x[k] for k in range(r + 1, n))) / m[r][r]
    return x


def features(x, degree=9):
    return [x ** k for k in range(degree + 1)]


def fit(xs, ys, lam):
    X = [features(x) for x in xs]
    n = len(X[0])
    xtx = [[sum(row[i] * row[j] for row in X) + (lam if i == j and i > 0 else 0.0)
            for j in range(n)] for i in range(n)]          # do not penalise the bias
    xty = [sum(row[i] * y for row, y in zip(X, ys)) for i in range(n)]
    return solve(xtx, xty)


def predict(w, x):
    return sum(wi * fi for wi, fi in zip(w, features(x)))


def mse(w, xs, ys):
    return sum((predict(w, x) - y) ** 2 for x, y in zip(xs, ys)) / len(xs)


def main():
    rng = random.Random(3)
    truth = lambda x: sin(pi * x)
    train_x = [i / 9 * 2 - 1 for i in range(10)]           # 10 points in [-1, 1]
    train_y = [truth(x) + rng.gauss(0, 0.2) for x in train_x]
    test_x = [rng.uniform(-1, 1) for _ in range(500)]
    test_y = [truth(x) + rng.gauss(0, 0.2) for x in test_x]

    print("Degree-9 polynomial fitted to 10 noisy samples of sin(pi x)")
    print(f"{'lambda':>8} {'train MSE':>10} {'test MSE':>9} {'|w|^2':>12}")
    for lam in (0.0, 0.001, 0.01, 0.1, 1.0, 10.0):
        w = fit(train_x, train_y, lam)
        print(f"{lam:8} {mse(w, train_x, train_y):10.4f} {mse(w, test_x, test_y):9.4f} "
              f"{sum(x * x for x in w):12.2f}")
    print("\nlambda = 0 is ordinary least squares (maximum likelihood): smallest")
    print("training error but large weights and worse test error. A moderate")
    print("lambda (MAP with prior variance sigma^2/lambda) trades bias for variance;")
    print("too large a lambda underfits.")


if __name__ == "__main__":
    main()
