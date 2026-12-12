# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Support vector machine (linear, soft margin)
# Trains w.x + b with the hinge loss and L2 regularisation by sub-gradient
# descent (Pegasos-style), then reports the margin width 2/||w||, the
# support vectors (points with y(w.x+b) <= 1) and test predictions.
# Run: python3 dm_svm_linear.py

import math
import random

rng = random.Random(2)
POS = [(rng.gauss(3, 0.7), rng.gauss(3, 0.7)) for _ in range(20)]
NEG = [(rng.gauss(0.5, 0.7), rng.gauss(0.8, 0.7)) for _ in range(20)]
DATA = [(x, 1) for x in POS] + [(x, -1) for x in NEG]
LAMBDA, EPOCHS = 0.01, 300


def train(data):
    w, b, t = [0.0, 0.0], 0.0, 0
    for _ in range(EPOCHS):
        rng.shuffle(data)
        for x, y in data:
            t += 1
            eta = 1 / (LAMBDA * t)
            margin = y * (w[0] * x[0] + w[1] * x[1] + b)
            w = [(1 - eta * LAMBDA) * wi for wi in w]          # shrink (regulariser)
            if margin < 1:                                     # hinge loss active
                w = [wi + eta * y * xi for wi, xi in zip(w, x)]
                b += eta * y * 0.1                             # smaller step for bias
    return w, b


if __name__ == "__main__":
    w, b = train(DATA[:])
    norm = math.hypot(*w)
    f = lambda x: w[0] * x[0] + w[1] * x[1] + b
    print(f"Hyperplane: {w[0]:.3f} x1 + {w[1]:.3f} x2 + {b:.3f} = 0")
    print(f"Margin width 2/||w|| = {2 / norm:.3f}")
    acc = sum((f(x) > 0) == (y > 0) for x, y in DATA) / len(DATA)
    print(f"Training accuracy: {acc:.1%}")
    sv = [(x, y) for x, y in DATA if y * f(x) <= 1.0001]
    print(f"Support vectors / margin violators ({len(sv)}):")
    for x, y in sorted(sv, key=lambda p: p[1] * f(p[0])):
        print(f"   ({x[0]:5.2f}, {x[1]:5.2f}) class {y:+d}  y*f(x) = {y * f(x):6.3f}")
    for x in ((3.5, 2.5), (0.0, 1.0), (1.8, 1.9)):
        print(f"Classify {x}: f = {f(x):6.3f} -> class {'+1' if f(x) > 0 else '-1'}")
