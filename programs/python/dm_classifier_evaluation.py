# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Evaluating classifier accuracy
# From actual and predicted labels builds the confusion matrix and
# computes accuracy, error rate, sensitivity (recall), specificity,
# precision, F1 and F-beta; then the multi-class confusion matrix with
# per-class and macro-averaged precision/recall.
# Run: python3 dm_classifier_evaluation.py

from collections import Counter

# Cancer screening example: 'yes' = cancer (rare positive class)
ACTUAL = ["yes"] * 300 + ["no"] * 9700
PRED = ["yes"] * 90 + ["no"] * 210 + ["yes"] * 140 + ["no"] * 9560


def binary_report(actual, pred, pos="yes"):
    tp = sum(a == pos and p == pos for a, p in zip(actual, pred))
    fn = sum(a == pos and p != pos for a, p in zip(actual, pred))
    fp = sum(a != pos and p == pos for a, p in zip(actual, pred))
    tn = sum(a != pos and p != pos for a, p in zip(actual, pred))
    print(f"                 predicted yes  predicted no   total")
    print(f"   actual yes   {tp:13} {fn:13} {tp + fn:7}")
    print(f"   actual no    {fp:13} {tn:13} {fp + tn:7}")
    n = tp + tn + fp + fn
    prec, rec = tp / (tp + fp), tp / (tp + fn)
    print(f"Accuracy    {(tp + tn) / n:.4f}   Error rate  {(fp + fn) / n:.4f}")
    print(f"Sensitivity {rec:.4f}   Specificity {tn / (tn + fp):.4f}")
    print(f"Precision   {prec:.4f}   F1          {2 * prec * rec / (prec + rec):.4f}")
    for beta in (0.5, 2):
        fb = (1 + beta ** 2) * prec * rec / (beta ** 2 * prec + rec)
        print(f"F{beta:<3}       {fb:.4f}")
    print("High accuracy (96.5%) hides that only 30% of cancers are detected.\n")


def multiclass(actual, pred):
    labels = sorted(set(actual))
    m = Counter(zip(actual, pred))
    print("Multi-class confusion matrix (rows = actual):")
    print("          " + "".join(f"{l:>8}" for l in labels))
    for a in labels:
        print(f"  {a:8}" + "".join(f"{m[(a, p)]:8}" for p in labels))
    ps, rs = [], []
    for l in labels:
        tp = m[(l, l)]
        p = tp / sum(m[(a, l)] for a in labels)
        r = tp / sum(m[(l, q)] for q in labels)
        ps.append(p)
        rs.append(r)
        print(f"  {l:8} precision {p:.3f} recall {r:.3f}")
    print(f"  macro-average precision {sum(ps) / len(ps):.3f} recall {sum(rs) / len(rs):.3f}")
    print(f"  accuracy {sum(m[(l, l)] for l in labels) / len(actual):.3f}")


if __name__ == "__main__":
    binary_report(ACTUAL, PRED)
    act = ["cat"] * 8 + ["dog"] * 6 + ["rabbit"] * 13
    prd = ["cat"] * 5 + ["dog"] * 3 + ["cat"] * 2 + ["dog"] * 3 + ["rabbit"] + ["dog"] * 2 + ["rabbit"] * 11
    multiclass(act, prd)
