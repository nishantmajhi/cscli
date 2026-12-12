# Course: CSC383 Neural Networks
# Unit 5: Batch learning vs on-line learning, and gradient descent variants
# Trains a logistic neuron on the same data with full-batch gradient
# descent, on-line (stochastic) updates, mini-batches, momentum and an
# annealed learning rate, and prints the cost after each epoch.
# Run: python3 nn_gradient_descent_variants.py

import random
from math import exp, log


def make_data(rng, n=200):
    data = []
    for _ in range(n):
        x1, x2 = rng.uniform(-3, 3), rng.uniform(-3, 3)
        p = 1 / (1 + exp(-(1.5 * x1 - 2.0 * x2 + 0.5)))      # true model
        data.append(((1.0, x1, x2), 1 if rng.random() < p else 0))
    return data


def sigmoid(v):
    return 1 / (1 + exp(-v))


def cost(w, data):
    """Cross-entropy averaged over the data set."""
    total = 0.0
    for x, d in data:
        y = min(max(sigmoid(sum(a * b for a, b in zip(w, x))), 1e-12), 1 - 1e-12)
        total -= d * log(y) + (1 - d) * log(1 - y)
    return total / len(data)


def gradient(w, batch):
    g = [0.0, 0.0, 0.0]
    for x, d in batch:
        e = sigmoid(sum(a * b for a, b in zip(w, x))) - d
        g = [gi + e * xi for gi, xi in zip(g, x)]
    return [gi / len(batch) for gi in g]


def train(data, batch_size, eta, epochs, momentum=0.0, anneal=False, seed=0):
    rng = random.Random(seed)
    w, v, history = [0.0, 0.0, 0.0], [0.0, 0.0, 0.0], []
    order = list(data)
    for epoch in range(epochs):
        rng.shuffle(order)
        rate = eta / (1 + epoch / 5) if anneal else eta
        for i in range(0, len(order), batch_size):
            g = gradient(w, order[i:i + batch_size])
            v = [momentum * vi - rate * gi for vi, gi in zip(v, g)]   # velocity
            w = [wi + vi for wi, vi in zip(w, v)]
        history.append(cost(w, data))
    return w, history


def main():
    data = make_data(random.Random(5))
    runs = {
        "batch GD (eta 0.5)": dict(batch_size=len(data), eta=0.5),
        "batch + momentum 0.7": dict(batch_size=len(data), eta=0.5, momentum=0.7),
        "on-line SGD (eta 0.05)": dict(batch_size=1, eta=0.05),
        "SGD annealed": dict(batch_size=1, eta=0.05, anneal=True),
        "mini-batch 20": dict(batch_size=20, eta=0.2),
    }
    results = {name: train(data, epochs=30, **kw) for name, kw in runs.items()}
    names = list(results)
    print("Cross-entropy cost after each epoch (true weights 0.5, 1.5, -2.0)")
    print(f"{'epoch':>5} " + " ".join(f"{n[:14]:>14}" for n in names))
    for e in (0, 1, 2, 4, 9, 14, 19, 29):
        print(f"{e + 1:5} " + " ".join(f"{results[n][1][e]:14.4f}" for n in names))
    print("\nFinal weights:")
    for n in names:
        print(f"   {n:24} " + ", ".join(f"{x:+.3f}" for x in results[n][0]))
    print("\nOne epoch of batch GD is one update; on-line learning makes 200 noisy")
    print("updates per epoch, so it gets close sooner but jitters; momentum speeds")
    print("up batch descent; annealing and mini-batches reduce the jitter.")


if __name__ == "__main__":
    main()
