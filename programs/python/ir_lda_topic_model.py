# Course: CSC413 Information Retrieval
# Unit 11: Latent Dirichlet Allocation with collapsed Gibbs sampling
# Each word token gets a topic; tokens are resampled from
# P(z = k) ~ (n_dk + alpha) (n_kw + beta) / (n_k + V beta). After burn-in,
# prints the top words of each topic and each document's topic mixture.
# Run: python3 ir_lda_topic_model.py

import random

DOCS = [
    "cricket match team score wicket", "football goal team match player",
    "team player score goal match", "bank loan interest money market",
    "market share money bank price", "interest price loan market bank",
    "team bank match money",           # mixed document
]
K, ALPHA, BETA, ITERS = 2, 0.5, 0.1, 200


def lda(docs, seed=5):
    rng = random.Random(seed)
    words = [d.split() for d in docs]
    vocab = sorted({w for d in words for w in d})
    V = len(vocab)
    z = [[rng.randrange(K) for _ in d] for d in words]
    ndk = [[0] * K for _ in docs]
    nkw = [dict.fromkeys(vocab, 0) for _ in range(K)]
    nk = [0] * K
    for d, doc in enumerate(words):
        for i, w in enumerate(doc):
            k = z[d][i]
            ndk[d][k] += 1
            nkw[k][w] += 1
            nk[k] += 1
    for _ in range(ITERS):
        for d, doc in enumerate(words):
            for i, w in enumerate(doc):
                k = z[d][i]                     # remove this token's assignment
                ndk[d][k] -= 1
                nkw[k][w] -= 1
                nk[k] -= 1
                p = [(ndk[d][t] + ALPHA) * (nkw[t][w] + BETA) / (nk[t] + V * BETA)
                     for t in range(K)]
                k = rng.choices(range(K), weights=p)[0]
                z[d][i] = k
                ndk[d][k] += 1
                nkw[k][w] += 1
                nk[k] += 1
    return ndk, nkw, nk, V


if __name__ == "__main__":
    ndk, nkw, nk, V = lda(DOCS)
    for k in range(K):
        phi = {w: (c + BETA) / (nk[k] + V * BETA) for w, c in nkw[k].items()}
        top = sorted(phi, key=phi.get, reverse=True)[:5]
        print(f"Topic {k}: " + ", ".join(f"{w} ({phi[w]:.2f})" for w in top))
    print("\nDocument topic mixtures (theta):")
    for d, doc in enumerate(DOCS):
        n = sum(ndk[d])
        theta = [(ndk[d][k] + ALPHA) / (n + K * ALPHA) for k in range(K)]
        print(f"   {doc:34} " + "  ".join(f"T{k}={t:.2f}" for k, t in enumerate(theta)))
