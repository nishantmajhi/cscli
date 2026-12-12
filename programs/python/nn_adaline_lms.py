# Course: CSC383 Neural Networks
# Unit 4: The Least-Mean-Square Algorithm - ADALINE (Widrow-Hoff rule)
# A linear neuron trained on the error before the threshold:
# w(n+1) = w(n) + eta e(n) x(n), e = d - w.x. Learns bipolar AND/OR, shows
# the mean-square error falling, and that too large eta makes LMS diverge.
# Run: python3 nn_adaline_lms.py

import random

DATA = [((1, 1), 1), ((1, -1), -1), ((-1, 1), -1), ((-1, -1), -1)]   # bipolar AND


def train(data, eta, epochs, rng, show=False):
    w = [rng.uniform(-0.1, 0.1) for _ in range(3)]      # bias, w1, w2
    history = []
    for epoch in range(1, epochs + 1):
        sq = 0.0
        for (x1, x2), d in data:
            y = w[0] + w[1] * x1 + w[2] * x2              # linear output (no threshold)
            e = d - y
            sq += e * e
            w = [w[0] + eta * e, w[1] + eta * e * x1, w[2] + eta * e * x2]
        history.append(sq / len(data))
        if show and (epoch <= 5 or epoch % 10 == 0):
            print(f"   epoch {epoch:3}: MSE = {history[-1]:.4f}  w = "
                  + ", ".join(f"{v:+.3f}" for v in w))
    return w, history


def main():
    rng = random.Random(1)
    print("ADALINE on bipolar AND, eta = 0.1")
    w, _ = train(DATA, 0.1, 30, rng, show=True)
    print("   least-squares optimum is b = -0.5, w1 = w2 = 0.5 (MSE 0.25); online LMS")
    print("   with a constant eta keeps moving around it (misadjustment).")
    for (x1, x2), d in DATA:
        net = w[0] + w[1] * x1 + w[2] * x2
        sign = 1 if net >= 0 else -1
        print(f"   x = ({x1:+d},{x2:+d}) net = {net:+.3f} -> sign {sign:+d}  target {d:+d}")

    print("\nEffect of the learning rate (MSE of the weights after 30 epochs):")
    for eta in (0.01, 0.1, 0.3, 0.5, 0.7, 0.8):
        w, _ = train(DATA, eta, 30, random.Random(1))
        mse = sum((d - (w[0] + w[1] * a + w[2] * b)) ** 2 for (a, b), d in DATA) / len(DATA)
        status = "converges" if mse < 0.5 else "oscillates" if mse < 10 else "DIVERGES"
        print(f"   eta = {eta:<5} MSE = {mse:10.3e}  {status}")
    print("LMS is stable only when eta is small compared with 1/(input power).")


if __name__ == "__main__":
    main()
