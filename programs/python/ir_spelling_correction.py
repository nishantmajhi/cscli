# Course: CSC413 Information Retrieval
# Unit 5: Spelling correction - edit distance, k-gram index, context
# Isolated-word correction: candidates from a bigram (k=2) index filtered
# by Jaccard overlap, ranked by Levenshtein distance then frequency.
# Context-sensitive correction picks the candidate combination most
# frequent as a bigram in a query log.
# Run: python3 ir_spelling_correction.py [word ...]   (default: built-in misspellings)

import sys
from collections import Counter, defaultdict
from itertools import product

LEXICON = Counter({"information": 50, "retrieval": 40, "relevance": 30, "relevant": 25,
                   "index": 35, "indexing": 20, "inverted": 15, "query": 45,
                   "queries": 20, "board": 18, "bored": 12, "boarding": 10, "from": 60,
                   "flew": 14, "form": 30, "fled": 5, "heathrow": 8, "search": 55,
                   "engine": 30, "nepal": 40, "kathmandu": 22, "temple": 12})
QUERY_LOG = Counter({("flew", "from"): 20, ("fled", "from"): 4, ("form", "from"): 0,
                     ("from", "heathrow"): 15, ("search", "engine"): 40,
                     ("inverted", "index"): 25})


def edit_distance(a, b):
    """Levenshtein distance with a full DP table (insert, delete, substitute = 1)."""
    d = [[0] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i in range(len(a) + 1):
        d[i][0] = i
    for j in range(len(b) + 1):
        d[0][j] = j
    for i in range(1, len(a) + 1):
        for j in range(1, len(b) + 1):
            d[i][j] = min(d[i - 1][j] + 1, d[i][j - 1] + 1,
                          d[i - 1][j - 1] + (a[i - 1] != b[j - 1]))
    return d[-1][-1]


def kgrams(word, k=2):
    w = "$" + word + "$"
    return {w[i:i + k] for i in range(len(w) - k + 1)}


KGRAM_INDEX = defaultdict(set)
for term in LEXICON:
    for g in kgrams(term):
        KGRAM_INDEX[g].add(term)


def candidates(word, min_jaccard=0.25, max_dist=2):
    grams = kgrams(word)
    pool = set().union(*(KGRAM_INDEX.get(g, set()) for g in grams))
    out = []
    for t in pool:
        j = len(grams & kgrams(t)) / len(grams | kgrams(t))
        if j >= min_jaccard:
            d = edit_distance(word, t)
            if d <= max_dist:
                out.append((d, -LEXICON[t], t))
    return [t for _, _, t in sorted(out)]


def correct_phrase(words):
    # Every word, even a valid one ("form"), may be a typo for a neighbour.
    options = [candidates(w) or [w] for w in words]
    edits = lambda c: sum(edit_distance(w, x) for w, x in zip(words, c))
    return list(max(product(*options),
                    key=lambda c: (sum(QUERY_LOG[(a, b)] for a, b in zip(c, c[1:])),
                                   -edits(c))))


if __name__ == "__main__":
    print("edit_distance('retreival', 'retrieval') =", edit_distance("retreival", "retrieval"))
    print("bigrams of 'board':", sorted(kgrams("board")))
    for w in sys.argv[1:] or ["retreival", "informaton", "qurey", "indx", "relevent", "kathmandoo"]:
        c = candidates(w)
        print(f"  {w:12} -> {c[0] if c else '(no suggestion)'}   candidates {c[:4]}")
    print("\nContext-sensitive correction:")
    for phrase in (["flew", "form", "heathrow"], ["serch", "engin"], ["inverted", "indx"]):
        print(f"  {' '.join(phrase):22} -> {' '.join(correct_phrase(phrase))}")
