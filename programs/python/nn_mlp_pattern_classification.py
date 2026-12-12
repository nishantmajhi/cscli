# Course: CSC383 Neural Networks
# Unit 5 / Lab: Pattern classification with a multilayer perceptron
# Recognises the digits 0-9 drawn on a 5x7 pixel grid with a 35-12-10
# sigmoid MLP trained by back-propagation (one output per class), then
# tests it on copies corrupted by flipping random pixels.
# Run: python3 nn_mlp_pattern_classification.py

import random
from math import exp

DIGITS = {
    0: [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
    1: ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
    2: [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
    3: ["#####", "...#.", "..#..", "...#.", "....#", "#...#", ".###."],
    4: ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
    5: ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
    6: ["..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
    7: ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
    8: [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
    9: [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
}


def to_vector(rows):
    return [1.0 if c == "#" else 0.0 for row in rows for c in row]


def sigmoid(v):
    return 1 / (1 + exp(-max(-50.0, min(50.0, v))))


class MLP:
    def __init__(self, sizes, rng):
        self.layers = [[[rng.uniform(-0.5, 0.5) for _ in range(n_in + 1)] for _ in range(n_out)]
                       for n_in, n_out in zip(sizes, sizes[1:])]

    def forward(self, x):
        outs = [x]
        for layer in self.layers:
            inp = outs[-1] + [1.0]
            outs.append([sigmoid(sum(w * a for w, a in zip(neuron, inp))) for neuron in layer])
        return outs

    def backprop(self, x, target, eta):
        outs = self.forward(x)
        deltas = [(t - y) * y * (1 - y) for t, y in zip(target, outs[-1])]
        for li in range(len(self.layers) - 1, -1, -1):
            inp = outs[li] + [1.0]
            prev = None
            if li > 0:                       # deltas for the layer below (before updating)
                prev = [outs[li][j] * (1 - outs[li][j]) *
                        sum(d * neuron[j] for d, neuron in zip(deltas, self.layers[li]))
                        for j in range(len(outs[li]))]
            for neuron, d in zip(self.layers[li], deltas):
                for k in range(len(neuron)):
                    neuron[k] += eta * d * inp[k]
            deltas = prev

    def classify(self, x):
        out = self.forward(x)[-1]
        return max(range(len(out)), key=out.__getitem__), out


def noisy(vec, flips, rng):
    v = vec[:]
    for i in rng.sample(range(len(v)), flips):
        v[i] = 1.0 - v[i]
    return v


def show(vec):
    return ["".join("#" if vec[r * 5 + c] > 0.5 else "." for c in range(5)) for r in range(7)]


def main():
    rng = random.Random(42)
    data = [(to_vector(rows), [1.0 if k == d else 0.0 for k in range(10)], d)
            for d, rows in DIGITS.items()]
    net = MLP([35, 12, 10], rng)
    for epoch in range(1, 601):
        rng.shuffle(data)
        for x, t, _ in data:
            # also train on slightly noisy copies so the net generalises
            net.backprop(x if epoch % 2 else noisy(x, 1, rng), t, 0.3)
        if epoch in (1, 50, 200, 600):
            err = sum(sum((ti - yi) ** 2 for ti, yi in zip(t, net.forward(x)[-1]))
                      for x, t, _ in data) / 2
            print(f"epoch {epoch:3}: sum of squared errors {err:.4f}")

    print("\nRecognition rate on corrupted digits (200 trials per noise level):")
    for flips in (0, 1, 2, 3, 5, 7):
        correct = 0
        for _ in range(200):
            x, _, d = rng.choice(data)
            correct += net.classify(noisy(x, flips, rng))[0] == d
        print(f"   {flips} pixels flipped: {correct / 2:5.1f}% correct")

    x, _, d = next(item for item in data if item[2] == 8)
    corrupted = noisy(x, 4, rng)
    guess, out = net.classify(corrupted)
    print("\nExample: an 8 with 4 pixels flipped")
    for row in show(corrupted):
        print("   " + row)
    print(f"   network says {guess} (confidence {out[guess]:.2f})")


if __name__ == "__main__":
    main()
