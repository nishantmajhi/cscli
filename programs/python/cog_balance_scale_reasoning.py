# Course: CSC385 Cognitive Science
# Unit 8: Neural network models of children's physical reasoning
# The balance-scale task (Siegler; McClelland's network model): a small
# backpropagation network sees weights and distances on each arm and
# predicts which side goes down. Training is dominated by weight-only
# problems at first, so like young children it first uses weight alone and
# later integrates distance; accuracy is printed per problem type.
# Run: python3 cog_balance_scale_reasoning.py

import math
import random

VALUES = range(1, 6)                           # 1..5 pegs/weights


def answer(lw, ld, rw, rd):
    t = lw * ld - rw * rd
    return 0 if t > 0 else 1 if t < 0 else 2            # left, right, balance


def ptype(lw, ld, rw, rd):
    if lw == rw and ld == rd:
        return "balance"
    if ld == rd:
        return "weight"
    if lw == rw:
        return "distance"
    # conflict problems: weight and distance cues disagree
    heavier = 0 if lw > rw else 1
    a = answer(lw, ld, rw, rd)
    return "conflict-weight" if a == heavier else "conflict-other"


def encode(p):
    lw, ld, rw, rd = p
    v = []
    for val in (lw, ld, rw, rd):                         # one-hot, 5 units each
        v += [1.0 if val == k else 0.0 for k in VALUES]
    return v


def sig(x):
    return 1 / (1 + math.exp(-x))


class Net:
    def __init__(self, rng, n_in=20, n_hid=8, n_out=3):
        self.W1 = [[rng.uniform(-0.5, 0.5) for _ in range(n_in + 1)] for _ in range(n_hid)]
        self.W2 = [[rng.uniform(-0.5, 0.5) for _ in range(n_hid + 1)] for _ in range(n_out)]

    def forward(self, x):
        x = x + [1.0]
        h = [sig(sum(w * xi for w, xi in zip(row, x))) for row in self.W1] + [1.0]
        o = [sig(sum(w * hi for w, hi in zip(row, h))) for row in self.W2]
        return x, h, o

    def train(self, x, target, lr=0.3):
        x, h, o = self.forward(x)
        do = [(t - y) * y * (1 - y) for t, y in zip(target, o)]
        dh = [h[j] * (1 - h[j]) * sum(do[k] * self.W2[k][j] for k in range(len(o)))
              for j in range(len(h) - 1)]
        for k, row in enumerate(self.W2):
            self.W2[k] = [w + lr * do[k] * hj for w, hj in zip(row, h)]
        for j, row in enumerate(self.W1):
            self.W1[j] = [w + lr * dh[j] * xi for w, xi in zip(row, x)]


if __name__ == "__main__":
    rng = random.Random(3)
    problems = [(a, b, c, d) for a in VALUES for b in VALUES for c in VALUES for d in VALUES]
    # children's experience: many problems differ only in weight, few in distance
    env = [p for p in problems for _ in range(40 if p[1] == p[3] else 1)]
    net = Net(rng)
    kinds = ["balance", "weight", "distance", "conflict-weight", "conflict-other"]
    print(f"{'epoch':>5} " + " ".join(f"{k:>15}" for k in kinds))
    for epoch in range(1, 151):
        for p in rng.sample(env, 100):
            tgt = [0.0, 0.0, 0.0]
            tgt[answer(*p)] = 1.0
            net.train(encode(p), tgt)
        if epoch in (1, 5, 10, 20, 40, 80, 150):
            row = []
            for k in kinds:
                ps = [p for p in problems if ptype(*p) == k]
                ok = sum(max(range(3), key=lambda i: net.forward(encode(p))[2][i]) == answer(*p)
                         for p in ps)
                row.append(f"{100 * ok / len(ps):14.0f}%")
            print(f"{epoch:5d} " + " ".join(row))
    print("\nWeight is learned first: early on, conflict problems in which the heavier")
    print("side does NOT go down are failed (Siegler's rule I). Distance is used later")
    print("(rules II-III), while conflict problems needing weight x distance stay the")
    print("hardest - as for children, most of whom never reach the torque rule IV.")
