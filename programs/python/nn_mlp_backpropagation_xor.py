# Course: CSC383 Neural Networks
# Unit 5: Multilayer Perceptron - the back-propagation algorithm, XOR problem
# A 2-2-1 network of sigmoid neurons trained on-line with back-propagation:
# forward pass, local gradients delta = e * phi'(v) at the output and
# delta_j = phi'(v_j) * sum_k delta_k w_kj in the hidden layer, then the
# generalised delta rule with momentum: dw = alpha*dw_old + eta*delta*y.
# Run: python3 nn_mlp_backpropagation_xor.py

import random
from math import exp

XOR = [((0, 0), 0), ((0, 1), 1), ((1, 0), 1), ((1, 1), 0)]


def sigmoid(v):
    return 1 / (1 + exp(-v))


class MLP:
    def __init__(self, n_in, n_hidden, n_out, rng):
        # each row holds the weights of one neuron; the last entry is the bias
        self.w1 = [[rng.uniform(-1, 1) for _ in range(n_in + 1)] for _ in range(n_hidden)]
        self.w2 = [[rng.uniform(-1, 1) for _ in range(n_hidden + 1)] for _ in range(n_out)]
        self.dw1 = [[0.0] * (n_in + 1) for _ in range(n_hidden)]
        self.dw2 = [[0.0] * (n_hidden + 1) for _ in range(n_out)]

    def forward(self, x):
        xb = list(x) + [1.0]
        h = [sigmoid(sum(w * xi for w, xi in zip(row, xb))) for row in self.w1]
        hb = h + [1.0]
        o = [sigmoid(sum(w * hi for w, hi in zip(row, hb))) for row in self.w2]
        return xb, hb, o

    def train_step(self, x, target, eta, alpha):
        xb, hb, o = self.forward(x)
        # output layer local gradients
        d_out = [(t - y) * y * (1 - y) for t, y in zip(target, o)]
        # hidden layer local gradients (back-propagated through w2)
        d_hid = [hb[j] * (1 - hb[j]) * sum(d_out[k] * self.w2[k][j] for k in range(len(d_out)))
                 for j in range(len(hb) - 1)]
        for k, row in enumerate(self.w2):
            for j in range(len(row)):
                self.dw2[k][j] = alpha * self.dw2[k][j] + eta * d_out[k] * hb[j]
                row[j] += self.dw2[k][j]
        for j, row in enumerate(self.w1):
            for i in range(len(row)):
                self.dw1[j][i] = alpha * self.dw1[j][i] + eta * d_hid[j] * xb[i]
                row[i] += self.dw1[j][i]
        return sum((t - y) ** 2 for t, y in zip(target, o)) / 2


def train(seed, eta=0.5, alpha=0.9, max_epochs=5000, verbose=False):
    rng = random.Random(seed)
    net = MLP(2, 2, 1, rng)
    for epoch in range(1, max_epochs + 1):
        order = XOR[:]
        rng.shuffle(order)                       # on-line learning in random order
        err = sum(net.train_step(x, [d], eta, alpha) for x, d in order)
        if verbose and epoch in (1, 10, 50, 100, 200, 400, 600):
            print(f"   epoch {epoch:5}: sum of squared errors E = {err:.5f}")
        if err < 0.001:
            break
    return net, epoch, err


def main():
    print("2-2-1 MLP, sigmoid units, eta = 0.5, momentum alpha = 0.9")
    net, epoch, err = train(seed=1, verbose=True)
    print(f"   stopped at epoch {epoch}: E = {err:.5f}")

    print("\nResults:")
    for x, d in XOR:
        _, hb, o = net.forward(x)
        print(f"   x = {x}  hidden = ({hb[0]:.3f}, {hb[1]:.3f})  output = {o[0]:.4f}"
              f"  -> {round(o[0])}  target {d}")
    print("\nThe hidden layer maps the four points to a space where they are")
    print("linearly separable (each hidden unit draws one line in the input plane).")
    print("Hidden weights [w1, w2, bias]:", [[round(w, 2) for w in row] for row in net.w1])
    print("Output weights [w1, w2, bias]:", [[round(w, 2) for w in row] for row in net.w2])

    print("\nBack-propagation is gradient descent, so it can get stuck:")
    for seed in range(1, 9):
        _, epoch, err = train(seed)
        print(f"   initial weights seed {seed}: " +
              (f"solved in {epoch} epochs" if err < 0.001 else
               f"stuck in a local minimum (E = {err:.3f} after {epoch} epochs)"))


if __name__ == "__main__":
    main()
