# Course: CSC413 Information Retrieval
# Unit 8: Text shingling - near-duplicate detection with shingles and MinHash
# Represents each document by its set of word 3-shingles, computes exact
# Jaccard resemblance, then estimates it with MinHash signatures (seeded
# hash functions h(x) = (a x + b) mod p); near-duplicates exceed a threshold.
# Run: python3 ir_text_shingling.py

import random
import re
import zlib

DOCS = {
    "orig": "the quick brown fox jumps over the lazy dog near the river bank today",
    "copy": "the quick brown fox jumps over the lazy dog near the river bank today",
    "edit": "the quick brown fox jumped over the lazy dog near the river bank today",
    "news": "a lazy dog slept near the bank of the river while the fox ran away",
    "other": "kathmandu valley has many temples and old palaces in durbar squares",
}
K, NUM_HASH, P = 3, 200, 4_294_967_311          # shingle size, hashes, prime > 2^32


def shingles(text, k=K):
    w = re.findall(r"[a-z]+", text.lower())
    return {" ".join(w[i:i + k]) for i in range(len(w) - k + 1)}


def jaccard(a, b):
    return len(a & b) / len(a | b)


def minhash(sh, params):
    ids = [zlib.crc32(s.encode()) for s in sh]    # deterministic 32-bit shingle ids
    return [min((a * x + b) % P for x in ids) for a, b in params]


if __name__ == "__main__":
    rng = random.Random(42)
    params = [(rng.randrange(1, P), rng.randrange(0, P)) for _ in range(NUM_HASH)]
    sh = {n: shingles(t) for n, t in DOCS.items()}
    sig = {n: minhash(s, params) for n, s in sh.items()}
    print("First shingles of 'orig':", sorted(sh["orig"])[:3])
    names = list(DOCS)
    print(f"\n{'pair':14}{'Jaccard':>9}{'MinHash est.':>14}  verdict")
    for i, a in enumerate(names):
        for b in names[i + 1:]:
            j = jaccard(sh[a], sh[b])
            est = sum(x == y for x, y in zip(sig[a], sig[b])) / NUM_HASH
            verdict = "near-duplicate" if est >= 0.5 else ""
            print(f"{a + '-' + b:14}{j:9.3f}{est:14.3f}  {verdict}")
