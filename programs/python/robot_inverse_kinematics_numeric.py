# Course: CSC382 Automation and Robotics
# Unit 4: Inverse kinematics - numerical solution with the Jacobian
# Newton-style iteration q <- q + J^+ (target - fk(q)) with a damped
# least-squares pseudo-inverse J^T (J J^T + lambda^2 I)^-1 for a 3-link
# planar arm (redundant: 3 joints, 2 task coordinates).
# Run: python3 robot_inverse_kinematics_numeric.py

import math

LINKS = [0.8, 0.6, 0.4]
LAMBDA = 0.05     # damping keeps steps finite near singularities


def fk(q):
    x = y = a = 0.0
    for L, t in zip(LINKS, q):
        a += t
        x += L * math.cos(a)
        y += L * math.sin(a)
    return x, y


def jacobian(q):
    """2 x n: column j = derivative of (x, y) w.r.t. q_j."""
    n = len(q)
    J = [[0.0] * n, [0.0] * n]
    cum = [sum(q[:i + 1]) for i in range(n)]
    for j in range(n):
        for i in range(j, n):
            J[0][j] -= LINKS[i] * math.sin(cum[i])
            J[1][j] += LINKS[i] * math.cos(cum[i])
    return J


def dls_step(J, e):
    # A = J J^T + lambda^2 I  (2x2), solve A w = e, then dq = J^T w
    n = len(J[0])
    a = sum(J[0][k] ** 2 for k in range(n)) + LAMBDA ** 2
    b = sum(J[0][k] * J[1][k] for k in range(n))
    d = sum(J[1][k] ** 2 for k in range(n)) + LAMBDA ** 2
    det = a * d - b * b
    w = ((d * e[0] - b * e[1]) / det, (-b * e[0] + a * e[1]) / det)
    return [J[0][k] * w[0] + J[1][k] * w[1] for k in range(n)]


def solve(target, q, tol=1e-6, max_iter=200):
    for it in range(1, max_iter + 1):
        x, y = fk(q)
        e = (target[0] - x, target[1] - y)
        if math.hypot(*e) < tol:
            return q, it, math.hypot(*e)
        dq = dls_step(jacobian(q), e)
        q = [qi + di for qi, di in zip(q, dq)]
    return q, max_iter, math.hypot(*e)


if __name__ == "__main__":
    q0 = [0.3, 0.3, 0.3]
    for target in [(1.2, 0.6), (0.0, 1.5), (-1.0, 0.5), (1.8, 0.0)]:
        q, it, err = solve(target, q0[:])
        x, y = fk(q)
        print(f"Target {target}: q = {[round(math.degrees(math.atan2(math.sin(t), math.cos(t))), 2) for t in q]} deg")
        print(f"   reached ({x:.6f}, {y:.6f}) in {it} iterations, error {err:.2e}")
