# Course: CSC385 Cognitive Science
# Unit 8: Single-layer networks and Boolean functions
# Trains a single threshold unit with the perceptron rule on all 16 Boolean
# functions of two inputs and reports which ones it can learn: 14 are
# linearly separable, XOR and XNOR are not (the Minsky-Papert limitation
# that motivated multilayer networks).
# Run: python3 cog_single_layer_boolean_functions.py

INPUTS = [(0, 0), (0, 1), (1, 0), (1, 1)]
NAMES = {"0000": "FALSE", "0001": "AND", "0010": "x1 AND NOT x2", "0011": "x1",
         "0100": "NOT x1 AND x2", "0101": "x2", "0110": "XOR", "0111": "OR",
         "1000": "NOR", "1001": "XNOR", "1010": "NOT x2", "1011": "x2 -> x1",
         "1100": "NOT x1", "1101": "x1 -> x2", "1110": "NAND", "1111": "TRUE"}


def truth_table(code):
    """Outputs for INPUTS in order 00, 01, 10, 11 (code read as a 4-bit number)."""
    return [(code >> (3 - k)) & 1 for k in range(4)]


def train(targets, epochs=50, lr=1.0):
    w1 = w2 = b = 0.0
    for epoch in range(1, epochs + 1):
        errors = 0
        for (x1, x2), t in zip(INPUTS, targets):
            y = 1 if w1 * x1 + w2 * x2 + b > 0 else 0
            if y != t:
                errors += 1
                w1 += lr * (t - y) * x1
                w2 += lr * (t - y) * x2
                b += lr * (t - y)
        if errors == 0:
            return True, epoch, (w1, w2, b)
    return False, epochs, (w1, w2, b)


if __name__ == "__main__":
    print(f"{'outputs for 00 01 10 11':>24}  {'function':16} result")
    learned = 0
    for code in range(16):
        t = truth_table(code)
        ok, ep, (w1, w2, b) = train(t)
        learned += ok
        name = NAMES["".join(map(str, t))]
        res = (f"learned in {ep:2d} epochs  w=({w1:+.0f},{w2:+.0f}) b={b:+.0f}" if ok
               else "NOT learnable (not linearly separable)")
        print(f"{'  '.join(map(str, t)):>24}  {name:16} {res}")
    print(f"\n{learned} of 16 functions learned by a single-layer network.")
