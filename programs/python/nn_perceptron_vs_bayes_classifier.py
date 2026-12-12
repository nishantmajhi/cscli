# Course: CSC383 Neural Networks
# Unit 2: Relation between the Perceptron and the Bayes classifier for a
# Gaussian environment. Two classes with means mu1, mu2 and the same
# covariance C: the Bayes (minimum error) classifier is linear,
# w = C^-1 (mu1 - mu2), b = -(mu1' C^-1 mu1 - mu2' C^-1 mu2)/2. Compares it
# with a perceptron trained on samples from the same distributions.
# Run: python3 nn_perceptron_vs_bayes_classifier.py

import random
from math import sqrt

MU1, MU2 = (2.0, 2.0), (-1.0, 0.0)
C = [[2.0, 0.6], [0.6, 1.0]]              # shared covariance matrix


def inv2(m):
    det = m[0][0] * m[1][1] - m[0][1] * m[1][0]
    return [[m[1][1] / det, -m[0][1] / det], [-m[1][0] / det, m[0][0] / det]]


def mat_vec(m, v):
    return [m[0][0] * v[0] + m[0][1] * v[1], m[1][0] * v[0] + m[1][1] * v[1]]


def sample(rng, mu, n):
    """Correlated Gaussian samples via the Cholesky factor L of C (C = L L')."""
    l11 = sqrt(C[0][0])
    l21 = C[1][0] / l11
    l22 = sqrt(C[1][1] - l21 * l21)
    out = []
    for _ in range(n):
        z1, z2 = rng.gauss(0, 1), rng.gauss(0, 1)
        out.append((mu[0] + l11 * z1, mu[1] + l21 * z1 + l22 * z2))
    return out


def bayes_weights():
    ci = inv2(C)
    diff = [MU1[0] - MU2[0], MU1[1] - MU2[1]]
    w = mat_vec(ci, diff)
    q1 = sum(a * b for a, b in zip(MU1, mat_vec(ci, MU1)))
    q2 = sum(a * b for a, b in zip(MU2, mat_vec(ci, MU2)))
    return [-(q1 - q2) / 2, w[0], w[1]]       # equal priors: threshold log(1) = 0


def perceptron(data, epochs=50, eta=0.1, rng=None):
    w = [0.0, 0.0, 0.0]
    for _ in range(epochs):
        rng.shuffle(data)
        for (x1, x2), d in data:
            y = 1 if w[0] + w[1] * x1 + w[2] * x2 >= 0 else -1
            if y != d:
                w = [w[0] + eta * d, w[1] + eta * d * x1, w[2] + eta * d * x2]
    return w


def error_rate(w, data):
    return sum((1 if w[0] + w[1] * a + w[2] * b >= 0 else -1) != d for (a, b), d in data) / len(data)


def main():
    rng = random.Random(4)
    train = [(p, 1) for p in sample(rng, MU1, 200)] + [(p, -1) for p in sample(rng, MU2, 200)]
    test = [(p, 1) for p in sample(rng, MU1, 5000)] + [(p, -1) for p in sample(rng, MU2, 5000)]

    wb = bayes_weights()
    wp = perceptron(list(train), rng=rng)
    def norm(w):
        length = sqrt(w[1] ** 2 + w[2] ** 2)
        return [x / length for x in w]

    print("Class 1 mean", MU1, " class 2 mean", MU2, " common covariance", C)
    print("Decision boundary b + w1 x1 + w2 x2 = 0 (normalised so |w| = 1):")
    print("   Bayes      :", [round(x, 3) for x in norm(wb)])
    print("   Perceptron :", [round(x, 3) for x in norm(wp)])
    print(f"\nTest error  Bayes {error_rate(wb, test):.3%}   perceptron {error_rate(wp, test):.3%}")
    print("\nThe Bayes classifier is optimal here; the perceptron also finds a linear")
    print("boundary, but since the classes overlap its weights never settle exactly:")
    print("the convergence theorem needs linearly separable classes.")


if __name__ == "__main__":
    main()
