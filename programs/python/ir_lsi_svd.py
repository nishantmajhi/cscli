# Course: CSC413 Information Retrieval
# Unit 11: Latent Semantic Indexing with the singular value decomposition
# Computes the SVD of a term-document matrix by hand (eigenvectors of
# A^T A by power iteration with deflation), keeps k = 2 latent concepts,
# folds the query into concept space (q_k = q^T U_k S_k^-1) and ranks by
# cosine. Synonyms (car/automobile) end up close without sharing words.
# Run: python3 ir_lsi_svd.py

import math

TERMS = ["car", "automobile", "engine", "drive", "flower", "petal", "garden"]
DOCS = ["d1: car engine drive", "d2: automobile engine", "d3: car drive",
        "d4: flower petal garden", "d5: garden flower", "d6: automobile drive",
        "d7: car in a flower garden"]
A = [[1, 0, 1, 0, 0, 0, 1],     # car
     [0, 1, 0, 0, 0, 1, 0],     # automobile
     [1, 1, 0, 0, 0, 0, 0],     # engine
     [1, 0, 1, 0, 0, 1, 0],     # drive
     [0, 0, 0, 1, 1, 0, 1],     # flower
     [0, 0, 0, 1, 0, 0, 0],     # petal
     [0, 0, 0, 1, 1, 0, 1]]     # garden


def matmul(X, Y):
    return [[sum(X[i][k] * Y[k][j] for k in range(len(Y))) for j in range(len(Y[0]))]
            for i in range(len(X))]


def transpose(X):
    return [list(r) for r in zip(*X)]


def top_eigen(M, k, iters=500):
    """Top-k eigenpairs of a symmetric matrix via power iteration + deflation."""
    n, M = len(M), [row[:] for row in M]
    pairs = []
    for c in range(k):
        v = [1.0 / math.sqrt(n) + 0.01 * i for i in range(n)]
        for _ in range(iters):
            w = [sum(M[i][j] * v[j] for j in range(n)) for i in range(n)]
            norm = math.sqrt(sum(x * x for x in w))
            v = [x / norm for x in w]
        lam = sum(v[i] * sum(M[i][j] * v[j] for j in range(n)) for i in range(n))
        pairs.append((lam, v))
        M = [[M[i][j] - lam * v[i] * v[j] for j in range(n)] for i in range(n)]
    return pairs


def cos(a, b):
    na, nb = math.sqrt(sum(x * x for x in a)), math.sqrt(sum(x * x for x in b))
    return sum(x * y for x, y in zip(a, b)) / (na * nb) if na and nb else 0.0


if __name__ == "__main__":
    k = 2
    pairs = top_eigen(matmul(transpose(A), A), k)
    sigma = [math.sqrt(l) for l, _ in pairs]
    V = [v for _, v in pairs]                                # right singular vectors
    U = [[sum(A[t][d] * V[c][d] for d in range(len(DOCS))) / sigma[c]
          for c in range(k)] for t in range(len(TERMS))]     # u_c = A v_c / sigma_c
    print("Singular values:", [round(s, 4) for s in sigma])
    doc_vecs = [[V[c][d] * sigma[c] for c in range(k)] for d in range(len(DOCS))]
    print("Documents in 2-D concept space:")
    for name, v in zip(DOCS, doc_vecs):
        print(f"   {name:27} ({v[0]:7.3f}, {v[1]:7.3f})")
    for query in (["automobile"], ["car"], ["petal"]):
        q = [1 if t in query else 0 for t in TERMS]
        qk = [sum(q[t] * U[t][c] for t in range(len(TERMS))) for c in range(k)]
        q_space = [qk[c] * sigma[c] for c in range(k)]
        ranked = sorted(range(len(DOCS)), key=lambda d: -cos(q_space, doc_vecs[d]))
        print(f"\nQuery {query}: ranking with LSI")
        for d in ranked:
            lit = "  (contains a query word)" if any(A[TERMS.index(w)][d] for w in query) else ""
            print(f"   {DOCS[d]:27} cos {cos(q_space, doc_vecs[d]):6.3f}{lit}")
