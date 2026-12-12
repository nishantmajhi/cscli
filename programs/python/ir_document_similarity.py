# Course: CSC413 Information Retrieval
# Unit 3: Similarity between documents (lab 3)
# Computes pairwise Jaccard (sets of words), Dice, cosine on raw term
# counts, cosine on TF-IDF, Euclidean distance, and character-trigram
# Jaccard (robust to spelling variants); prints similarity matrices.
# Run: python3 ir_document_similarity.py [file1 file2 ...]   (default: built-in docs)

import math
import re
import sys
from collections import Counter

DOCS = {
    "A": "The cricket team of Nepal won the match against UAE.",
    "B": "Nepal national cricket team defeated UAE in the cricket match.",
    "C": "The stock market in Nepal fell sharply this week.",
    "D": "Share prices on the Nepal stock exchange dropped this week.",
}


def words(text):
    return re.findall(r"[a-z]+", text.lower())


def jaccard(a, b):
    return len(a & b) / len(a | b) if a | b else 0.0


def dice(a, b):
    return 2 * len(a & b) / (len(a) + len(b))


def cosine(u, v):
    dot = sum(u[t] * v.get(t, 0) for t in u)
    nu, nv = math.sqrt(sum(x * x for x in u.values())), math.sqrt(sum(x * x for x in v.values()))
    return dot / (nu * nv) if nu and nv else 0.0


def euclid(u, v):
    return math.sqrt(sum((u.get(t, 0) - v.get(t, 0)) ** 2 for t in set(u) | set(v)))


def trigrams(text):
    s = " " + re.sub(r"\s+", " ", text.lower()) + " "
    return {s[i:i + 3] for i in range(len(s) - 2)}


def matrix(name, names, f):
    print(f"\n{name}")
    print("      " + "".join(f"{n:>7}" for n in names))
    for a in names:
        print(f"  {a:4}" + "".join(f"{f(a, b):7.3f}" for b in names))


if __name__ == "__main__":
    docs = DOCS
    if len(sys.argv) > 2:
        docs = {p: open(p, encoding="utf-8").read() for p in sys.argv[1:]}
    names = list(docs)
    sets = {n: set(words(t)) for n, t in docs.items()}
    tf = {n: Counter(words(t)) for n, t in docs.items()}
    N = len(docs)
    idf = {t: math.log(N / sum(1 for c in tf.values() if t in c)) for c in tf.values() for t in c}
    tfidf = {n: {t: c * idf[t] for t, c in tf[n].items()} for n in names}
    tri = {n: trigrams(t) for n, t in docs.items()}
    matrix("Jaccard |A n B| / |A u B| (word sets)", names, lambda a, b: jaccard(sets[a], sets[b]))
    matrix("Dice 2|A n B| / (|A|+|B|)", names, lambda a, b: dice(sets[a], sets[b]))
    matrix("Cosine (raw term frequency)", names, lambda a, b: cosine(tf[a], tf[b]))
    matrix("Cosine (TF-IDF: shared 'the', 'nepal' count for nothing)", names,
           lambda a, b: cosine(tfidf[a], tfidf[b]))
    matrix("Euclidean distance (raw tf; smaller = closer)", names, lambda a, b: euclid(tf[a], tf[b]))
    matrix("Character trigram Jaccard", names, lambda a, b: jaccard(tri[a], tri[b]))
    pairs = [(cosine(tfidf[a], tfidf[b]), a, b) for i, a in enumerate(names) for b in names[i + 1:]]
    s, a, b = max(pairs)
    print(f"\nMost similar pair by TF-IDF cosine: {a} and {b} ({s:.3f})")
