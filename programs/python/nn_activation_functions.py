# Course: CSC383 Neural Networks
# Unit 1: Models of a neuron - activation functions
# Threshold (step), piecewise linear, logistic sigmoid, tanh, ReLU, leaky
# ReLU and softmax, with their derivatives (needed by back-propagation).
# Prints a table and an ASCII plot of each function.
# Run: python3 nn_activation_functions.py

from math import exp, tanh


def step(v):
    return 1.0 if v >= 0 else 0.0


def piecewise_linear(v):
    return 1.0 if v >= 0.5 else 0.0 if v <= -0.5 else v + 0.5


def sigmoid(v, a=1.0):
    return 1 / (1 + exp(-a * v))


def relu(v):
    return max(0.0, v)


def leaky_relu(v, alpha=0.1):
    return v if v > 0 else alpha * v


FUNCS = {
    "step": (step, lambda v: 0.0),
    "piecewise": (piecewise_linear, lambda v: 1.0 if -0.5 < v < 0.5 else 0.0),
    "sigmoid": (sigmoid, lambda v: sigmoid(v) * (1 - sigmoid(v))),
    "tanh": (tanh, lambda v: 1 - tanh(v) ** 2),
    "relu": (relu, lambda v: 1.0 if v > 0 else 0.0),
    "leaky": (leaky_relu, lambda v: 1.0 if v > 0 else 0.1),
}


def softmax(vs):
    m = max(vs)                                 # subtract max for numerical stability
    e = [exp(v - m) for v in vs]
    return [x / sum(e) for x in e]


def ascii_plot(f, lo=-3.0, hi=3.0, rows=9, cols=49):
    ys = [f(lo + (hi - lo) * c / (cols - 1)) for c in range(cols)]
    ymin, ymax = min(min(ys), -1.0), max(max(ys), 1.0)
    for r in range(rows):
        level = ymax - (ymax - ymin) * r / (rows - 1)
        line = "".join("*" if abs(y - level) <= (ymax - ymin) / (2 * (rows - 1)) else
                       ("-" if abs(level) < 1e-9 else " ") for y in ys)
        print(f"   {level:5.2f} |{line}")


def main():
    vs = [-3, -1, -0.5, 0, 0.5, 1, 3]
    print(f"{'v':>6} " + " ".join(f"{n:>10}" for n in FUNCS))
    for v in vs:
        print(f"{v:6.1f} " + " ".join(f"{f(v):10.4f}" for f, _ in FUNCS.values()))
    print("\nDerivatives:")
    for v in vs:
        print(f"{v:6.1f} " + " ".join(f"{d(v):10.4f}" for _, d in FUNCS.values()))
    print("\nsigmoid' = s(1-s) peaks at 0.25: gradients shrink through many layers")
    print("(vanishing gradients); ReLU keeps gradient 1 for positive inputs.")

    for name in ("sigmoid", "tanh", "relu"):
        print(f"\n{name}(v) for v in [-3, 3]:")
        ascii_plot(FUNCS[name][0])

    scores = [2.0, 1.0, 0.1]
    print("\nsoftmax", scores, "->", [round(p, 4) for p in softmax(scores)])


if __name__ == "__main__":
    main()
