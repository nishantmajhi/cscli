# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Classification by backpropagation
# A 2-input, 3-hidden, 1-output sigmoid network trained with
# backpropagation (online updates) to classify points inside/outside a
# circle (not linearly separable). Prints the textbook-style single
# forward/backward pass, training error, and an ASCII decision map.
# Run: python3 dm_backpropagation_classifier.py

import math
import random

rng = random.Random(4)
sig = lambda z: 1 / (1 + math.exp(-z))
H, LR, EPOCHS = 6, 0.5, 600


def make_data(n=120):
    data = []
    for _ in range(n):
        x, y = rng.uniform(-1, 1), rng.uniform(-1, 1)
        data.append(((x, y), 1.0 if x * x + y * y < 0.45 else 0.0))
    return data


class Net:
    def __init__(self):
        self.w1 = [[rng.uniform(-1, 1) for _ in range(2)] for _ in range(H)]
        self.b1 = [rng.uniform(-1, 1) for _ in range(H)]
        self.w2 = [rng.uniform(-1, 1) for _ in range(H)]
        self.b2 = rng.uniform(-1, 1)

    def forward(self, x):
        self.h = [sig(sum(w * xi for w, xi in zip(ws, x)) + b) for ws, b in zip(self.w1, self.b1)]
        self.o = sig(sum(w * h for w, h in zip(self.w2, self.h)) + self.b2)
        return self.o

    def backward(self, x, target):
        err_o = self.o * (1 - self.o) * (target - self.o)          # output unit error
        err_h = [h * (1 - h) * err_o * w for h, w in zip(self.h, self.w2)]
        for j in range(H):
            self.w2[j] += LR * err_o * self.h[j]
            for i in range(2):
                self.w1[j][i] += LR * err_h[j] * x[i]
            self.b1[j] += LR * err_h[j]
        self.b2 += LR * err_o
        return err_o


if __name__ == "__main__":
    data = make_data()
    net = Net()
    (x, t) = data[0]
    o = net.forward(x)
    e = net.backward(x, t)
    print(f"One pass on tuple {tuple(round(v, 2) for v in x)} (class {t:.0f}):"
          f" output {o:.4f}, output error {e:.4f}")
    for ep in range(1, EPOCHS + 1):
        rng.shuffle(data)
        sse = 0.0
        for x, t in data:
            sse += (t - net.forward(x)) ** 2
            net.backward(x, t)
        if ep in (1, 10, 50, 100, 300, EPOCHS):
            acc = sum((net.forward(x) > 0.5) == (t > 0.5) for x, t in data) / len(data)
            print(f"   epoch {ep:4}: SSE {sse:7.3f}  accuracy {acc:.1%}")
    print("\nDecision map (# = predicted inside the circle x^2 + y^2 < 0.45):")
    for r in range(10, -11, -2):
        y = r / 10
        line = ""
        for c in range(-20, 21, 2):
            x = c / 20
            line += "#" if net.forward((x, y)) > 0.5 else "."
        print("   " + line)
