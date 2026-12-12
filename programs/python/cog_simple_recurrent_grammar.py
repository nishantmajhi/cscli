# Course: CSC385 Cognitive Science
# Unit 8: Language learning in neural networks - Elman's simple recurrent network
# An SRN reads sentences from a tiny grammar one word at a time and learns
# to predict the next word. With no explicit grammar it learns word classes
# (after a noun a verb is expected, after "who" a verb, etc.); hidden-state
# similarity reveals the noun/verb categories it discovered.
# Run: python3 cog_simple_recurrent_grammar.py

import math
import random

NOUNS = ["boy", "girl", "dog", "cat"]
VERBS_T = ["chases", "sees"]                    # transitive
VERBS_I = ["runs", "sleeps"]                    # intransitive
VOCAB = NOUNS + VERBS_T + VERBS_I + ["who", "."]
IDX = {w: i for i, w in enumerate(VOCAB)}
V, H = len(VOCAB), 12


def sentence(rng):
    s = [rng.choice(NOUNS)]
    if rng.random() < 0.3:                      # relative clause: N who V(i)
        s += ["who", rng.choice(VERBS_I)]
    if rng.random() < 0.5:
        s += [rng.choice(VERBS_T), rng.choice(NOUNS)]
    else:
        s += [rng.choice(VERBS_I)]
    return s + ["."]


def softmax(z):
    m = max(z)
    e = [math.exp(v - m) for v in z]
    t = sum(e)
    return [v / t for v in e]


class SRN:
    def __init__(self, rng):
        r = lambda: rng.uniform(-0.3, 0.3)
        self.Wx = [[r() for _ in range(V)] for _ in range(H)]
        self.Wc = [[r() for _ in range(H)] for _ in range(H)]   # context -> hidden
        self.bh = [0.0] * H
        self.Wo = [[r() for _ in range(H)] for _ in range(V)]
        self.bo = [0.0] * V

    def step(self, word, ctx):
        h = [math.tanh(self.Wx[j][IDX[word]] + sum(self.Wc[j][k] * ctx[k] for k in range(H))
                       + self.bh[j]) for j in range(H)]
        y = softmax([sum(self.Wo[i][j] * h[j] for j in range(H)) + self.bo[i] for i in range(V)])
        return h, y

    def train_step(self, word, nxt, ctx, lr=0.1):
        """Elman training: the context is a fixed copy, so plain backprop applies."""
        h, y = self.step(word, ctx)
        dy = [y[i] - (1.0 if i == IDX[nxt] else 0.0) for i in range(V)]
        dh = [(1 - h[j] ** 2) * sum(dy[i] * self.Wo[i][j] for i in range(V)) for j in range(H)]
        for i in range(V):
            for j in range(H):
                self.Wo[i][j] -= lr * dy[i] * h[j]
            self.bo[i] -= lr * dy[i]
        for j in range(H):
            self.Wx[j][IDX[word]] -= lr * dh[j]
            for k in range(H):
                self.Wc[j][k] -= lr * dh[j] * ctx[k]
            self.bh[j] -= lr * dh[j]
        return h, -math.log(y[IDX[nxt]])


if __name__ == "__main__":
    rng = random.Random(4)
    net = SRN(rng)
    for epoch in range(1, 9):
        loss = n = 0
        for _ in range(250):
            s = sentence(rng)
            ctx = [0.0] * H
            for w, nxt in zip(s, s[1:]):
                ctx, l = net.train_step(w, nxt, ctx)
                loss, n = loss + l, n + 1
        if epoch in (1, 2, 4, 8):
            print(f"epoch {epoch}: mean cross-entropy {loss / n:.3f} nats")

    def predict(words):
        ctx = [0.0] * H
        for w in words:
            ctx, y = net.step(w, ctx)
        return sorted(zip(y, VOCAB), reverse=True)

    for prefix in (["boy"], ["dog", "chases"], ["girl", "who"], ["cat", "who", "runs"],
                   ["boy", "sleeps"]):
        top = predict(prefix)[:4]
        print(f"after '{' '.join(prefix):15}' -> " + ", ".join(f"{w} {p:.2f}" for p, w in top))

    # mean hidden state per word: nouns should resemble nouns, verbs verbs
    sums = {w: [0.0] * H for w in VOCAB}
    counts = {w: 0 for w in VOCAB}
    for _ in range(300):
        s, ctx = sentence(rng), [0.0] * H
        for w in s:
            ctx, _ = net.step(w, ctx)
            sums[w] = [a + b for a, b in zip(sums[w], ctx)]
            counts[w] += 1
    mean = {w: [v / counts[w] for v in sums[w]] for w in VOCAB if counts[w]}

    def cos(a, b):
        return sum(x * y for x, y in zip(a, b)) / math.sqrt(sum(x * x for x in a) * sum(y * y for y in b))
    print("\nhidden-state similarity (cosine):")
    for a, b in (("boy", "girl"), ("dog", "cat"), ("chases", "sees"), ("runs", "sleeps"),
                 ("boy", "chases"), ("cat", "sleeps")):
        print(f"  {a:6} ~ {b:7} {cos(mean[a], mean[b]):+.2f}")
