# Course: CSC385 Cognitive Science
# Unit 8: Neural networks and distributed information processing -
# a perceptron learns a perceptual category ("bird" vs "mammal") from
# feature vectors, then classifies novel and atypical animals; the output
# activation acts as a graded typicality judgement (prototype effect).
# Run: python3 cog_perceptron_categorization.py

import math

FEATURES = ["has_feathers", "flies", "lays_eggs", "has_fur", "gives_milk", "has_beak", "size"]
TRAIN = {
    "robin":   ([1, 1, 1, 0, 0, 1, 0.1], 1), "sparrow": ([1, 1, 1, 0, 0, 1, 0.1], 1),
    "eagle":   ([1, 1, 1, 0, 0, 1, 0.4], 1), "pigeon":  ([1, 1, 1, 0, 0, 1, 0.2], 1),
    "dog":     ([0, 0, 0, 1, 1, 0, 0.4], 0), "cat":     ([0, 0, 0, 1, 1, 0, 0.3], 0),
    "horse":   ([0, 0, 0, 1, 1, 0, 0.9], 0), "mouse":   ([0, 0, 0, 1, 1, 0, 0.05], 0),
}
TEST = {
    "penguin (atypical bird)":  [1, 0, 1, 0, 0, 1, 0.4],
    "ostrich (atypical bird)":  [1, 0, 1, 0, 0, 1, 0.9],
    "bat (flying mammal)":      [0, 1, 0, 1, 1, 0, 0.05],
    "platypus (egg mammal)":    [0, 0, 1, 1, 1, 1, 0.3],
    "owl (novel bird)":         [1, 1, 1, 0, 0, 1, 0.3],
}


def activation(w, b, x):
    net = sum(wi * xi for wi, xi in zip(w, x)) + b
    return 1 / (1 + math.exp(-net))


def train(epochs=50, lr=1.0):
    w, b = [0.0] * len(FEATURES), 0.0
    for epoch in range(1, epochs + 1):
        errors = 0
        for x, t in TRAIN.values():
            y = 1 if sum(wi * xi for wi, xi in zip(w, x)) + b > 0 else 0
            if y != t:                                   # perceptron learning rule
                errors += 1
                w = [wi + lr * (t - y) * xi for wi, xi in zip(w, x)]
                b += lr * (t - y)
        if errors == 0:
            print(f"converged after {epoch} epoch(s)")
            break
    return w, b


if __name__ == "__main__":
    w, b = train()
    print("learned weights (positive = evidence for 'bird'):")
    for f, wi in zip(FEATURES, w):
        print(f"  {f:13} {wi:+.2f}")
    print(f"  {'bias':13} {b:+.2f}\n")
    for name, (x, t) in TRAIN.items():
        print(f"  train {name:24} p(bird)={activation(w, b, x):.3f} target={'bird' if t else 'mammal'}")
    print()
    for name, x in TEST.items():
        p = activation(w, b, x)
        print(f"  test  {name:24} p(bird)={p:.3f} -> {'bird' if p > 0.5 else 'mammal'}")
    print("\nAtypical members get weaker (less confident) activations than typical ones,")
    print("like slower human verification times for 'a penguin is a bird'.")
