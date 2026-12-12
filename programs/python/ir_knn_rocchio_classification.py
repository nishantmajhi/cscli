# Course: CSC413 Information Retrieval
# Unit 7: Text categorization - k-nearest neighbours and Rocchio classifiers
# Documents are TF-IDF unit vectors. Rocchio assigns the class with the
# nearest centroid; kNN takes a cosine-weighted vote of the k most similar
# training documents. Compares both on held-out documents.
# Run: python3 ir_knn_rocchio_classification.py

import math
import re
from collections import Counter, defaultdict

TRAIN = [
    ("tech", "new smartphone processor chip battery"), ("tech", "software update fixes security bug"),
    ("tech", "laptop with faster chip and better battery"), ("tech", "cloud software and data security"),
    ("health", "doctor recommends exercise and healthy diet"), ("health", "hospital treats patients with fever"),
    ("health", "vaccine protects children from disease"), ("health", "diet and sleep improve heart health"),
    ("travel", "trekking route to everest base camp"), ("travel", "hotel booking and flight to pokhara"),
    ("travel", "tourists visit lakes and temples"), ("travel", "cheap flight and trekking permit"),
]
TEST = [("tech", "battery life of new laptop chip"), ("health", "children need healthy diet and sleep"),
        ("travel", "flight to everest region for trekking"), ("tech", "security bug in cloud data"),
        ("health", "fever patients visit hospital")]

tok = lambda s: re.findall(r"[a-z]+", s.lower())
DF = Counter(w for _, d in TRAIN for w in set(tok(d)))
N = len(TRAIN)


def vec(text):
    v = {w: c * math.log(N / DF[w]) for w, c in Counter(tok(text)).items() if w in DF}
    n = math.sqrt(sum(x * x for x in v.values())) or 1.0
    return {w: x / n for w, x in v.items()}


def cos(u, v):
    return sum(x * v.get(w, 0.0) for w, x in u.items())


TRAIN_V = [(c, vec(d)) for c, d in TRAIN]


def rocchio_centroids():
    sums, n = defaultdict(Counter), Counter()
    for c, v in TRAIN_V:
        sums[c].update(v)
        n[c] += 1
    return {c: {w: x / n[c] for w, x in s.items()} for c, s in sums.items()}


def knn(v, k=3):
    near = sorted(((cos(v, tv), c) for c, tv in TRAIN_V), reverse=True)[:k]
    votes = Counter()
    for s, c in near:
        votes[c] += s
    return votes.most_common(1)[0][0], near


if __name__ == "__main__":
    cent = rocchio_centroids()
    ok_r = ok_k = 0
    for truth, text in TEST:
        v = vec(text)
        sims = {c: cos(v, m) for c, m in cent.items()}
        r = max(sims, key=sims.get)
        k, near = knn(v)
        ok_r += r == truth
        ok_k += k == truth
        print(f"{text}")
        print(f"   Rocchio -> {r:7} (centroid sims " +
              ", ".join(f"{c} {s:.2f}" for c, s in sims.items()) + ")")
        print(f"   3-NN    -> {k:7} (neighbours " + ", ".join(f"{c} {s:.2f}" for s, c in near) + ")")
    print(f"\nAccuracy: Rocchio {ok_r}/{len(TEST)}, kNN {ok_k}/{len(TEST)}")
