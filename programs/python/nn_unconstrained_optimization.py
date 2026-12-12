# Course: CSC383 Neural Networks
# Unit 4: Unconstrained Optimization - a review
# Minimises a cost E(w) with (1) steepest descent w -= eta g, (2) Newton's
# method w -= H^-1 g, and (3) Gauss-Newton for a least-squares fit, where
# H is approximated by J'J. Compares iterations needed on each problem.
# Run: python3 nn_unconstrained_optimization.py

from math import exp


def quad(w):
    """Elongated quadratic bowl E = 0.5 (w1^2 + 10 w2^2) - w1 - w2."""
    return 0.5 * (w[0] ** 2 + 10 * w[1] ** 2) - w[0] - w[1]


def quad_grad(w):
    return [w[0] - 1, 10 * w[1] - 1]


QUAD_HESS = [[1.0, 0.0], [0.0, 10.0]]


def solve2(h, g):
    det = h[0][0] * h[1][1] - h[0][1] * h[1][0]
    return [(h[1][1] * g[0] - h[0][1] * g[1]) / det, (h[0][0] * g[1] - h[1][0] * g[0]) / det]


def steepest_descent(eta, steps=200, tol=1e-8):
    w = [0.0, 0.0]
    for n in range(1, steps + 1):
        g = quad_grad(w)
        w = [w[0] - eta * g[0], w[1] - eta * g[1]]
        if g[0] ** 2 + g[1] ** 2 < tol:
            return w, n
    return w, steps


def newton():
    w = [0.0, 0.0]
    step = solve2(QUAD_HESS, quad_grad(w))
    return [w[0] - step[0], w[1] - step[1]]


# Least-squares problem: fit y = a (1 - exp(-b t)) to data.
T = [0.5, 1, 2, 3, 4, 6, 8]
Y = [0.95, 1.70, 2.70, 3.25, 3.55, 3.85, 3.95]


def residuals(p):
    a, b = p
    return [y - a * (1 - exp(-b * t)) for t, y in zip(T, Y)]


def jacobian(p):
    a, b = p
    # derivative of the residual r = y - model with respect to a and b
    return [[-(1 - exp(-b * t)), -a * t * exp(-b * t)] for t in T]


def gauss_newton(p, iters=10):
    for i in range(1, iters + 1):
        r, j = residuals(p), jacobian(p)
        jtj = [[sum(row[m] * row[n] for row in j) for n in range(2)] for m in range(2)]
        jtr = [sum(row[m] * ri for row, ri in zip(j, r)) for m in range(2)]
        step = solve2(jtj, jtr)
        p = [p[0] - step[0], p[1] - step[1]]
        cost = 0.5 * sum(x * x for x in residuals(p))
        print(f"   iteration {i}: a = {p[0]:.5f}, b = {p[1]:.5f}, E = {cost:.6f}")
        if abs(step[0]) + abs(step[1]) < 1e-9:
            break
    return p


def main():
    print("E(w) = 0.5(w1^2 + 10 w2^2) - w1 - w2, minimum at (1, 0.1)")
    print("Steepest descent (stable only for eta < 2/lambda_max = 0.2):")
    for eta in (0.05, 0.1, 0.19, 0.21):
        w, n = steepest_descent(eta)
        print(f"   eta = {eta:<5} after {n:3} steps w = ({w[0]:.4g}, {w[1]:.4g}), E = {quad(w):.4g}")
    w = newton()
    print(f"Newton's method: one step lands on w = ({w[0]:.4f}, {w[1]:.4f})"
          " (the cost is exactly quadratic)")

    print("\nGauss-Newton fit of y = a(1 - exp(-b t)) starting at a = 3, b = 0.3:")
    gauss_newton([3.0, 0.3])


if __name__ == "__main__":
    main()
