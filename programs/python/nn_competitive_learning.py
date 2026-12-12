# Course: CSC383 Neural Networks
# Unit 1/7: Learning processes - competitive (winner-take-all) learning
# and vector quantization. Only the winning neuron (closest weight vector)
# learns: w_win += eta (x - w_win). Shows the "dead unit" problem and the
# conscience mechanism (frequent winners are handicapped) that fixes it,
# and the resulting quantization error. The conscience is phased out
# half-way through so the codebook can settle on the clusters.
# Run: python3 nn_competitive_learning.py

import random


def d2(a, b):
    return sum((x - y) ** 2 for x, y in zip(a, b))


def train(data, init, eta, epochs, rng, conscience=0.0):
    w = [p[:] for p in init]
    wins = [0] * len(w)
    freq = [1 / len(w)] * len(w)
    for epoch in range(epochs):
        rng.shuffle(data)
        c = conscience * max(0.0, 1 - 2 * epoch / epochs)   # switched off in the second half
        for x in data:
            # conscience: bias = C * (1/N - p_j) favours neurons that rarely win
            win = min(range(len(w)), key=lambda j: d2(x, w[j]) - c * (1 / len(w) - freq[j]))
            w[win] = [wi + eta * (xi - wi) for wi, xi in zip(w[win], x)]
            wins[win] += 1
            freq = [f + 0.01 * ((j == win) - f) for j, f in enumerate(freq)]
    return w, wins


def quant_error(data, w):
    return sum(min(d2(x, wj) for wj in w) for x in data) / len(data)


def main():
    rng = random.Random(6)
    centres = [(1, 1), (5, 1), (3, 5), (8, 6)]
    data = [[cx + rng.gauss(0, 0.5), cy + rng.gauss(0, 0.5)] for cx, cy in centres for _ in range(50)]
    # Poor initialisation: three neurons near the origin, one far away from all data.
    init = [[0.5, 0.5], [0.6, 0.4], [0.4, 0.6], [-8.0, 14.0]]

    for label, c in (("plain winner-take-all", 0.0), ("with conscience (C = 1500)", 1500.0)):
        w, wins = train(list(data), init, 0.05, 20, random.Random(1), conscience=c)
        print(f"{label}:")
        for j, (wj, n) in enumerate(zip(w, wins)):
            print(f"   neuron {j}: w = ({wj[0]:5.2f}, {wj[1]:5.2f})  won {n:4} times"
                  + ("   <- dead unit" if n == 0 else ""))
        print(f"   quantization error (mean squared distance to codebook): {quant_error(data, w):.3f}\n")
    print("True cluster centres:", centres)


if __name__ == "__main__":
    main()
