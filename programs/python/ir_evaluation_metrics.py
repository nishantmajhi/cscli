# Course: CSC413 Information Retrieval
# Unit 4: Evaluation of IR - precision, recall, F-measure, P@k, AP and MAP
# Evaluates ranked result lists for three queries against relevance
# judgements: precision/recall at each rank, 11-point interpolated
# precision, average precision and mean average precision.
# Run: python3 ir_evaluation_metrics.py

RUNS = {  # query: (ranked list returned, set of relevant docs)
    "q1": (["d3", "d7", "d1", "d9", "d2", "d8", "d5", "d4", "d6", "d10"],
           {"d3", "d1", "d2", "d5", "d11"}),
    "q2": (["d2", "d4", "d6", "d8", "d1"], {"d4", "d8"}),
    "q3": (["d5", "d1", "d2", "d3", "d4"], {"d9"}),
}


def precision_recall(ranked, rel, k):
    hits = sum(1 for d in ranked[:k] if d in rel)
    return hits / k, hits / len(rel)


def f_measure(p, r, beta=1.0):
    return (1 + beta ** 2) * p * r / (beta ** 2 * p + r) if p + r else 0.0


def average_precision(ranked, rel):
    hits, total = 0, 0.0
    for i, d in enumerate(ranked, 1):
        if d in rel:
            hits += 1
            total += hits / i
    return total / len(rel)          # unretrieved relevant docs count as 0


def interpolated_11pt(ranked, rel):
    pts = [precision_recall(ranked, rel, k) for k in range(1, len(ranked) + 1)]
    return [max([p for p, r in pts if r >= level / 10] or [0.0]) for level in range(11)]


if __name__ == "__main__":
    ranked, rel = RUNS["q1"]
    print("q1 ranked:", ranked, "\n   relevant:", sorted(rel))
    print(f"  {'k':>2} {'doc':>4} {'rel':>3} {'P@k':>6} {'R@k':>6} {'F1':>6}")
    for k in range(1, len(ranked) + 1):
        p, r = precision_recall(ranked, rel, k)
        print(f"  {k:2} {ranked[k-1]:>4} {'*' if ranked[k-1] in rel else '':>3}"
              f" {p:6.3f} {r:6.3f} {f_measure(p, r):6.3f}")
    print("  11-point interpolated precision:",
          [round(x, 2) for x in interpolated_11pt(ranked, rel)])
    p, r = precision_recall(ranked, rel, len(ranked))
    print(f"  whole list: P={p:.3f} R={r:.3f} F1={f_measure(p, r):.3f}"
          f" F2(recall-weighted)={f_measure(p, r, 2):.3f}")
    print("\nAverage precision per query:")
    aps = []
    for q, (ranked, rel) in RUNS.items():
        ap = average_precision(ranked, rel)
        aps.append(ap)
        print(f"  {q}: AP = {ap:.4f}")
    print(f"MAP = {sum(aps) / len(aps):.4f}")
