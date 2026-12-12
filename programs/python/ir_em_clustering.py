# Course: CSC413 Information Retrieval
# Unit 8: Text clustering - Expectation Maximization (mixture of multinomials)
# Soft clustering: each document belongs to every cluster with a
# probability. E-step computes responsibilities P(cluster | doc); M-step
# re-estimates cluster priors and word distributions (with smoothing).
# Prints the log-likelihood rising each iteration and the final memberships.
# Run: python3 ir_em_clustering.py

import math
import random
import re
from collections import Counter

DOCS = ["goal football match goal", "match team football player", "player team goal",
        "election vote party", "party leader vote election", "minister party vote",
        "team vote match"]           # last one is ambiguous
K = 2
tok = lambda s: re.findall(r"[a-z]+", s)
TF = [Counter(tok(d)) for d in DOCS]
VOCAB = sorted(set().union(*TF))


def em(iters=15, seed=3):
    rng = random.Random(seed)
    resp = []
    for _ in DOCS:                               # random soft initial assignment
        r = [rng.random() for _ in range(K)]
        resp.append([x / sum(r) for x in r])
    for it in range(iters):
        # M-step
        prior = [sum(r[k] for r in resp) / len(DOCS) for k in range(K)]
        word_p = []
        for k in range(K):
            cnt = {w: 0.1 + sum(resp[d][k] * TF[d][w] for d in range(len(DOCS))) for w in VOCAB}
            tot = sum(cnt.values())
            word_p.append({w: c / tot for w, c in cnt.items()})
        # E-step (in log space for stability)
        ll, resp = 0.0, []
        for tf in TF:
            logs = [math.log(prior[k]) + sum(n * math.log(word_p[k][w]) for w, n in tf.items())
                    for k in range(K)]
            m = max(logs)
            z = sum(math.exp(l - m) for l in logs)
            ll += m + math.log(z)
            resp.append([math.exp(l - m) / z for l in logs])
        print(f"  iteration {it + 1:2}: log-likelihood {ll:9.4f}")
    return resp, word_p


if __name__ == "__main__":
    resp, word_p = em()
    print("\nSoft memberships P(cluster | document):")
    for d, r in zip(DOCS, resp):
        print(f"  {d:28} " + "  ".join(f"c{k}={p:.3f}" for k, p in enumerate(r)))
    for k in range(K):
        top = sorted(word_p[k], key=word_p[k].get, reverse=True)[:4]
        print(f"Cluster {k} top words: {top}")
