# Course: CSC413 Information Retrieval
# Unit 4: Discounted cumulative gain (DCG, nDCG) and known-item search evaluation
# Graded relevance (0-3) for two systems' rankings: DCG@k with the
# rel_1 + sum rel_i / log2(i) formula, the ideal DCG and nDCG; then
# reciprocal rank and MRR for known-item queries (one right answer each).
# Run: python3 ir_dcg_known_item.py

import math

# graded relevance of the documents each system returned, in rank order
SYSTEM_A = [3, 2, 3, 0, 1, 2, 0, 0, 1, 0]
SYSTEM_B = [2, 3, 0, 3, 0, 1, 2, 0, 0, 1]
ALL_JUDGED = [3, 3, 3, 2, 2, 2, 1, 1, 1, 0, 0]     # all judged docs for the query


def dcg(rels, k):
    rels = rels[:k]
    return rels[0] + sum(r / math.log2(i) for i, r in enumerate(rels[1:], 2)) if rels else 0.0


def ndcg(rels, k):
    ideal = sorted(ALL_JUDGED, reverse=True)
    return dcg(rels, k) / dcg(ideal, k)


KNOWN_ITEM = {  # query -> (ranked results, the one target document)
    "TU exam routine pdf": (["notice12", "routine79", "result3"], "routine79"),
    "CSIT syllabus 2079": (["syllabus2079", "syllabus2074"], "syllabus2079"),
    "Pokhara bus timetable": (["bus1", "bus2", "bus3", "bus4", "pkr-tt"], "pkr-tt"),
    "lost cat Kirtipur": (["dog7", "cat2", "cat9"], "cat44"),
}

if __name__ == "__main__":
    ideal = sorted(ALL_JUDGED, reverse=True)
    print(f"{'k':>3}{'DCG A':>9}{'DCG B':>9}{'ideal':>9}{'nDCG A':>9}{'nDCG B':>9}")
    for k in range(1, 11):
        print(f"{k:3}{dcg(SYSTEM_A, k):9.3f}{dcg(SYSTEM_B, k):9.3f}{dcg(ideal, k):9.3f}"
              f"{ndcg(SYSTEM_A, k):9.3f}{ndcg(SYSTEM_B, k):9.3f}")
    print("\nKnown-item search (reciprocal rank of the target):")
    rr = []
    for q, (ranked, target) in KNOWN_ITEM.items():
        r = 1 / (ranked.index(target) + 1) if target in ranked else 0.0
        rr.append(r)
        print(f"  {q:24} target {target:13} RR = {r:.3f}")
    print(f"Mean reciprocal rank (MRR) = {sum(rr) / len(rr):.3f}")
    print(f"Success@1 = {sum(1 for r in rr if r == 1) / len(rr):.2f},"
          f" Success@3 = {sum(1 for r in rr if r >= 1/3) / len(rr):.2f}")
