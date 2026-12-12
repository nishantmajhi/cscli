# Course: CSC385 Cognitive Science
# Unit 8: Language learning in neural networks - the English past tense
# A one-layer softmax network (in the spirit of Rumelhart and McClelland)
# learns to choose the past-tense pattern of a verb (+ed, irregular vowel
# change, no change) from letter features of its ending. Irregular verbs
# are added later in training, as in children's input; the program tracks
# over-regularization errors ("goed"-like) and generalization to new verbs.
# Run: python3 cog_past_tense_learning.py

import math
import random

CLASSES = ["+ed", "i->a (sing/sang)", "no change (hit/hit)"]
REGULAR = ["walk", "jump", "play", "talk", "call", "look", "want", "help",
           "kick", "pull", "push", "climb", "laugh", "cook", "jog", "row",
           "paint", "shout", "spell", "fill", "kiss", "miss", "rain", "wash",
           "hug", "beg", "drag", "plug", "hunt", "rest", "wait", "start", "visit",
           "point", "greet", "treat"]
IRREG_I_A = ["sing", "ring", "drink", "sink", "swim", "begin", "spring", "shrink"]
NO_CHANGE = ["hit", "put", "cut", "shut", "set", "let", "bet", "quit"]
NOVEL = ["bling", "spling", "frink", "plit", "smeet", "rask", "wug", "glorp"]
LETTERS = "abcdefghijklmnopqrstuvwxyz"


def features(verb):
    """One-hot of each of the last three letters + bias."""
    v = [0.0] * (3 * 26) + [1.0]
    for pos, ch in enumerate(verb[-3:].rjust(3, " ")):
        if ch in LETTERS:
            v[pos * 26 + LETTERS.index(ch)] = 1.0
    return v


def predict(W, verb):
    x = features(verb)
    z = [sum(w * xi for w, xi in zip(row, x)) for row in W]
    m = max(z)
    e = [math.exp(v - m) for v in z]
    return [v / sum(e) for v in e]


def train_epoch(W, data, rng, lr=0.3):
    data = data[:]
    rng.shuffle(data)
    for verb, c in data:
        p = predict(W, verb)
        x = features(verb)
        for k in range(len(CLASSES)):
            g = (1.0 if k == c else 0.0) - p[k]           # softmax cross-entropy gradient
            W[k] = [w + lr * g * xi for w, xi in zip(W[k], x)]


def accuracy(W, verbs, c):
    return sum(max(range(3), key=lambda k: predict(W, v)[k]) == c for v in verbs) / len(verbs)


if __name__ == "__main__":
    rng = random.Random(0)
    W = [[0.0] * 79 for _ in range(3)]
    regular = [(v, 0) for v in REGULAR]
    irregular = [(v, 1) for v in IRREG_I_A] + [(v, 2) for v in NO_CHANGE]
    print("stage                 epoch  regular  irregular  (accuracy)")
    for epoch in range(1, 41):
        # stage 1: mostly regular verbs; stage 2 (epoch > 10): full vocabulary
        data = regular + (irregular if epoch > 10 else irregular[:2])
        train_epoch(W, data, rng)
        if epoch in (2, 5, 10, 12, 15, 20, 40):
            irr = (accuracy(W, IRREG_I_A, 1) * len(IRREG_I_A) +
                   accuracy(W, NO_CHANGE, 2) * len(NO_CHANGE)) / (len(IRREG_I_A) + len(NO_CHANGE))
            stage = "1 (few irregulars)" if epoch <= 10 else "2 (full vocabulary)"
            print(f"{stage:21} {epoch:5d}  {accuracy(W, REGULAR, 0):7.2f}  {irr:9.2f}")
            if epoch == 10:
                wrong = [v for v in IRREG_I_A + NO_CHANGE
                         if max(range(3), key=lambda k: predict(W, v)[k]) == 0]
                print(f"   over-regularized at epoch 10: {', '.join(w + 'ed' for w in wrong)}")
    print("\nGeneralization to novel verbs:")
    for v in NOVEL:
        p = predict(W, v)
        k = max(range(3), key=lambda i: p[i])
        print(f"  {v:7} -> {CLASSES[k]:20} p={p[k]:.2f}")
    print("Novel verbs ending like sing/drink are attracted to the irregular family")
    print("(bling -> blang), most others get +ed - the pattern people show in 'wug' tests.")
