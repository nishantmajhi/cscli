# Course: CSC413 Information Retrieval
# Unit 2: NLP in IR - POS tagging (HMM + Viterbi) and shallow parsing
# Trains a bigram hidden Markov model tagger on a tiny tagged corpus, tags
# new sentences with the Viterbi algorithm (unknown words guessed from
# their suffix), then chunks noun phrases with
# the pattern DT? JJ* NN+ (candidate index terms).
# Run: python3 ir_pos_tagging_chunking.py

import math
from collections import Counter, defaultdict

TRAIN = """the/DT search/NN engine/NN returns/VBZ relevant/JJ documents/NNS
a/DT user/NN types/VBZ a/DT short/JJ query/NN
the/DT index/NN stores/VBZ term/NN positions/NNS
users/NNS read/VBP the/DT ranked/JJ results/NNS
the/DT crawler/NN visits/VBZ new/JJ pages/NNS
a/DT good/JJ engine/NN ranks/VBZ pages/NNS quickly/RB
search/VB the/DT web/NN
the/DT query/NN contains/VBZ rare/JJ terms/NNS
they/PRP index/VBP web/NN pages/NNS daily/RB"""


def train(text):
    trans, emit, tags = defaultdict(Counter), defaultdict(Counter), Counter()
    for line in text.splitlines():
        prev = "<s>"
        for item in line.split():
            w, t = item.rsplit("/", 1)
            trans[prev][t] += 1
            emit[t][w] += 1
            tags[t] += 1
            prev = t
    return trans, emit, tags


def viterbi(words, trans, emit, tags):
    vocab = {w for c in emit.values() for w in c}
    open_class = {"NN", "NNS", "JJ", "VB", "VBZ", "VBP", "RB"}

    def lp_trans(a, b):           # add-one smoothed log probability
        return math.log((trans[a][b] + 1) / (sum(trans[a].values()) + len(tags)))

    def lp_emit(t, w):
        if w in vocab:            # add-k (k = 0.01) smoothing for known words
            return math.log((emit[t][w] + 0.01) / (tags[t] + 0.01 * len(vocab)))
        # unknown word: only open-class tags, and an -s ending suggests NNS/VBZ
        p = 1e-3 if t in open_class else 1e-9
        if w.endswith("s") and t in ("NNS", "VBZ"):
            p *= 10
        return math.log(p)

    best = [{t: (lp_trans("<s>", t) + lp_emit(t, words[0]), None) for t in tags}]
    for w in words[1:]:
        col = {}
        for t in tags:
            score, prev = max((best[-1][p][0] + lp_trans(p, t), p) for p in tags)
            col[t] = (score + lp_emit(t, w), prev)
        best.append(col)
    tag = max(best[-1], key=lambda t: best[-1][t][0])
    path = [tag]
    for col in reversed(best[1:]):
        tag = col[tag][1]
        path.append(tag)
    return path[::-1]


def chunk_np(tagged):
    """Greedy NP chunker: DT? JJ* (NN|NNS)+"""
    chunks, i = [], 0
    while i < len(tagged):
        j = i
        if tagged[j][1] == "DT":
            j += 1
        while j < len(tagged) and tagged[j][1] == "JJ":
            j += 1
        k = j
        while k < len(tagged) and tagged[k][1] in ("NN", "NNS"):
            k += 1
        if k > j:
            chunks.append(" ".join(w for w, _ in tagged[i:k]))
            i = k
        else:
            i += 1
    return chunks


if __name__ == "__main__":
    model = train(TRAIN)
    for sent in ("the engine ranks relevant pages", "users search the web index",
                 "a crawler stores new web documents"):
        words = sent.split()
        tagged = list(zip(words, viterbi(words, *model)))
        print("Sentence:", sent)
        print("  tags  :", " ".join(f"{w}/{t}" for w, t in tagged))
        print("  NPs   :", chunk_np(tagged))
