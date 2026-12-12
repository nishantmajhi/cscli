# Course: CSC413 Information Retrieval
# Unit 3: Probabilistic model - the Binary Independence Model (BIM)
# Ranks documents by the retrieval status value RSV = sum of
# c_t = log[p(1-u) / (u(1-p))] over query terms in the document. Starts with
# p = 0.5, u = df/N, then re-estimates p, u from relevance judgements.
# Run: python3 ir_binary_independence_model.py

import math
import re

DOCS = {
    1: "information retrieval models rank documents",
    2: "probabilistic retrieval estimates relevance probability",
    3: "boolean retrieval returns exact matches",
    4: "relevance feedback improves probabilistic models",
    5: "databases store structured records",
    6: "the probability ranking principle orders documents by relevance",
}
QUERY = ["probabilistic", "relevance", "retrieval"]


def doc_terms(d):
    return set(re.findall(r"[a-z]+", DOCS[d]))


def weights(relevant=None):
    N = len(DOCS)
    c = {}
    for t in QUERY:
        df = sum(1 for d in DOCS if t in doc_terms(d))
        if relevant is None:                      # no relevance information
            p, u = 0.5, df / N
        else:                                     # with judgements, add 0.5 smoothing
            S = len(relevant)
            s = sum(1 for d in relevant if t in doc_terms(d))
            p = (s + 0.5) / (S + 1)
            u = (df - s + 0.5) / (N - S + 1)
        c[t] = math.log(p * (1 - u) / (u * (1 - p)))
    return c


def rank(c):
    rsv = {d: sum(c[t] for t in QUERY if t in doc_terms(d)) for d in DOCS}
    return sorted(rsv.items(), key=lambda x: -x[1])


if __name__ == "__main__":
    print("Query:", QUERY)
    c = weights()
    print("Initial term weights (p=0.5, u=df/N):", {t: round(v, 3) for t, v in c.items()})
    for d, s in rank(c):
        print(f"  doc {d}  RSV {s:6.3f}  {DOCS[d]}")
    relevant = [2, 4]
    print(f"\nUser judges docs {relevant} relevant; re-estimating p and u:")
    c = weights(relevant)
    print("Updated weights:", {t: round(v, 3) for t, v in c.items()})
    for d, s in rank(c):
        print(f"  doc {d}  RSV {s:6.3f}  {DOCS[d]}")
