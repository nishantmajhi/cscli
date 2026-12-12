# Course: CSC328 Simulation and Modeling
# Unit 2: Probability and Monte Carlo Simulation - estimating pi
# Throws random points into the unit square; the fraction inside the
# quarter circle x^2 + y^2 <= 1 tends to pi/4. Also Buffon's needle.
# The error shrinks like 1/sqrt(N).
# Run: python3 sim_monte_carlo_pi.py

import random
from math import pi, sin, sqrt


def estimate_pi(rng, n):
    inside = sum(1 for _ in range(n) if rng.random() ** 2 + rng.random() ** 2 <= 1)
    return 4 * inside / n


def buffon(rng, n, needle=1.0, gap=2.0):
    """Needle of length L dropped on lines a distance d apart: P(cross) = 2L/(pi d)."""
    hits = 0
    for _ in range(n):
        centre = rng.uniform(0, gap / 2)          # distance from centre to nearest line
        angle = rng.uniform(0, pi / 2)
        if centre <= needle / 2 * sin(angle):
            hits += 1
    return 2 * needle * n / (gap * hits)


def main():
    rng = random.Random(2024)
    print(f"{'N':>9} {'estimate':>10} {'error':>9} {'1/sqrt(N)':>10}")
    for n in (100, 1000, 10000, 100000, 1000000):
        est = estimate_pi(rng, n)
        print(f"{n:9} {est:10.5f} {abs(est - pi):9.5f} {1 / sqrt(n):10.5f}")

    print("\nA small picture (o inside, . outside), 400 points on a 40 x 20 character grid:")
    grid = [[" "] * 40 for _ in range(20)]
    for _ in range(400):
        x, y = rng.random(), rng.random()
        grid[int(y * 20)][int(x * 40)] = "o" if x * x + y * y <= 1 else "."
    for row in reversed(grid):
        print("   |" + "".join(row))

    print(f"\nBuffon's needle (L = 1, d = 2), 100000 drops: pi ~ {buffon(rng, 100000):.4f}")


if __name__ == "__main__":
    main()
