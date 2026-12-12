# Course: CSC383 Neural Networks
# Unit 7: Self-Organizing Maps (Kohonen)
# Competition (best-matching unit), cooperation (Gaussian neighbourhood
# h = exp(-d^2 / 2 sigma^2)) and adaptation (w += eta h (x - w)), with eta
# and sigma shrinking over time. (1) A 1-D chain of 10 neurons learns a
# square, (2) a 6x6 map orders RGB colours into a topographic map.
# Run: python3 nn_self_organizing_map.py

import random
from math import exp


def train_som(grid, data, epochs, rng, eta0=0.5, sigma0=None):
    """grid: list of ((row, col), weight vector)."""
    sigma0 = sigma0 or max(max(p[0] for p, _ in grid), max(p[1] for p, _ in grid)) / 2 + 1
    n = epochs * len(data)
    t = 0
    for _ in range(epochs):
        rng.shuffle(data)
        for x in data:
            frac = t / n
            eta = eta0 * (0.01 / eta0) ** frac               # exponential decay
            sigma = sigma0 * (0.5 / sigma0) ** frac
            bmu = min(grid, key=lambda u: sum((a - b) ** 2 for a, b in zip(u[1], x)))[0]
            for pos, w in grid:
                d2 = (pos[0] - bmu[0]) ** 2 + (pos[1] - bmu[1]) ** 2
                h = exp(-d2 / (2 * sigma * sigma))
                for i in range(len(w)):
                    w[i] += eta * h * (x[i] - w[i])
            t += 1


def main():
    rng = random.Random(4)
    print("1. 1-D SOM: a chain of 10 neurons spreading over the unit square")
    chain = [((0, j), [rng.uniform(0.45, 0.55), rng.uniform(0.45, 0.55)]) for j in range(10)]
    data = [[rng.random(), rng.random()] for _ in range(200)]
    print("   initial weights:", " ".join(f"({w[0]:.2f},{w[1]:.2f})" for _, w in chain[:4]), "...")
    train_som(chain, data, 30, rng, sigma0=3)
    print("   trained weights (neighbours stay close: topological ordering):")
    for (_, j), w in chain:
        print(f"     neuron {j}: ({w[0]:.2f}, {w[1]:.2f})")

    print("\n2. 2-D SOM (6x6) ordering colours")
    colours = {"red": [1, 0, 0], "green": [0, 1, 0], "blue": [0, 0, 1], "yellow": [1, 1, 0],
               "cyan": [0, 1, 1], "magenta": [1, 0, 1], "white": [1, 1, 1], "black": [0, 0, 0]}
    samples = [list(c) for c in colours.values()] * 10
    grid = [((r, c), [rng.random() for _ in range(3)]) for r in range(6) for c in range(6)]
    train_som(grid, samples, 40, rng)
    names = {}
    for name, col in colours.items():
        bmu = min(grid, key=lambda u: sum((a - b) ** 2 for a, b in zip(u[1], col)))[0]
        names[bmu] = name[:3].upper()
    print("   best-matching unit of each colour (similar colours end up near each other):")
    for r in range(6):
        print("     " + " ".join(f"{names.get((r, c), ' . '):>3}" for c in range(6)))
    print("   each cell's weight as an RGB triple (row 0):")
    print("     " + " ".join("(" + ",".join(f"{v:.1f}" for v in grid[c][1]) + ")" for c in range(6)))


if __name__ == "__main__":
    main()
