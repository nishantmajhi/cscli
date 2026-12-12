# Course: CSC383 Neural Networks
# Unit 6: Kernel Regression and its relation to RBF networks
# Nadaraya-Watson estimator F(x) = sum K(x - x_i) d_i / sum K(x - x_i):
# a normalised RBF network with one Gaussian unit per sample and the
# targets as output weights. Shows the effect of the kernel width h.
# Run: python3 nn_kernel_regression.py

import random
from math import exp, sin


def nadaraya_watson(x, data, h):
    weights = [exp(-((x - xi) / h) ** 2 / 2) for xi, _ in data]
    total = sum(weights)
    return sum(w * d for w, (_, d) in zip(weights, data)) / total if total > 0 else 0.0


def main():
    rng = random.Random(2)
    data = [(x, sin(x) + 0.3 * rng.gauss(0, 1)) for x in (rng.uniform(0, 6.3) for _ in range(60))]
    test = [i * 0.1 for i in range(0, 63)]
    print("60 noisy samples of sin(x); Gaussian kernel of width h")
    print(f"{'h':>5} {'MSE vs sin(x)':>14}")
    for h in (0.05, 0.2, 0.4, 0.8, 2.0):
        mse = sum((nadaraya_watson(x, data, h) - sin(x)) ** 2 for x in test) / len(test)
        print(f"{h:5} {mse:14.4f}  " + ("(too narrow: follows the noise)" if h < 0.1 else
                                        "(too wide: over-smoothed)" if h > 1 else ""))

    print("\nEstimate with h = 0.4 ('*') against sin(x) ('.'):")
    for x in test[::4]:
        line = [" "] * 41
        line[int((sin(x) + 1.5) / 3 * 40)] = "."
        line[max(0, min(40, int((nadaraya_watson(x, data, 0.4) + 1.5) / 3 * 40)))] = "*"
        print(f"   x={x:4.1f} |{''.join(line)}|")
    print("\nNo training is needed: the 'weights' are the targets themselves;")
    print("the price is that every prediction uses all stored samples.")


if __name__ == "__main__":
    main()
