# Course: CSC383 Neural Networks
# Unit 2: Rosenblatt's Perceptron - single-layer perceptron learning rule
# w(n+1) = w(n) + eta [d(n) - y(n)] x(n). Learns AND and OR (linearly
# separable: converges, as the perceptron convergence theorem promises)
# and fails on XOR (not linearly separable: never converges).
# Run: python3 nn_perceptron_learning.py

INPUTS = [(0, 0), (0, 1), (1, 0), (1, 1)]
TARGETS = {"AND": [0, 0, 0, 1], "OR": [0, 1, 1, 1], "XOR": [0, 1, 1, 0]}


def predict(w, x):
    v = w[0] + w[1] * x[0] + w[2] * x[1]       # w[0] is the bias (input fixed at +1)
    return 1 if v >= 0 else 0


def train(targets, eta=0.5, max_epochs=20, verbose=False):
    w = [0.0, 0.0, 0.0]
    for epoch in range(1, max_epochs + 1):
        errors = 0
        for x, d in zip(INPUTS, targets):
            y = predict(w, x)
            if y != d:
                errors += 1
                w[0] += eta * (d - y)
                w[1] += eta * (d - y) * x[0]
                w[2] += eta * (d - y) * x[1]
        if verbose:
            print(f"   epoch {epoch:2}: errors {errors}, w = ({w[0]:+.1f}, {w[1]:+.1f}, {w[2]:+.1f})")
        if errors == 0:
            return w, epoch
    return w, None


def main():
    for gate in ("AND", "OR", "XOR"):
        print(f"{gate}:")
        w, epochs = train(TARGETS[gate], verbose=(gate != "XOR"))
        if epochs:
            print(f"   converged after {epochs} epochs; decision line "
                  f"{w[1]:+.1f} x1 {w[2]:+.1f} x2 {w[0]:+.1f} = 0")
            print("   outputs:", [predict(w, x) for x in INPUTS])
        else:
            print("   no convergence after 20 epochs; outputs:",
                  [predict(w, x) for x in INPUTS], "target", TARGETS[gate])
            print("   XOR is not linearly separable: one perceptron cannot solve it")
            print("   (see nn_mlp_backpropagation_xor.py).")


if __name__ == "__main__":
    main()
