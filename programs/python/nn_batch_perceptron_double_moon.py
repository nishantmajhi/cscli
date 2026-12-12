# Course: CSC383 Neural Networks
# Unit 2: The Batch Perceptron Algorithm (Haykin's double-moon experiment)
# Minimises the perceptron criterion J(w) = sum over misclassified x of
# (-w.x d) by gradient descent: w += eta * sum(d x) over the misclassified
# set. Tested on Haykin's double-moon data with separation d = 1
# (separable) and d = -4 (overlapping, so errors remain).
# Run: python3 nn_batch_perceptron_double_moon.py

import random
from math import cos, pi, sin


def double_moon(n, r=10, width=6, d=1, seed=0):
    """Upper moon (class +1) centred at (0, 0); lower moon (class -1) shifted
    right by r and down by d."""
    rng = random.Random(seed)
    data = []
    for i in range(n):
        radius = rng.uniform(r - width / 2, r + width / 2)
        theta = rng.uniform(0, pi)
        x, y = radius * cos(theta), radius * sin(theta)
        if i % 2 == 0:
            data.append(((x, y), 1))
        else:
            data.append(((x + r, -y - d), -1))
    return data


def classify(w, p):
    return 1 if w[0] + w[1] * p[0] + w[2] * p[1] >= 0 else -1


def batch_perceptron(data, eta=0.01, epochs=60):
    w = [0.0, 0.0, 0.0]
    history = []
    for epoch in range(epochs):
        wrong = [(p, d) for p, d in data if classify(w, p) != d]
        cost = sum(-(w[0] + w[1] * p[0] + w[2] * p[1]) * d for p, d in wrong)
        history.append((len(wrong), cost))
        if not wrong:
            break
        # gradient of J is -sum(d x): step against it
        w[0] += eta * sum(d for _, d in wrong)
        w[1] += eta * sum(d * p[0] for p, d in wrong)
        w[2] += eta * sum(d * p[1] for p, d in wrong)
    return w, history


def plot(data, w, cols=60, rows=18):
    xs = [p[0] for p, _ in data]
    ys = [p[1] for p, _ in data]
    x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    grid = [[" "] * cols for _ in range(rows)]
    for c in range(cols):                     # decision regions as a light background
        for r in range(rows):
            px = x0 + (x1 - x0) * c / (cols - 1)
            py = y1 - (y1 - y0) * r / (rows - 1)
            grid[r][c] = "." if classify(w, (px, py)) == 1 else " "
    for (px, py), d in data[:400]:
        c = int((px - x0) / (x1 - x0) * (cols - 1))
        r = int((y1 - py) / (y1 - y0) * (rows - 1))
        grid[r][c] = "A" if d == 1 else "B"
    for row in grid:
        print("   |" + "".join(row))


def main():
    for sep in (1, -4):
        train = double_moon(1000, d=sep, seed=1)
        test = double_moon(2000, d=sep, seed=2)
        w, hist = batch_perceptron(train)
        err = sum(classify(w, p) != d for p, d in test) / len(test)
        print(f"Double moon, r = 10, width = 6, d = {sep}")
        for epoch in (0, 1, 2, 5, 10, 20, len(hist) - 1):
            if epoch < len(hist):
                print(f"   epoch {epoch:3}: misclassified {hist[epoch][0]:4}, J(w) = {hist[epoch][1]:9.2f}")
        print(f"   w = ({w[0]:.3f}, {w[1]:.3f}, {w[2]:.3f}); test error = {err:.2%}")
        plot(train, w)
        print("   ('.' = region classified as A, upper moon)\n")


if __name__ == "__main__":
    main()
