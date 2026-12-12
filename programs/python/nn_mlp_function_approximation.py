# Course: CSC383 Neural Networks
# Unit 5: Approximation of functions, generalization, cross-validation,
# complexity regularization. A 1-H-1 MLP (tanh hidden, linear output)
# learns y = sin(2x) + noise. Training/validation split with early
# stopping (the hold-out method of cross-validation), and weight decay.
# Run: python3 nn_mlp_function_approximation.py

import random
from math import sin, tanh


class Net:
    def __init__(self, hidden, rng):
        self.w = [rng.uniform(-1, 1) for _ in range(hidden)]     # input -> hidden
        self.b = [rng.uniform(-1, 1) for _ in range(hidden)]
        self.v = [rng.uniform(-0.5, 0.5) for _ in range(hidden)]  # hidden -> output
        self.c = 0.0

    def forward(self, x):
        h = [tanh(w * x + b) for w, b in zip(self.w, self.b)]
        return h, sum(v * hi for v, hi in zip(self.v, h)) + self.c

    def step(self, x, d, eta, decay):
        h, y = self.forward(x)
        e = d - y
        for j in range(len(h)):
            delta = e * self.v[j] * (1 - h[j] ** 2)              # back-propagated
            self.v[j] += eta * (e * h[j] - decay * self.v[j])     # weight decay term
            self.w[j] += eta * (delta * x - decay * self.w[j])
            self.b[j] += eta * delta
        self.c += eta * e

    def mse(self, data):
        return sum((d - self.forward(x)[1]) ** 2 for x, d in data) / len(data)

    def copy(self):
        n = Net.__new__(Net)
        n.w, n.b, n.v, n.c = self.w[:], self.b[:], self.v[:], self.c
        return n


def run(train, valid, hidden, decay, epochs, rng, verbose=False):
    net = Net(hidden, rng)
    best, best_epoch, best_net = float("inf"), 0, net.copy()
    for epoch in range(1, epochs + 1):
        rng.shuffle(train)
        for x, d in train:
            net.step(x, d, 0.1, decay)
        v = net.mse(valid)
        if v < best:
            best, best_epoch, best_net = v, epoch, net.copy()
        if verbose and epoch % 500 == 0:
            print(f"   epoch {epoch:4}: training MSE {net.mse(train):.4f}  validation MSE {v:.4f}")
    return net, best_net, best_epoch


def main():
    rng = random.Random(3)
    pts = [(x, sin(2 * x) + rng.gauss(0, 0.25)) for x in (rng.uniform(-2, 2) for _ in range(20))]
    train, valid = pts[:12], pts[12:]               # hold-out cross-validation
    test = [(x / 50, sin(2 * x / 50)) for x in range(-100, 101)]

    print("1-20-1 network, 12 noisy training points, 8 validation points, no decay")
    net, best_net, best_epoch = run(train, valid, 20, 0.0, 3000, random.Random(1), verbose=True)
    print(f"   early stopping would keep the epoch-{best_epoch} weights")
    print(f"   test MSE vs true function: final {net.mse(test):.4f}, "
          f"early-stopped {best_net.mse(test):.4f}")

    print("\nComplexity regularization (weight decay), 3000 epochs:")
    nets = {}
    for decay in (0.0, 0.001, 0.01):
        net, _, _ = run(list(train), valid, 20, decay, 3000, random.Random(1))
        nets[decay] = net
        size = sum(w * w for w in net.w + net.v)
        print(f"   decay {decay:<7} test MSE {net.mse(test):.4f}  sum of squared weights {size:7.2f}")
    print("   (no decay overfits the noise, too much decay underfits)")

    col = lambda y: max(0, min(40, int((y + 1.5) / 3.0 * 40)))
    print("\nTrue function '.', training points 'o', net without decay 'x',")
    print("net with decay 0.001 '*':")
    for i in range(0, len(test), 10):
        x, y = test[i]
        line = [" "] * 41
        line[col(y)] = "."
        for tx, ty in train:
            if abs(tx - x) < 0.1:
                line[col(ty)] = "o"
        line[col(nets[0.0].forward(x)[1])] = "x"
        line[col(nets[0.001].forward(x)[1])] = "*"
        print(f"   x={x:+.2f} |{''.join(line)}|")


if __name__ == "__main__":
    main()
