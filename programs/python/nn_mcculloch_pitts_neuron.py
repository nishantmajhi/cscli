# Course: CSC383 Neural Networks
# Unit 1: Models of a neuron - the McCulloch-Pitts neuron
# A binary threshold unit: output 1 if sum(w_i x_i) >= theta, else 0.
# Hand-chosen weights realise AND, OR, NOT and NAND; XOR needs a small
# two-layer network of such neurons (a network viewed as a directed graph).
# Run: python3 nn_mcculloch_pitts_neuron.py

from itertools import product


def mp_neuron(inputs, weights, theta):
    """Weighted sum of the inputs compared with the threshold theta."""
    net = sum(w * x for w, x in zip(weights, inputs))
    return 1 if net >= theta else 0


GATES = {
    "AND":  ([1, 1], 2),
    "OR":   ([1, 1], 1),
    "NAND": ([-1, -1], -1),
    "NOR":  ([-1, -1], 0),
}


def xor(x1, x2):
    """XOR = (x1 OR x2) AND NOT (x1 AND x2): two layers of neurons."""
    h1 = mp_neuron([x1, x2], [1, 1], 1)        # OR
    h2 = mp_neuron([x1, x2], [1, 1], 2)        # AND
    return mp_neuron([h1, h2], [1, -1], 1)     # h1 AND NOT h2 (inhibitory weight)


def main():
    print(f"{'x1':>3}{'x2':>3} | " + " ".join(f"{g:>5}" for g in GATES) + "   XOR")
    for x1, x2 in product([0, 1], repeat=2):
        outs = [mp_neuron([x1, x2], w, t) for w, t in GATES.values()]
        print(f"{x1:3}{x2:3} | " + " ".join(f"{o:5}" for o in outs) + f"   {xor(x1, x2):3}")
    print("\nNOT x (weight -1, theta 0):", {x: mp_neuron([x], [-1], 0) for x in (0, 1)})
    print("Weights and thresholds:", {g: {"w": w, "theta": t} for g, (w, t) in GATES.items()})

    print("\nA 3-input majority neuron (w = 1,1,1, theta = 2):")
    for x in product([0, 1], repeat=3):
        print("  ", x, "->", mp_neuron(x, [1, 1, 1], 2))
    print("\nThe weights are fixed by hand: McCulloch-Pitts neurons do not learn.")


if __name__ == "__main__":
    main()
