# Course: CSC413 Information Retrieval
# Unit 3: Language models - query likelihood, smoothing and KL-divergence
# Ranks documents by log P(query | document model) using maximum
# likelihood (fails on missing words), Jelinek-Mercer and Dirichlet
# smoothing, and by negative KL-divergence between query and document models.
# Run: python3 ir_language_model_smoothing.py

import math
import re
from collections import Counter

DOCS = {
    "d1": "xyzzy reports a profit but revenue is down",
    "d2": "quorus narrows quarter loss but revenue decreases further",
    "d3": "the company reports revenue growth and profit growth",
    "d4": "weather in the hills is cold and the revenue of hotels is down",
}
QUERY = "revenue down profit"

tok = lambda s: re.findall(r"[a-z]+", s.lower())
TF = {d: Counter(tok(t)) for d, t in DOCS.items()}
LEN = {d: sum(c.values()) for d, c in TF.items()}
COLL = sum(TF.values(), Counter())
CLEN = sum(COLL.values())


def p_coll(w):
    return COLL[w] / CLEN


def score_ml(d, q):
    s = 0.0
    for w in q:
        p = TF[d][w] / LEN[d]
        if p == 0:
            return float("-inf")          # one missing word kills the document
        s += math.log(p)
    return s


def score_jm(d, q, lam=0.5):
    return sum(math.log(lam * TF[d][w] / LEN[d] + (1 - lam) * p_coll(w)) for w in q)


def score_dirichlet(d, q, mu=10):
    return sum(math.log((TF[d][w] + mu * p_coll(w)) / (LEN[d] + mu)) for w in q)


def neg_kl(d, q, lam=0.5):
    """-KL(theta_q || theta_d) with a JM-smoothed document model."""
    qc = Counter(q)
    total = 0.0
    for w, c in qc.items():
        pq = c / len(q)
        pd = lam * TF[d][w] / LEN[d] + (1 - lam) * p_coll(w)
        total += pq * math.log(pq / pd)
    return -total


if __name__ == "__main__":
    q = tok(QUERY)
    print("Query:", q)
    print(f"{'doc':4}{'ML':>10}{'JM(0.5)':>10}{'Dir(10)':>10}{'-KL':>10}")
    for d in DOCS:
        ml = score_ml(d, q)
        print(f"{d:4}{ml:10.3f}{score_jm(d, q):10.3f}{score_dirichlet(d, q):10.3f}{neg_kl(d, q):10.3f}")
    for name, f in (("Jelinek-Mercer", score_jm), ("Dirichlet", score_dirichlet), ("-KL", neg_kl)):
        print(f"{name:15} ranking:", [d for d in sorted(DOCS, key=lambda d: -f(d, q))])
    print("Negative KL ranks exactly like query likelihood (it differs by a"
          " query-only constant).")
