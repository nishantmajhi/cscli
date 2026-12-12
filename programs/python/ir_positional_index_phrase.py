# Course: CSC413 Information Retrieval
# Unit 2/5: Positional inverted index, phrase and proximity (context) queries
# Stores term -> {doc: [positions]}; answers phrase queries ("new york
# times") by checking consecutive positions and proximity queries
# (w1 /k w2) by a positional merge.
# Run: python3 ir_positional_index_phrase.py

import re
from collections import defaultdict

DOCS = {
    1: "new york times reports that new home sales rose in york",
    2: "the times of new york city are changing fast",
    3: "york is an old city; new york is a new city",
    4: "home sales in new york times of crisis",
}


def build(docs):
    idx = defaultdict(lambda: defaultdict(list))
    for d, text in docs.items():
        for pos, tok in enumerate(re.findall(r"[a-z]+", text.lower())):
            idx[tok][d].append(pos)
    return idx


def phrase(idx, query):
    words = query.lower().split()
    docs = set(idx[words[0]])
    for w in words[1:]:
        docs &= set(idx[w])
    hits = {}
    for d in sorted(docs):
        starts = [p for p in idx[words[0]][d]
                  if all(p + i in idx[w][d] for i, w in enumerate(words[1:], 1))]
        if starts:
            hits[d] = starts
    return hits


def proximity(idx, w1, w2, k):
    """Docs where w1 and w2 occur within k words of each other."""
    out = {}
    for d in sorted(set(idx[w1]) & set(idx[w2])):
        pairs = [(p1, p2) for p1 in idx[w1][d] for p2 in idx[w2][d] if abs(p1 - p2) <= k]
        if pairs:
            out[d] = pairs
    return out


if __name__ == "__main__":
    idx = build(DOCS)
    for t in ("new", "york", "times"):
        print(f"{t:6}: " + "; ".join(f"doc {d}: {p}" for d, p in sorted(idx[t].items())))
    for q in ("new york", "new york times", "york city", "home sales"):
        print(f'Phrase "{q}" -> doc: start positions {phrase(idx, q)}')
    print("Proximity sales /3 york ->", proximity(idx, "sales", "york", 3))
    print("Proximity city /2 new   ->", proximity(idx, "city", "new", 2))
