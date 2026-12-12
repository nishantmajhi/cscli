# Course: CSC383 Neural Networks
# Unit 1: Learning Processes - Hebbian learning
# Hebb's postulate: strengthen a weight when input and output are active
# together, w_i += eta * x_i * y. Trains a bipolar AND neuron with the
# Hebb rule (supervised form), then shows unsupervised Hebbian learning
# growing without bound and Oja's rule fixing it (finds the principal axis).
# Run: python3 nn_hebbian_learning.py

import random
from math import sqrt

AND_BIPOLAR = [([1, 1], 1), ([1, -1], -1), ([-1, 1], -1), ([-1, -1], -1)]


def sign(v):
    return 1 if v >= 0 else -1


def main():
    print("Hebb net for bipolar AND (inputs and targets in {-1, +1}):")
    w, b = [0, 0], 0
    print(f"  {'x1':>3} {'x2':>3} {'t':>3}  {'dw1':>4} {'dw2':>4} {'db':>4}   w1  w2   b")
    for x, t in AND_BIPOLAR:
        dw = [xi * t for xi in x]               # delta w = x * y (y clamped to target)
        w = [wi + d for wi, d in zip(w, dw)]
        b += t
        print(f"  {x[0]:3} {x[1]:3} {t:3}  {dw[0]:4} {dw[1]:4} {t:4}  {w[0]:3} {w[1]:3} {b:3}")
    print("  check:", [(x, sign(w[0] * x[0] + w[1] * x[1] + b)) for x, _ in AND_BIPOLAR])

    # Unsupervised: correlated 2-D data along the direction (1, 0.5).
    rng = random.Random(1)
    data = []
    for _ in range(500):
        s = rng.gauss(0, 1)
        data.append((s + 0.2 * rng.gauss(0, 1), 0.5 * s + 0.2 * rng.gauss(0, 1)))

    print("\nPlain Hebb rule w += eta*y*x on unlabelled data (y = w.x):")
    w = [0.1, 0.1]
    for epoch in range(1, 4):
        for x in data:
            y = w[0] * x[0] + w[1] * x[1]
            w = [wi + 0.01 * y * xi for wi, xi in zip(w, x)]
        print(f"  epoch {epoch}: |w| = {sqrt(w[0] ** 2 + w[1] ** 2):.3e}  (grows without bound)")

    print("\nOja's rule w += eta*y*(x - y*w) keeps |w| near 1:")
    w = [0.1, 0.1]
    for epoch in range(1, 6):
        for x in data:
            y = w[0] * x[0] + w[1] * x[1]
            w = [wi + 0.01 * y * (xi - y * wi) for wi, xi in zip(w, x)]
        n = sqrt(w[0] ** 2 + w[1] ** 2)
        print(f"  epoch {epoch}: w = ({w[0]:.3f}, {w[1]:.3f}), |w| = {n:.3f}")
    d = sqrt(1 + 0.25)
    print(f"  principal direction of the data is about ({1 / d:.3f}, {0.5 / d:.3f})")


if __name__ == "__main__":
    main()
