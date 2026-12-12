# Course: CSC382 Automation and Robotics
# Unit 4: Kinematics and Path Planning - Hill climbing techniques
# Solves inverse kinematics of a 3-link planar arm (redundant, no unique
# closed form) by hill climbing: try small +/- steps on each joint, keep
# any step that reduces the distance to the target, shrink the step when
# stuck. Seeded random restarts escape local minima.
# Run: python3 robot_hill_climbing_ik.py

import math
import random

LINKS = [0.8, 0.6, 0.4]


def fk(q):
    x = y = a = 0.0
    for L, t in zip(LINKS, q):
        a += t
        x += L * math.cos(a)
        y += L * math.sin(a)
    return x, y


def error(q, target):
    x, y = fk(q)
    return math.hypot(x - target[0], y - target[1])


def hill_climb(target, q, step=0.2, tol=1e-4, max_iter=5000):
    best = error(q, target)
    it = 0
    while best > tol and step > 1e-6 and it < max_iter:
        it += 1
        improved = False
        for j in range(len(q)):
            for d in (step, -step):
                cand = q[:]
                cand[j] += d
                e = error(cand, target)
                if e < best:
                    q, best, improved = cand, e, True
        if not improved:
            step /= 2          # refine the neighbourhood
    return q, best, it


if __name__ == "__main__":
    rng = random.Random(7)
    for target in [(1.2, 0.6), (0.3, 1.2), (-0.9, -0.4), (2.5, 0.0)]:
        best = None
        for _ in range(5):                       # random restarts
            q0 = [rng.uniform(-math.pi, math.pi) for _ in LINKS]
            res = hill_climb(target, q0)
            if best is None or res[1] < best[1]:
                best = res
        q, err, it = best
        x, y = fk(q)
        print(f"Target {target}: joints (deg) "
              f"{[round(math.degrees(t), 2) % 360 for t in q]}")
        print(f"   tool ({x:.4f}, {y:.4f}), error {err:.2e}, iterations {it}"
              + ("   <- unreachable, closest point" if err > 1e-3 else ""))
