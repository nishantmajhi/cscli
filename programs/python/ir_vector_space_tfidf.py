# Course: CSC413 Information Retrieval
# Unit 3: Term weighting (TF, IDF, TF-IDF), cosine similarity, vector space model
# Represents documents and the query as TF-IDF vectors (log tf, idf =
# log10(N/df)), length-normalises them and ranks documents by cosine
# similarity. Prints the weight table so the arithmetic can be followed.
# Run: python3 ir_vector_space_tfidf.py ["query"]   (default: sample query)

import math
import re
import sys
from collections import Counter

DOCS = {
    "d1": "Shipment of gold damaged in a fire",
    "d2": "Delivery of silver arrived in a silver truck",
    "d3": "Shipment of gold arrived in a truck",
    "d4": "Fire truck arrived to save the gold shop",
}
STOP = {"of", "in", "a", "to", "the"}


def terms(text):
    return [t for t in re.findall(r"[a-z]+", text.lower()) if t not in STOP]


def tf_weight(count):
    return 1 + math.log10(count) if count else 0.0


def vectorize(counts, idf):
    v = {t: tf_weight(c) * idf.get(t, 0.0) for t, c in counts.items()}
    norm = math.sqrt(sum(w * w for w in v.values()))
    return {t: w / norm for t, w in v.items()} if norm else v


def cosine(u, v):
    return sum(w * v.get(t, 0.0) for t, w in u.items())   # both unit length


if __name__ == "__main__":
    query = " ".join(sys.argv[1:]) or "gold silver truck"
    counts = {d: Counter(terms(t)) for d, t in DOCS.items()}
    vocab = sorted(set().union(*counts.values()))
    N = len(DOCS)
    df = {t: sum(1 for c in counts.values() if t in c) for t in vocab}
    idf = {t: math.log10(N / df[t]) for t in vocab}
    print(f"{'term':10}{'df':>3}{'idf':>7}  " + "".join(f"{d:>7}" for d in DOCS) + "   (tf-idf)")
    for t in vocab:
        row = "".join(f"{tf_weight(counts[d][t]) * idf[t]:7.3f}" for d in DOCS)
        print(f"{t:10}{df[t]:>3}{idf[t]:7.3f}  {row}")
    dvec = {d: vectorize(c, idf) for d, c in counts.items()}
    qvec = vectorize(Counter(terms(query)), idf)
    print(f"\nQuery: {query!r} -> normalised weights",
          {t: round(w, 3) for t, w in qvec.items()})
    ranking = sorted(((cosine(qvec, v), d) for d, v in dvec.items()), reverse=True)
    print("Ranking by cosine similarity:")
    for score, d in ranking:
        print(f"  {d}  {score:.4f}  {DOCS[d]}")
