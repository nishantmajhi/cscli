# Course: CSC413 Information Retrieval
# Unit 5: Relevance feedback and pseudo relevance feedback (Rocchio)
# q' = alpha q + beta mean(relevant) - gamma mean(non-relevant) in TF-IDF
# space. Explicit feedback uses user judgements; pseudo feedback assumes
# the top-k results are relevant. Shows the new query terms and ranking.
# Run: python3 ir_relevance_feedback_rocchio.py

import math
import re
from collections import Counter

DOCS = {
    1: "jaguar car speed engine luxury",
    2: "jaguar big cat rainforest predator",
    3: "the jaguar is a wild cat of the americas",
    4: "new jaguar car model engine review",
    5: "leopard and jaguar cats hunt prey",
    6: "car engine repair and maintenance",
}
ALPHA, BETA, GAMMA = 1.0, 0.75, 0.15
tok = lambda s: re.findall(r"[a-z]+", s.lower())
TF = {d: Counter(tok(t)) for d, t in DOCS.items()}
IDF = {t: math.log(len(DOCS) / sum(1 for c in TF.values() if t in c)) + 1
       for c in TF.values() for t in c}


def vec(counts):
    v = {t: c * IDF.get(t, 1.0) for t, c in counts.items()}
    n = math.sqrt(sum(x * x for x in v.values()))
    return {t: x / n for t, x in v.items()}


DV = {d: vec(c) for d, c in TF.items()}


def rank(q):
    return sorted(DV, key=lambda d: -sum(w * DV[d].get(t, 0) for t, w in q.items()))


def rocchio(q, rel, nonrel):
    new = Counter({t: ALPHA * w for t, w in q.items()})
    for d in rel:
        for t, w in DV[d].items():
            new[t] += BETA * w / len(rel)
    for d in nonrel:
        for t, w in DV[d].items():
            new[t] -= GAMMA * w / len(nonrel)
    return {t: w for t, w in new.items() if w > 0}       # drop negative weights


def show(q):
    return ", ".join(f"{t}:{w:.2f}" for t, w in sorted(q.items(), key=lambda x: -x[1])[:6])


if __name__ == "__main__":
    q = vec(Counter(tok("jaguar")))
    print("Initial query:", show(q), "\n  ranking:", rank(q))
    rel, nonrel = [2, 3], [1, 4]          # the user wanted the animal
    q1 = rocchio(q, rel, nonrel)
    print(f"\nExplicit feedback: relevant {rel}, non-relevant {nonrel}")
    print("  new query:", show(q1), "\n  ranking:", rank(q1))
    top = rank(q)[:2]                     # pseudo relevance feedback
    q2 = rocchio(q, top, [])
    print(f"\nPseudo feedback: assume top-2 {top} relevant")
    print("  new query:", show(q2), "\n  ranking:", rank(q2))
