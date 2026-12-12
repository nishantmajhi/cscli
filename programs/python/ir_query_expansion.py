# Course: CSC413 Information Retrieval
# Unit 5: Query expansion with a thesaurus and with a term correlation matrix
# (1) A hand-made thesaurus (WordNet-like synonym sets) adds synonyms.
# (2) A correlation matrix c_uv = f_uv / (f_u + f_v - f_uv) built from
# term co-occurrence in the collection adds the most associated terms.
# Run: python3 ir_query_expansion.py

import re
from itertools import combinations

DOCS = [
    "cheap flights kathmandu airport",
    "low cost airline tickets kathmandu",
    "budget airline cheap tickets",
    "kathmandu hotels cheap rooms",
    "airport taxi kathmandu fare",
    "airline tickets flights booking",
    "budget hotels rooms booking",
]
THESAURUS = [{"cheap", "inexpensive", "budget", "low-cost"},
             {"flight", "flights", "airline"},
             {"hotel", "hotels", "lodge", "guesthouse"},
             {"ticket", "tickets", "fare"}]


def thesaurus_expand(query):
    out = list(query)
    for w in query:
        for syn in THESAURUS:
            if w in syn:
                out += sorted(syn - set(out))
    return out


def correlation(docs):
    sets = [set(re.findall(r"[a-z]+", d)) for d in docs]
    vocab = sorted(set().union(*sets))
    f = {t: sum(t in s for s in sets) for t in vocab}
    c = {}
    for u, v in combinations(vocab, 2):
        fuv = sum(u in s and v in s for s in sets)
        if fuv:
            c[(u, v)] = c[(v, u)] = fuv / (f[u] + f[v] - fuv)   # normalised
    return vocab, c


def correlation_expand(query, vocab, c, k=2):
    out = list(query)
    for w in query:
        assoc = sorted(((c.get((w, v), 0), v) for v in vocab if v not in query), reverse=True)
        out += [v for s, v in assoc[:k] if s > 0 and v not in out]
    return out


def matches(q):
    return [i for i, d in enumerate(DOCS) if set(q) & set(d.split())]


if __name__ == "__main__":
    q = ["cheap", "flights"]
    print("Query:", q, "matches docs", matches(q))
    tq = thesaurus_expand(q)
    print("Thesaurus expansion:", tq, "-> docs", matches(tq))
    vocab, c = correlation(DOCS)
    print("\nCorrelation of 'cheap' with other terms:")
    for v in sorted(vocab, key=lambda v: -c.get(("cheap", v), 0))[:5]:
        print(f"   cheap ~ {v:10} {c.get(('cheap', v), 0):.3f}")
    cq = correlation_expand(q, vocab, c)
    print("Correlation expansion:", cq, "-> docs", matches(cq))
