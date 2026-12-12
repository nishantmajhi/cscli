# Course: CSC413 Information Retrieval
# Unit 9: Content-based recommendation and personalization
# Items (songs) are described by tag profiles; a user profile is the
# rating-weighted sum of the profiles of items they liked/disliked. Unseen
# items are ranked by cosine similarity to the user profile, with an
# explanation of which tags matched.
# Run: python3 ir_content_based_recommender.py

import math
from collections import Counter

ITEMS = {
    "Resham Firiri": "folk nepali traditional flute",
    "Sayad": "rock nepali band guitar",
    "Gurans": "folk nepali acoustic",
    "Kutu Ma Kutu": "pop dance nepali film",
    "Jhim Jhim": "folk acoustic flute instrumental",
    "Lukla Sky": "rock guitar english",
    "Bistarai": "pop romantic nepali",
    "Mero Desh": "patriotic nepali traditional",
}
USER = {"Resham Firiri": 5, "Gurans": 4, "Sayad": 2, "Kutu Ma Kutu": 1}


def vec(tags):
    return Counter(tags.split())


def cosine(a, b):
    dot = sum(a[t] * b.get(t, 0) for t in a)
    na, nb = math.sqrt(sum(x * x for x in a.values())), math.sqrt(sum(x * x for x in b.values()))
    return dot / (na * nb) if na and nb else 0.0


if __name__ == "__main__":
    avg = sum(USER.values()) / len(USER)
    profile = Counter()
    for item, r in USER.items():              # liked items add, disliked subtract
        for t, w in vec(ITEMS[item]).items():
            profile[t] += (r - avg) * w
    print("User profile (tag weights):")
    for t, w in sorted(profile.items(), key=lambda x: -x[1]):
        print(f"   {t:13} {w:+.2f}")
    print("\nRecommendations among unheard songs:")
    ranked = sorted(((cosine(profile, vec(tags)), s) for s, tags in ITEMS.items()
                     if s not in USER), reverse=True)
    for score, s in ranked:
        why = [t for t in vec(ITEMS[s]) if profile.get(t, 0) > 0]
        print(f"   {s:13} score {score:+.3f}   matches liked tags {why}")
