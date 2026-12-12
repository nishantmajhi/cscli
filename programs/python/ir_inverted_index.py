# Course: CSC413 Information Retrieval
# Unit 2: Index term selection and inverted indices
# Builds a dictionary -> postings-list index (sorted doc IDs with term
# frequencies) after tokenizing, stop-word removal and light stemming;
# shows document frequency, index size, and merging postings for AND.
# Run: python3 ir_inverted_index.py

import re
from collections import defaultdict

DOCS = {
    1: "Kathmandu is the capital city of Nepal.",
    2: "Pokhara is a lake city and a tourist city in Nepal.",
    3: "The Himalayas attract tourists to Nepal every year.",
    4: "Kathmandu valley has many temples and tourists.",
    5: "Lakes in Pokhara reflect the Himalayas.",
}
STOP = {"is", "the", "of", "a", "and", "in", "to", "has", "every", "many"}


def terms(text):
    for tok in re.findall(r"[a-z]+", text.lower()):
        if tok in STOP:
            continue
        if tok.endswith("s") and len(tok) > 3:      # tiny stemmer: plural -> singular
            tok = tok[:-1]
        yield tok


def build_index(docs):
    index = defaultdict(dict)                       # term -> {doc: tf}
    for doc_id in sorted(docs):
        for t in terms(docs[doc_id]):
            index[t][doc_id] = index[t].get(doc_id, 0) + 1
    return {t: sorted(p.items()) for t, p in sorted(index.items())}


def intersect(p1, p2):
    """Linear merge of two sorted postings lists (the AND operation)."""
    i = j = 0
    out = []
    while i < len(p1) and j < len(p2):
        if p1[i] == p2[j]:
            out.append(p1[i])
            i += 1
            j += 1
        elif p1[i] < p2[j]:
            i += 1
        else:
            j += 1
    return out


if __name__ == "__main__":
    index = build_index(DOCS)
    print(f"{'term':12}{'df':>3}  postings (doc:tf)")
    for t, postings in index.items():
        print(f"{t:12}{len(postings):>3}  " + " ".join(f"{d}:{tf}" for d, tf in postings))
    n_post = sum(len(p) for p in index.values())
    n_tok = sum(len(list(terms(d))) for d in DOCS.values())
    print(f"\nVocabulary {len(index)} terms, {n_post} postings, {n_tok} indexed tokens")
    docs_of = lambda t: [d for d, _ in index.get(t, [])]
    for a, b in (("nepal", "city"), ("tourist", "himalaya"), ("kathmandu", "lake")):
        print(f"{a} AND {b}: {docs_of(a)} & {docs_of(b)} -> {intersect(docs_of(a), docs_of(b))}")
    # Index term selection: very common terms are poor discriminators.
    common = [t for t, p in index.items() if len(p) / len(DOCS) >= 0.6]
    print("Terms in >= 60% of documents (candidates to drop):", common)
