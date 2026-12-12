# Course: CSC383 Neural Networks
# Unit 8 / Lab: Recurrent network architectures - the Elman (simple
# recurrent) network. Context units hold a copy of the previous hidden
# state, so the net can learn temporal patterns. Task: predict the next
# letter of a stream of the words ab, acc, addd: after the first c or d the
# net must remember how many repeats are left (Elman's letter-sequence task).
# Trained with one-step truncated back-propagation (as Elman did).
# Run: python3 nn_elman_recurrent_network.py

import random
from math import exp, log, tanh

SYMBOLS = "abcd"


def one_hot(ch):
    return [1.0 if ch == s else 0.0 for s in SYMBOLS]


def softmax(v):
    m = max(v)
    e = [exp(x - m) for x in v]
    return [x / sum(e) for x in e]


def make_sequence(rng, n):
    """Words 'ab', 'acc', 'addd': after 'a' the next letter is random, but
    the number of repeats that follow is determined by that letter."""
    words = ["ab", "acc", "addd"]
    return "".join(rng.choice(words) for _ in range(n))


class Elman:
    def __init__(self, n_in, n_hid, n_out, rng):
        r = lambda: rng.uniform(-0.5, 0.5)
        self.wx = [[r() for _ in range(n_in)] for _ in range(n_hid)]
        self.wh = [[r() for _ in range(n_hid)] for _ in range(n_hid)]   # context -> hidden
        self.bh = [0.0] * n_hid
        self.wy = [[r() for _ in range(n_hid)] for _ in range(n_out)]
        self.by = [0.0] * n_out
        self.context = [0.0] * n_hid

    def step(self, x, target=None, eta=0.1):
        prev = self.context
        h = [tanh(sum(w * xi for w, xi in zip(self.wx[j], x)) +
                  sum(w * c for w, c in zip(self.wh[j], prev)) + self.bh[j])
             for j in range(len(self.bh))]
        y = softmax([sum(w * hi for w, hi in zip(self.wy[k], h)) + self.by[k]
                     for k in range(len(self.by))])
        if target is not None:
            dy = [yk - tk for yk, tk in zip(y, target)]       # softmax + cross-entropy
            dh = [(1 - h[j] ** 2) * sum(dy[k] * self.wy[k][j] for k in range(len(dy)))
                  for j in range(len(h))]
            for k in range(len(dy)):
                self.wy[k] = [w - eta * dy[k] * hj for w, hj in zip(self.wy[k], h)]
                self.by[k] -= eta * dy[k]
            for j in range(len(dh)):
                self.wx[j] = [w - eta * dh[j] * xi for w, xi in zip(self.wx[j], x)]
                self.wh[j] = [w - eta * dh[j] * c for w, c in zip(self.wh[j], prev)]
                self.bh[j] -= eta * dh[j]
        self.context = h                                       # copy to context units
        return y


def main():
    rng = random.Random(1)
    net = Elman(4, 8, 4, rng)
    train = make_sequence(rng, 3000)
    for epoch in range(1, 4):
        net.context = [0.0] * 8
        loss = 0.0
        for cur, nxt in zip(train, train[1:]):
            y = net.step(one_hot(cur), one_hot(nxt))
            loss -= log(y[SYMBOLS.index(nxt)] + 1e-12)
        print(f"epoch {epoch}: average cross-entropy {loss / (len(train) - 1):.3f}")

    test = make_sequence(random.Random(99), 8)
    print("\nPredictions on a new sequence (most likely next symbol and its probability):")
    net.context = [0.0] * 8
    print("  input  predicted  actual   P(a) P(b) P(c) P(d)")
    for cur, nxt in zip(test, test[1:]):
        y = net.step(one_hot(cur))
        best = SYMBOLS[max(range(4), key=y.__getitem__)]
        print(f"    {cur}        {best}        {nxt}     " + " ".join(f"{p:.2f}" for p in y))
    print("\nAfter 'a' the net spreads probability over b, c, d (unpredictable);")
    print("after the first 'c' or 'd' it knows how many repeats follow, which")
    print("needs memory of earlier inputs held in the context units.")


if __name__ == "__main__":
    main()
