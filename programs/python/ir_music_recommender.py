# Course: CSC413 Information Retrieval
# Unit 9: Recommender system for an online music store (lab 7)
# Collaborative filtering on a user x song rating matrix (1-5, blank =
# not rated): user-based (Pearson correlation, mean-centred prediction)
# and item-based (adjusted cosine). Recommends unrated songs and measures
# leave-one-out error.
# Run: python3 ir_music_recommender.py [user]   (default: Sita)

import math
import sys

SONGS = ["Resham Firiri", "Sayad", "Gurans", "Kutu Ma Kutu", "Jhim Jhim",
         "Lukla Sky", "Bistarai", "Mero Desh"]
RATINGS = {
    "Sita":   {"Resham Firiri": 5, "Sayad": 3, "Gurans": 4, "Kutu Ma Kutu": 1},
    "Ram":    {"Resham Firiri": 4, "Sayad": 2, "Gurans": 5, "Jhim Jhim": 4, "Mero Desh": 5},
    "Hari":   {"Sayad": 5, "Kutu Ma Kutu": 5, "Lukla Sky": 4, "Bistarai": 2},
    "Gita":   {"Resham Firiri": 5, "Gurans": 4, "Jhim Jhim": 5, "Mero Desh": 4, "Bistarai": 1},
    "Bikash": {"Sayad": 4, "Kutu Ma Kutu": 4, "Lukla Sky": 5, "Jhim Jhim": 1},
    "Anita":  {"Resham Firiri": 1, "Kutu Ma Kutu": 5, "Lukla Sky": 4, "Bistarai": 4},
}


def mean(u):
    r = RATINGS[u]
    return sum(r.values()) / len(r)


def pearson(u, v):
    common = set(RATINGS[u]) & set(RATINGS[v])
    if len(common) < 2:
        return 0.0
    mu, mv = mean(u), mean(v)
    num = sum((RATINGS[u][i] - mu) * (RATINGS[v][i] - mv) for i in common)
    den = math.sqrt(sum((RATINGS[u][i] - mu) ** 2 for i in common)
                    * sum((RATINGS[v][i] - mv) ** 2 for i in common))
    return num / den if den else 0.0


def predict_user_based(u, item, k=3):
    peers = sorted(((pearson(u, v), v) for v in RATINGS if v != u and item in RATINGS[v]),
                   reverse=True)[:k]
    num = sum(s * (RATINGS[v][item] - mean(v)) for s, v in peers if s > 0)
    den = sum(abs(s) for s, v in peers if s > 0)
    pred = mean(u) + num / den if den else mean(u)
    return min(5.0, max(1.0, pred))          # keep inside the rating scale


def adjusted_cosine(i, j):
    users = [u for u in RATINGS if i in RATINGS[u] and j in RATINGS[u]]
    if not users:
        return 0.0
    a = [RATINGS[u][i] - mean(u) for u in users]
    b = [RATINGS[u][j] - mean(u) for u in users]
    den = math.sqrt(sum(x * x for x in a) * sum(y * y for y in b))
    return sum(x * y for x, y in zip(a, b)) / den if den else 0.0


def predict_item_based(u, item):
    sims = [(adjusted_cosine(item, j), j) for j in RATINGS[u] if j != item]
    num = sum(s * RATINGS[u][j] for s, j in sims if s > 0)
    den = sum(s for s, j in sims if s > 0)
    return num / den if den else mean(u)


if __name__ == "__main__":
    user = sys.argv[1] if len(sys.argv) > 1 else "Sita"
    if user not in RATINGS:
        sys.exit(f"Unknown user; choose from {list(RATINGS)}")
    print(f"Similarity of {user} to other listeners (Pearson):")
    for v in RATINGS:
        if v != user:
            print(f"   {v:7} {pearson(user, v):6.3f}")
    print(f"\nPredicted ratings for songs {user} has not rated:")
    recs = []
    for s in SONGS:
        if s not in RATINGS[user]:
            ub, ib = predict_user_based(user, s), predict_item_based(user, s)
            recs.append((ub, s))
            print(f"   {s:14} user-based {ub:4.2f}   item-based {ib:4.2f}")
    print("Recommended:", [s for r, s in sorted(recs, reverse=True)[:2]])
    err = []
    for u in RATINGS:                       # leave-one-out evaluation
        for item, true in list(RATINGS[u].items()):
            del RATINGS[u][item]
            err.append(abs(predict_user_based(u, item) - true))
            RATINGS[u][item] = true
    print(f"\nLeave-one-out mean absolute error (user-based): {sum(err) / len(err):.3f}")
