# Course: CSC385 Cognitive Science
# Unit 8: Multilayer networks and information processing in neural networks
# Trains a 2-2-1 sigmoid network with backpropagation on XOR and then
# "opens the box": prints the hidden-unit activations for each input,
# showing that the hidden layer re-represents the problem (one unit acts
# like OR, the other like AND/NAND) so that it becomes linearly separable.
# Run: python3 cog_multilayer_hidden_representations.py

import math
import random

DATA = [((0, 0), 0), ((0, 1), 1), ((1, 0), 1), ((1, 1), 0)]


def sig(x):
    return 1 / (1 + math.exp(-x))


def forward(W1, b1, W2, b2, x):
    h = [sig(sum(w * xi for w, xi in zip(W1[j], x)) + b1[j]) for j in range(2)]
    return h, sig(sum(w * hj for w, hj in zip(W2, h)) + b2)


def train(seed=2, lr=0.8, epochs=8000):
    rng = random.Random(seed)
    W1 = [[rng.uniform(-1, 1) for _ in range(2)] for _ in range(2)]
    b1 = [rng.uniform(-1, 1) for _ in range(2)]
    W2 = [rng.uniform(-1, 1) for _ in range(2)]
    b2 = rng.uniform(-1, 1)
    for epoch in range(epochs + 1):
        sse = 0.0
        for x, t in DATA:
            h, y = forward(W1, b1, W2, b2, x)
            sse += (t - y) ** 2
            d_out = (t - y) * y * (1 - y)                         # output delta
            d_hid = [d_out * W2[j] * h[j] * (1 - h[j]) for j in range(2)]
            W2 = [W2[j] + lr * d_out * h[j] for j in range(2)]
            b2 += lr * d_out
            for j in range(2):
                W1[j] = [W1[j][i] + lr * d_hid[j] * x[i] for i in range(2)]
                b1[j] += lr * d_hid[j]
        if epoch % 2000 == 0:
            print(f"epoch {epoch:5d}  sum squared error {sse:.4f}")
    return W1, b1, W2, b2


if __name__ == "__main__":
    W1, b1, W2, b2 = train()
    print("\ninput  hidden1 hidden2  output  target")
    for x, t in DATA:
        h, y = forward(W1, b1, W2, b2, x)
        print(f"{x}   {h[0]:.3f}   {h[1]:.3f}   {y:.3f}     {t}")
    for j in range(2):
        pattern = [round(forward(W1, b1, W2, b2, x)[0][j]) for x, _ in DATA]
        kind = {(0, 1, 1, 1): "OR", (0, 0, 0, 1): "AND", (1, 1, 1, 0): "NAND",
                (1, 0, 0, 0): "NOR"}.get(tuple(pattern), str(pattern))
        print(f"hidden unit {j + 1} behaves like {kind}")
    print("\nIn hidden space (0,1) and (1,0) map to the same point, so a single")
    print("output unit can now separate the classes: the network has learned a")
    print("new internal representation - the connectionist answer to XOR.")
