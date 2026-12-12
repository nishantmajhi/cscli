# Course: CSC383 Neural Networks
# Unit 1/8: Feedback (recurrent) networks - the Hopfield network as an
# associative (content-addressable) memory. Stores bipolar 5x5 letter
# patterns with the Hebbian outer-product rule W = sum p p' (zero diagonal),
# recalls them from corrupted cues by asynchronous updates, and shows the
# energy E = -1/2 s'Ws never increasing.
# Run: python3 nn_hopfield_network.py

import random

PATTERNS = {
    "T": ["#####", "..#..", "..#..", "..#..", "..#.."],
    "L": ["#....", "#....", "#....", "#....", "#####"],
    "X": ["#...#", ".#.#.", "..#..", ".#.#.", "#...#"],
}


def to_vec(rows):
    return [1 if c == "#" else -1 for r in rows for c in r]


def show(v):
    return ["".join("#" if v[r * 5 + c] > 0 else "." for c in range(5)) for r in range(5)]


def train(patterns):
    n = len(patterns[0])
    w = [[0.0] * n for _ in range(n)]
    for p in patterns:
        for i in range(n):
            for j in range(n):
                if i != j:
                    w[i][j] += p[i] * p[j] / n
    return w


def energy(w, s):
    return -0.5 * sum(w[i][j] * s[i] * s[j] for i in range(len(s)) for j in range(len(s)))


def recall(w, s, rng, max_sweeps=10):
    s = s[:]
    energies = [energy(w, s)]
    for _ in range(max_sweeps):
        changed = False
        for i in rng.sample(range(len(s)), len(s)):          # asynchronous, random order
            h = sum(w[i][j] * s[j] for j in range(len(s)))
            new = 1 if h >= 0 else -1
            if new != s[i]:
                s[i], changed = new, True
        energies.append(energy(w, s))
        if not changed:
            break
    return s, energies


def main():
    rng = random.Random(3)
    stored = {k: to_vec(v) for k, v in PATTERNS.items()}
    w = train(list(stored.values()))
    print(f"Stored {len(stored)} patterns in a 25-neuron Hopfield net "
          f"(capacity roughly 0.138 x 25 = {0.138 * 25:.1f})")

    for name, p in stored.items():
        cue = p[:]
        for i in rng.sample(range(25), 6):                   # corrupt 6 of 25 pixels
            cue[i] = -cue[i]
        out, energies = recall(w, cue, rng)
        match = [k for k, v in stored.items() if v == out]
        print(f"\nCue: '{name}' with 6 pixels flipped -> recalled {match[0] if match else 'spurious state'}")
        for a, b in zip(show(cue), show(out)):
            print(f"   {a}   ->   {b}")
        print("   energy per sweep:", " ".join(f"{e:.2f}" for e in energies))

    print("\nThe negated pattern is also a stable state (a well-known spurious memory):")
    neg = [-x for x in stored["T"]]
    out, _ = recall(w, neg, rng)
    print("   inverse T stays inverse T:", out == neg)


if __name__ == "__main__":
    main()
