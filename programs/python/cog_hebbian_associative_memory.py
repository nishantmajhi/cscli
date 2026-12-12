# Course: CSC385 Cognitive Science
# Unit 8: Neurally inspired models - Hebbian pattern associator
# A linear associator stores face -> name associations with the Hebb rule
# W += y x^T ("cells that fire together wire together"); it recalls names
# from complete and noisy cues, shows crosstalk when patterns overlap, and
# graceful degradation when connections are lesioned (distributed memory).
# Run: python3 cog_hebbian_associative_memory.py

import random

# bipolar (+1/-1) 12-unit "face" patterns, mutually orthogonal (Walsh rows)
FACES = {
    "Ram":   [1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1, -1],
    "Sita":  [1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1],
    "Hari":  [1, 1, -1, -1, 1, 1, -1, -1, 1, 1, -1, -1],
}
NAMES = {"Ram": [1, -1, -1, 1, 1, -1], "Sita": [-1, 1, -1, 1, -1, 1],
         "Hari": [1, 1, 1, -1, -1, -1]}


def hebb(pairs):
    n_in, n_out = len(next(iter(pairs))[0]), len(next(iter(pairs))[1])
    W = [[0.0] * n_in for _ in range(n_out)]
    for x, y in pairs:
        for i in range(n_out):
            for j in range(n_in):
                W[i][j] += y[i] * x[j] / n_in        # Hebbian outer product
    return W


def recall(W, x):
    return [1 if sum(w * xj for w, xj in zip(row, x)) >= 0 else -1 for row in W]


def best_name(out):
    return max(NAMES, key=lambda n: sum(a * b for a, b in zip(out, NAMES[n])))


def run(W, rng, label):
    print(label)
    for who, face in FACES.items():
        for noise in (0, 3):
            cue = face[:]
            for k in rng.sample(range(len(cue)), noise):
                cue[k] = -cue[k]                      # corrupt 'noise' features
            out = recall(W, cue)
            print(f"  cue {who:4} ({noise} features flipped) -> {out} = "
                  f"{best_name(out):4} {'OK' if out == NAMES[who] else 'partial'}")


if __name__ == "__main__":
    rng = random.Random(1)
    W = hebb([(FACES[k], NAMES[k]) for k in FACES])
    run(W, rng, "Orthogonal faces: perfect recall; noisy cues still retrieve the nearest name")

    # A fourth face overlapping strongly with Ram causes crosstalk
    FACES["Mohan"] = [1, 1, 1, 1, 1, -1, -1, -1, -1, -1, 1, -1]
    NAMES["Mohan"] = [-1, -1, 1, 1, 1, 1]
    W2 = hebb([(FACES[k], NAMES[k]) for k in FACES])
    print("\nAdding an overlapping face (Mohan ~ Ram) - interference:")
    for who in ("Ram", "Mohan"):
        out = recall(W2, FACES[who])
        print(f"  {who:5} -> {out} target {NAMES[who]} {'OK' if out == NAMES[who] else 'CROSSTALK'}")
    del FACES["Mohan"], NAMES["Mohan"]

    print("\nLesioning connections (graceful degradation):")
    for frac in (0.0, 0.2, 0.4, 0.6, 0.8):
        correct = trials = 0
        for _ in range(50):
            Wl = [[0.0 if rng.random() < frac else w for w in row] for row in W]
            for who, face in FACES.items():
                trials += 1
                correct += best_name(recall(Wl, face)) == who
        print(f"  {int(frac * 100):3d}% of weights removed: {100 * correct / trials:5.1f}% names recalled")
