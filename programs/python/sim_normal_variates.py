# Course: CSC328 Simulation and Modeling
# Unit 5: Random Variate Generation - normal (Gaussian) variates
# Three methods: (1) Box-Muller (direct transformation), (2) Marsaglia's
# polar method (acceptance-rejection, no trig), (3) the central limit
# approach Z = sum of 12 uniforms - 6. X = mu + sigma * Z.
# Run: python3 sim_normal_variates.py

import random
from math import cos, log, pi, sin, sqrt


def box_muller(rng):
    r1, r2 = rng.random(), rng.random()
    radius = sqrt(-2 * log(1 - r1))              # 1 - r1 avoids log(0)
    return radius * cos(2 * pi * r2), radius * sin(2 * pi * r2)


def polar(rng):
    while True:
        v1, v2 = 2 * rng.random() - 1, 2 * rng.random() - 1
        w = v1 * v1 + v2 * v2
        if 0 < w < 1:                            # accept points inside the unit circle
            y = sqrt(-2 * log(w) / w)
            return v1 * y, v2 * y


def clt12(rng):
    return sum(rng.random() for _ in range(12)) - 6


def stats(xs):
    n = len(xs)
    m = sum(xs) / n
    sd = sqrt(sum((x - m) ** 2 for x in xs) / (n - 1))
    within1 = sum(abs(x - m) <= sd for x in xs) / n
    within2 = sum(abs(x - m) <= 2 * sd for x in xs) / n
    tail = sum(abs(x) > 3 for x in xs) / n
    return m, sd, within1, within2, tail


def main():
    rng = random.Random(6)
    n = 20000
    bm = []
    for _ in range(n // 2):
        bm.extend(box_muller(rng))
    pol = []
    for _ in range(n // 2):
        pol.extend(polar(rng))
    clt = [clt12(rng) for _ in range(n)]

    print(f"{'method':14} {'mean':>7} {'sd':>6} {'+-1sd':>6} {'+-2sd':>6} {'|Z|>3':>7}")
    print(f"{'theory':14} {0:7.3f} {1:6.3f} {0.6827:6.3f} {0.9545:6.3f} {0.0027:7.4f}")
    for name, xs in (("Box-Muller", bm), ("Polar", pol), ("Sum of 12 U", clt)):
        m, sd, w1, w2, tail = stats(xs)
        print(f"{name:14} {m:7.3f} {sd:6.3f} {w1:6.3f} {w2:6.3f} {tail:7.4f}")
    print("(sum of 12 uniforms can never exceed +-6, so its tails are too thin)")

    mu, sigma = 50, 10
    print(f"\nExam marks ~ N({mu}, {sigma}^2) via Box-Muller:")
    marks = [mu + sigma * z for z in bm[:5000]]
    for lo in range(20, 81, 5):
        c = sum(lo <= x < lo + 5 for x in marks)
        print(f"   {lo:3}-{lo + 4:<3} {'#' * (c // 15)}")


if __name__ == "__main__":
    main()
