# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Rule-based classification - extracting rules from a decision tree
# Converts each root-to-leaf path of the buys_computer tree into an
# IF-THEN rule, measures each rule's coverage and accuracy, simplifies
# rules by dropping conditions that do not reduce accuracy, and classifies
# with an ordered rule list plus a default rule.
# Run: python3 dm_decision_tree_rules.py

ATTRS = ["age", "income", "student", "credit_rating"]
DATA = [
    ("youth", "high", "no", "fair", "no"), ("youth", "high", "no", "excellent", "no"),
    ("middle_aged", "high", "no", "fair", "yes"), ("senior", "medium", "no", "fair", "yes"),
    ("senior", "low", "yes", "fair", "yes"), ("senior", "low", "yes", "excellent", "no"),
    ("middle_aged", "low", "yes", "excellent", "yes"), ("youth", "medium", "no", "fair", "no"),
    ("youth", "low", "yes", "fair", "yes"), ("senior", "medium", "yes", "fair", "yes"),
    ("youth", "medium", "yes", "excellent", "yes"), ("middle_aged", "medium", "no", "excellent", "yes"),
    ("middle_aged", "high", "yes", "fair", "yes"), ("senior", "medium", "no", "excellent", "no"),
]
# The ID3 tree for this data (see dm_id3_decision_tree.py), with one extra
# unpruned split under youth/student=no, as an overgrown tree might have
TREE = ("age", {"youth": ("student", {"no": ("income", {"high": "no", "medium": "no"}),
                                      "yes": "yes"}),
                "middle_aged": "yes",
                "senior": ("credit_rating", {"fair": "yes", "excellent": "no"})})


def paths(tree, conds=()):
    if isinstance(tree, str):
        yield list(conds), tree
        return
    attr, branches = tree
    for v, sub in branches.items():
        yield from paths(sub, conds + ((attr, v),))


def matches(conds, row):
    return all(row[ATTRS.index(a)] == v for a, v in conds)


def coverage_accuracy(conds, label, data):
    covered = [r for r in data if matches(conds, r)]
    correct = sum(r[-1] == label for r in covered)
    return len(covered) / len(data), (correct / len(covered) if covered else 0.0)


def fmt(conds, label):
    return "IF " + " AND ".join(f"{a} = {v}" for a, v in conds) + f" THEN buys_computer = {label}"


def simplify(conds, label, data):
    changed = True
    while changed and len(conds) > 1:
        changed = False
        base = coverage_accuracy(conds, label, data)[1]
        for c in conds:
            trial = [x for x in conds if x != c]
            if coverage_accuracy(trial, label, data)[1] >= base:
                conds, changed = trial, True
                break
    return conds


if __name__ == "__main__":
    rules = []
    print("Rules extracted from the tree:")
    for conds, label in paths(TREE):
        cov, acc = coverage_accuracy(conds, label, DATA)
        print(f"   {fmt(conds, label):76} coverage {cov:5.1%} accuracy {acc:.0%}")
        rules.append((conds, label))
    print("\nSimplified rules (drop conditions that keep accuracy):")
    simple = []
    for conds, label in rules:
        s = simplify(conds, label, DATA)
        simple.append((s, label))
        cov, acc = coverage_accuracy(s, label, DATA)
        print(f"   {fmt(s, label):76} coverage {cov:5.1%} accuracy {acc:.0%}")
    simple.sort(key=lambda r: -coverage_accuracy(*r, DATA)[1])     # order by accuracy
    default = "yes"
    for x in (("youth", "low", "no", "fair"), ("senior", "high", "yes", "excellent")):
        label = next((l for c, l in simple if matches(c, x)), default)
        print(f"Classify {x}: {label}")
